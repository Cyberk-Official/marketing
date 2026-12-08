# Data Pipeline Design

## 1. Overview

The data pipeline transforms raw source data into the production database, computes similarity indexes, and generates embeddings.

```mermaid
flowchart TB
    subgraph Sources["Source Data"]
        SS_P[".drafts/skinsort/parsed/<br>~58K products (JSONL)"]
        SS_I[".drafts/skinsort/raw/<br>~28K ingredients (JSON)"]
        OBF[".drafts/openbeautyfacts<br>~64K entries (JSONL)"]
    end

    subgraph ETL["ETL Scripts"]
        S1["seed-ingredients.ts"]
        S2["seed-products.ts"]
        S3["seed-obf.ts<br>(optional — future)"]
    end

    subgraph DB["Production DB (Neon)"]
        T_ING[("ingredients")]
        T_PROD[("products")]
        T_EPC[("external_product_cache")]
    end

    SS_I --> S1 --> T_ING
    SS_P --> S2 --> T_PROD
    OBF --> S3 --> T_PROD
    S3 --> T_EPC

    subgraph PostSeed["Post-seed Jobs"]
        E1["enrich-products.ts<br>key_actives · avoid_tags<br>weather_tags · safe_for_pregnancy"]
        E2["populate-product-ingredients.ts<br>junction table + position weights"]
        E3["compute-idf.ts<br>IDF weights for all ingredients"]
        E4["embed-products.ts<br>Gemini Embedding 2 batch"]
        E5["compute-similarities.ts<br>TF-IDF + Jaccard, top-50/product"]
    end

    T_PROD --> E1 --> E2 --> E3 --> E4 --> E5
    T_ING --> E2

    E2 --> T_PI[("product_ingredients")]
    E5 --> T_SIM[("product_similarities")]
```

## 2. Error Handling & Idempotency

All scripts follow these rules:

1. **Record-level validation**: Each record is validated before insert. Invalid records are logged to `logs/{script}-errors.jsonl` with source file, record key, and error reason, then skipped.
2. **Idempotent upserts**: All scripts use `ON CONFLICT DO UPDATE` (or `DO NOTHING` where appropriate) keyed by the table's primary key. Safe to re-run.
3. **Batch processing**: Records are processed in chunks (default 500). A failed chunk is retried once, then individual records are processed one-by-one to isolate the bad record.
4. **Progress reporting**: Each script logs progress every 1000 records and reports a final summary: total, inserted, updated, skipped, errors.
5. **Transaction boundaries**: Each batch chunk is a single transaction. No full-table transactions (too large for 58K products).

## 3. Script Details

### 3.1 `seed-ingredients.ts`

**Source:** `.drafts/skinsort/raw/2026-02-24/ingredients.json`

**Input format:**
```json
{
  "slug": "niacinamide",
  "name": "Niacinamide",
  "description": "Niacinamide is a form of Vitamin B3...",
  "safety_label": "good",
  "functions": ["Antioxidant", "Skin Conditioning"],
  "concerns": [],
  "inci_name": "NIACINAMIDE",
  "cosing_id": "36834",
  "prevalence_pct": "12.5%",
  "source_url": "https://skinsort.com/ingredients/niacinamide"
}
```

**Transforms:**
1. Parse JSON array (~28K entries)
2. Normalize `function_tags` from `functions[]` — map to standardized categories:
   - `Antioxidant` → `antioxidant`
   - `Skin Conditioning` → `skin_conditioning`
   - `Humectant` → `humectant`
   - `UV Filter` → `uv_filter`
   - `Preservative` → `preservative`
   - `Perfuming` → `fragrance`
   - etc.
3. Parse `prevalence_pct` string to float: `"12.5%" → parseFloat("12.5") / 100 = 0.125`. Handle missing/malformed values as `null`.
4. Set `idf_weight = NULL` (computed later by `compute-idf.ts` from actual product_ingredients frequency)
5. Batch upsert into `ingredients` table (slug as PK, `ON CONFLICT DO UPDATE`)

### 3.2 `seed-products.ts`

**Source:** `.drafts/skinsort/parsed/2026-02-25/product_*.jsonl` (1158 files)

**Input format:**
```json
{
  "slug": "cerave/moisturizing-cream",
  "name": "Moisturizing Cream",
  "brand": "CeraVe",
  "category": "General moisturizer",
  "description": "General moisturizer with 24 ingredients...",
  "image_url": "https://storage.skinsort.com/...",
  "ingredients_text": "Aqua, Glycerin, Cetearyl Alcohol...",
  "ingredient_slugs": ["water", "glycerin", "cetearyl-alcohol", ...],
  "suited_for": ["dry skin", "sensitive skin"],
  "cool_features": ["It is vegan, cruelty-free, and reef safe"],
  "source_url": "https://skinsort.com/products/cerave/moisturizing-cream"
}
```

**Transforms:**
1. Stream-read all 1158 JSONL files
2. **Canonicalize `ingredient_slugs[]`** (critical — source data contains junk tokens):
   - Trim whitespace, lowercase
   - Drop known junk tokens: `"click-here"`, `"see-full-list"`, marketing phrases, empty strings
   - Deduplicate (preserve order — INCI ordering matters)
   - Resolve known aliases (e.g. `"aqua"` → `"water"`, `"parfum"` → `"fragrance"`)
   - Log rejected/unresolved slugs to `logs/seed-products-rejected-slugs.jsonl` for manual review
   - Validation: skip products with 0 valid ingredient slugs after cleanup
3. **Normalize `category`** — apply category normalization mapping (Section 4), store both `raw_category` (original) and `category` (normalized group)
4. Parse `cool_features[]` to extract booleans:
   - Matching rules (case-insensitive substring match on each element):
     - `/\bvegan\b/i` → `is_vegan = true`
     - `/\bcruelty[- ]free\b/i` → `is_cruelty_free = true`
     - `/\breef[- ]safe\b/i` → `is_reef_safe = true`
     - `/\bfungal[- ]acne\b/i` → tag `fungal_acne_safe` for future use
   - Default: `false` (not `null`) when not matched — unknown ≠ certified
   - Preserve raw `cool_features[]` in a separate column for audit
5. Batch upsert into `products` table (slug as PK, ON CONFLICT UPDATE)

### 3.3 `enrich-products.ts`

Enriches products with computed fields based on ingredient analysis.

**Computations:**
1. **`key_actives`** — cross-reference `ingredient_slugs` against known active ingredient groups (using canonical hyphenated slugs matching the `ingredients` table PKs):
   - retinol, niacinamide, ascorbic-acid, 3-o-ethyl-ascorbic-acid, hyaluronic-acid, sodium-hyaluronate, salicylic-acid, glycolic-acid, lactic-acid, ceramide-np, ceramide-ap, ceramide-eop, peptides, palmitoyl-tripeptide-1, bakuchiol, tranexamic-acid, arbutin, centella-asiatica-extract, madecassoside, allantoin, zinc-oxide, zinc-pca, caffeine, squalane, bisabolol, etc.
   - **Important**: `key_actives` stores the actual ingredient slugs found (hyphenated), NOT group names. Scoring engine maps these to groups via the Active Group Mapping table.
2. **`avoid_tags`** — detect presence of commonly avoided ingredient groups:
   - `fragrance`: parfum, linalool, limonene, citronellol, geraniol, etc.
   - `sulfates`: sodium-laureth-sulfate, sodium-lauryl-sulfate
   - `parabens`: methylparaben, propylparaben, butylparaben
   - `silicones`: dimethicone, cyclomethicone, cyclopentasiloxane
   - `drying_alcohols`: alcohol-denat, sd-alcohol
   - `essential_oils`: specific EO slugs
   - `chemical_sunscreens`: oxybenzone, octinoxate, octocrylene
3. **`weather_tags`** — based on product category + ingredients:
   - `hydrating`: contains humectants (HA, glycerin) + emollients
   - `lightweight`: gel/fluid texture, no heavy occlusives
   - `mattifying`: contains oil-absorbing ingredients
   - `occlusive`: contains petrolatum, shea butter, heavy oils
   - `spf`: sunscreen category or contains UV filters
4. **`price_tier`** — initially unset (no price data in SkinSort), default to `'balanced'`
5. **`safe_for_pregnancy`** — default `false` (conservative). Set to `true` only when ALL ingredient slugs are resolved AND none are in the unsafe list: retinol, retinyl-palmitate, tretinoin, adapalene, tazarotene, hydroquinone, oxybenzone, avobenzone, salicylic-acid (at position < 5). Products with unresolved ingredients remain `false` (unknown = unsafe).

### 3.4 `populate-product-ingredients.ts`

Populates the junction table with position ordering and weights.

```typescript
for (const product of products) {
  const rows = product.ingredient_slugs.map((slug, i) => ({
    product_slug: product.slug,
    ingredient_slug: slug,
    position: i,
    position_weight: Math.max(Math.pow(0.9, i), 0.01),  // exponential decay, floored at 0.01
  }));
  // Filter to only slugs that exist in ingredients table (avoid FK violations)
  const validSlugs = new Set(existingIngredientSlugs); // pre-loaded Set
  const validRows = rows.filter(r => validSlugs.has(r.ingredient_slug));
  await db.transaction(async (tx) => {
    // Delete existing rows first for true idempotency
    await tx.delete(productIngredients)
      .where(eq(productIngredients.product_slug, product.slug));
    if (validRows.length > 0) {
      await tx.insert(productIngredients).values(validRows);
    }
  });
}
```

### 3.5 `compute-idf.ts`

Computes IDF weights for all ingredients based on actual product prevalence.

```typescript
// For each ingredient, count how many products contain it
const totalProducts = await db.select({ count: count() }).from(products);
const ingredientCounts = await db
  .select({
    slug: productIngredients.ingredientSlug,
    count: count(),
  })
  .from(productIngredients)
  .groupBy(productIngredients.ingredientSlug);

// IDF = max(0, log(N / (df + 1)))  — floored at 0 to prevent negative weights for ubiquitous ingredients
for (const { slug, count: df } of ingredientCounts) {
  const idf = Math.max(0, Math.log(totalProducts / (df + 1)));
  await db.update(ingredients)
    .set({ idf_weight: idf })
    .where(eq(ingredients.slug, slug));
}
```

### 3.6 `embed-products.ts`

Batch generate embeddings via Gemini Embedding 2.

**Text cleaning before embedding** (critical — source descriptions are malformed):
1. Fix missing whitespace: `"Serumwith"` → `"Serum with"` (regex: `/([a-z])([A-Z])/g` → `$1 $2`)
2. Remove boilerplate: strip `"... with N ingredients"` suffix patterns
3. Normalize whitespace: collapse multiple spaces, trim
4. **Fallback for short/empty descriptions** (<20 chars): use `"{name} by {brand} - {category} for {suited_for}"` instead

```
Input text per product (after cleaning):
  "{name} {brand} {category} {suited_for.join(' ')} {key_actives.join(' ')} {cleanedDescription}"

Batch size: 100 products
Model: gemini-embedding-2, outputDimensionality: 1536
Rate limit: respect Gemini quotas, ~100 req/min
```

Runs incrementally: only products where `description_embedding IS NULL`.

**Re-embedding trigger**: If cleaning logic changes, use an `embedding_input_hash` (SHA256 of the concatenated input text) to detect stale embeddings and re-embed.

### 3.7 `compute-similarities.ts`

Daily batch job for pre-computing top-50 dupes per product.

**Algorithm:**
1. Load all product ingredient vectors (sparse TF-IDF representation)
2. For each product category, compute pairwise similarities within category
3. **Candidate generation** (for categories with >5K products): only compare products that share at least 3 non-ubiquitous ingredients (IDF > 1.0) to avoid O(n^2) blowup
4. Combine three similarity signals:
   ```
   score = ingredient_sim × 0.45 + function_sim × 0.35 + attribute_sim × 0.20
   ```
5. Store top-50 per product in `product_similarities` using `DELETE + INSERT` per product (idempotent full-refresh)
6. Estimated runtime: <15 minutes for 58K products (avg ~3.8K/category; large categories use candidate generation)

**Category constraint:** Only compare products within same normalized category group.

## 4. Category Normalization

SkinSort categories need normalization for consistent filtering. Both `raw_category` (original) and `category` (normalized) are stored.

| Raw Category | Normalized Group |
|-------------|-----------------|
| Face cleanser, Makeup remover, Micellar water, Oil cleanser | cleanser |
| Toner, Mist, Facial spray | toner |
| Serum, Ampoule, Essence, Booster | serum |
| General moisturizer, Day moisturizer, Night cream, Eye moisturizer | moisturizer |
| Sunscreen | sunscreen |
| Eye cream, Eye serum | eye_care |
| Overnight mask, Face mask, Sheet mask, Peel-off mask | mask |
| Emulsion, Gel cream | emulsion |
| Body lotion, Body wash, Hand cream, Body oil, Body scrub | body_care |
| Styling creams & spray, Shampoo, Conditioner, Hair mask, Hair oil | hair_care |
| Lip balm, Lip treatment, Lip mask | lip_care |
| Face primer, BB cream, CC cream | base_makeup |
| Exfoliator, Peeling gel, Scrub | exfoliator |
| Spot treatment, Acne patch | spot_treatment |
| *(unmapped)* | other |

**Pre-processing rules:** (1) Trim whitespace, (2) case-insensitive comparison (lowercase both sides), (3) exact match against mapping table, (4) unmapped → `'other'`. Raw SkinSort categories use title-case (e.g., "Face cleanser").

**Unmapped handling:** Any category not in the mapping is assigned `other` and logged to `logs/unmapped-categories.jsonl` for review. Target: <1% of products in `other` after initial mapping pass.

## 5. Execution Order

```
Phase 1 (one-time seed):
  1. seed-ingredients.ts
  2. seed-products.ts
  3. enrich-products.ts
  4. populate-product-ingredients.ts
  5. compute-idf.ts

Phase 2 (requires AI API):
  6. embed-products.ts  (incremental, can run in batches)

Phase 3 (requires IDF):
  7. compute-similarities.ts

Daily cron (GitHub Actions):
  - embed-products.ts (new/updated products)
  - compute-similarities.ts (full recompute)
```

## 6. Local Test Dataset

For unit testing and benchmarks, create a small fixture dataset:

- `datasets/fixtures/products-100.json` — 100 representative products across categories
- `datasets/fixtures/ingredients-500.json` — 500 most common ingredients
- `datasets/fixtures/similarities-100.json` — pre-computed similarities for the 100 products
- `datasets/benchmarks/search-queries.json` — 50 search queries with expected results
- `datasets/benchmarks/dupe-pairs.json` — 30 known dupe pairs for accuracy evaluation
