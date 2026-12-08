# Scoring Engine Design

> Ref: `docs/DESIGN.md` Section 3.2, `docs/research/claude-recommendation-system-design.md` Sections 7, 12

## 1. Engine Pipeline

```mermaid
flowchart LR
    subgraph Input
        P["User Profile"]
        W["Weather Data"]
        C["Product Catalog<br>(~58K)"]
    end

    P --> HF
    C --> HF

    subgraph Engine["Shared Scoring Engine"]
        HF["Hard Filter<br>~1500 candidates"] --> SC["Scorer<br>multi-signal"] --> WA["Weather<br>Adjuster"] --> RK["Ranker<br>top-K"]
    end

    W --> WA
    RK --> OUT["Top-20 products<br>with scores +<br>match reasons"]
```

## 2. Hard Filter

Eliminates products that violate hard constraints. Order matters for performance (most selective first).

```mermaid
flowchart TD
    ALL["~58K products"] --> F1

    F1{"is_pregnant OR<br>intent.pregnancySafe?"} -- Yes --> PREG["Exclude:<br>safe_for_pregnancy = false"] --> F2
    F1 -- No --> F2

    F2["Exclude: avoid_tags<br>intersects user avoid_ingredient_tags<br>(merged from profile + intent)"] --> F3
    F3["Filter: price_tier<br>in BUDGET_TIERS[budget]"] --> F4
    F4["Filter: certifications<br>vegan · reef_safe · cruelty_free"] --> F5
    F5["Filter: suited_for<br>intersects skinTypeTags<br>OR has no skin-type tags<br>(concern-only is OK)"] --> F6
    F6{"age under_18?"} -- Yes --> AGE["Exclude products where<br>key_actives contains any of:<br>ACTIVE_GROUPS.retinoids"] --> F7
    F6 -- No --> F7
    F7{"intent.mustHaveActives<br>non-empty?"} -- Yes --> MUST["Exclude products where<br>key_actives does NOT contain<br>ALL required actives"] --> OUT
    F7 -- No --> OUT["~300-1500<br>candidates"]
```

> **Intent-level filters**: When called from search, the hard filter accepts an optional `SearchIntent` object. Profile-based fields (`is_pregnant`, `avoidTags`, `certifications`) are merged with intent-level equivalents (`pregnancySafe`, `avoidTags`, `mustHaveActives`). On intent parser failure for anonymous users, the system applies no intent-level filters (documented limitation — query-text-based safety heuristics are not implemented for MVP).

### Budget Tier Mapping

| User Budget | Allowed Tiers |
|-------------|--------------|
| drugstore | `[drugstore]` |
| balanced | `[drugstore, balanced]` |
| professional | `[drugstore, balanced, professional]` |
| luxury | `[drugstore, balanced, professional, luxury]` |

### Skin Type Tag Mapping

Maps user skin type to real `suited_for` values in the dataset (human-readable strings, NOT snake_case):

| User Skin Type | Matched `suited_for` values |
|---------------|-------------|
| oily / starts with "O" (Baumann) | `["oily skin", "combination skin"]` |
| dry / starts with "D" (Baumann) | `["dry skin", "combination skin"]` |
| combination | `["combination skin", "oily skin", "dry skin"]` |
| sensitive | `["sensitive skin"]` |
| normal / other | *matches all* (no skin type filter applied) |

> **Important**: `suited_for` values in the source data are human-readable strings like `"dry skin"`, `"oily skin"`, `"sensitive skin"`. The mapping must use these exact strings for array overlap matching.

## 3. Scorer

### 3.1 Scoring Formula

```
finalScore = concernScore  x 0.45
           + activesScore  x 0.30
           + ageSexScore   x 0.15
           + weatherScore  x 0.10
```

### 3.2 Concern Score (weight: 0.45)

Measures overlap between user's skin concerns and product's `suited_for` tags.

```
concernScore = (# user concerns matched by product) / (# user concerns)
```

If user has no concerns, default score = 0.5.

**Concern-to-tag mapping** (maps user concerns to real `suited_for` values in dataset):

| User Concern | Product `suited_for` values (exact strings) |
|-------------|------------------------|
| acne | `"fighting acne"` |
| dark_spots | `"dark spots"`, `"brightening skin"` |
| aging | `"anti aging"` |
| sensitivity | `"sensitive skin"` |
| pores | `"reducing pores"` |
| dark_circles | `"dark circles"` |
| hydration | `"dry skin"` |
| redness | `"redness"` |
| scar_healing | `"scar healing"` |
| sun_protection | `"sun protection"` |

> **Note**: This mapping must be validated against the full set of distinct `suited_for` values from the 58K product dataset. Any unmapped values should be logged during enrichment for review. Products with `suited_for` values that only contain concern-type phrases (not skin-type phrases) should NOT be excluded by the skin type hard filter.

### 3.3 Actives Score (weight: 0.30)

Measures overlap between expected active ingredients (based on concerns) and product's `key_actives`.

```
activesScore = (# expected actives found in product) / (# total expected actives)
```

**Active Group Mapping** (maps group names to canonical `key_actives` slugs from `enrich-products.ts`):

| Group | Canonical Slugs |
|-------|----------------|
| retinoids | `retinol`, `retinyl-palmitate`, `tretinoin`, `adapalene`, `bakuchiol` |
| aha | `glycolic_acid`, `lactic_acid`, `mandelic_acid`, `tartaric_acid` |
| bha | `salicylic_acid` |
| vitamin_c | `ascorbic-acid`, `3-o-ethyl-ascorbic-acid`, `sodium-ascorbyl-phosphate` |
| niacinamide | `niacinamide` |
| peptides | `peptides`, `palmitoyl-tripeptide-1`, `acetyl-hexapeptide-3` |
| zinc | `zinc-oxide`, `zinc-pca` |
| tranexamic_acid | `tranexamic-acid` |
| centella | `centella-asiatica-extract`, `madecassoside`, `asiaticoside` |
| allantoin | `allantoin` |
| ceramides | `ceramide-np`, `ceramide-ap`, `ceramide-eop` |
| bisabolol | `bisabolol` |
| hyaluronic_acid | `hyaluronic-acid`, `sodium-hyaluronate` |
| glycerin | `glycerin` |
| squalane | `squalane` |
| caffeine | `caffeine` |
| vitamin_k | `phytonadione`, `vitamin-k` |
| uv_filter | `octisalate`, `homosalate`, `octocrylene`, `avobenzone`, `ensulizole` |
| titanium_dioxide | `titanium-dioxide` |

**Expected actives by concern** (uses group names, resolved to slugs via mapping above):

| Concern | Expected Active Groups |
|---------|-----------------|
| acne | bha, niacinamide, aha, zinc |
| dark_spots | vitamin_c, niacinamide, aha, tranexamic_acid |
| aging | retinoids, peptides, aha, vitamin_c |
| sensitivity | centella, allantoin, ceramides, bisabolol |
| pores | bha, niacinamide, retinoids |
| dark_circles | caffeine, vitamin_k, peptides |
| hydration | hyaluronic_acid, glycerin, ceramides, squalane |
| redness | centella, allantoin, niacinamide, bisabolol |
| scar_healing | vitamin_c, niacinamide, centella, retinoids |
| sun_protection | uv_filter, zinc, titanium_dioxide |

The `activesScore` denominator uses the **deduplicated** set of expected actives (if multiple concerns map to the same active, count it once).

### 3.4 Age/Sex Score (weight: 0.15)

```
ageSexScore = clamp(base + sexBonus + ageBonus, 0.0, 1.0)

base = 0.50

sexBonus:
  male   → +0.10 if product has "mattifying" in weather_tags
  female → +0.10 if product has "hydrating" in weather_tags
  other/unknown → 0

ageBonus:
  under_18 → +0.10 if suited_for includes "sensitive skin"
  18_24    → +0.10 if key_actives includes niacinamide or vitamin_c
  25_34    → +0.10 if key_actives includes any of [vitamin_c, aha, retinoids]
  35_44    → +0.15 if key_actives includes any of [retinoids, peptides]
  45_plus  → +0.15 if key_actives includes peptides OR weather_tags includes "occlusive"
```

If user age or sex is missing/unknown, use `base` score only (0.50).

### 3.5 Weather Score (weight: 0.10)

```
weatherScore = clamp(base + humidityAdj + uvAdj + tempAdj, 0.0, 1.0)

base = 0.50

humidityAdj (based on product weather_tags):
  humidity < 40% (dry):   +0.20 if "hydrating", -0.15 if "mattifying"
  humidity > 70% (humid): +0.20 if "lightweight", -0.15 if "occlusive"
  40-70%: 0

uvAdj:
  UV index > 6 (high): +0.25 if "spf" in weather_tags
  UV <= 6: 0

tempAdj:
  temp < 15C (cold): +0.10 if "occlusive", -0.10 if "lightweight"
  temp >= 15C: 0
```

**If weather data is unavailable** (OpenMeteo timeout/error): use `weatherScore = 0.50` (neutral) and set `meta.weatherCondition = "default"` in response.

**Weather hash for caching:**

```
weatherHash = "{humidity_bucket}-{uv_bucket}-{temp_bucket}"
  humidity_bucket = round(humidity / 10) * 10       (e.g. 60)
  uv_bucket       = round(uvIndex / 2) * 2          (e.g. 6)
  temp_bucket     = hot(>25) | warm(15-25) | cool(5-15) | cold(<5)
```

## 4. Match Reasons

Each scored product includes human-readable `matchReasons[]`:

```
"Contains niacinamide and BHA for acne"
"Lightweight formula for humid weather"
"Matches your oily skin type"
"Budget-friendly drugstore option"
"Pregnancy-safe ingredients"
```

## 5. Score Breakdown Response

```typescript
interface ScoreBreakdown {
  concern: number;    // 0.0 - 1.0
  actives: number;    // 0.0 - 1.0
  ageSex: number;     // 0.0 - 1.0
  weather: number;    // 0.0 - 1.0
  final: number;      // weighted sum
}
```

## 6. Dupe Similarity Scoring

Separate from recommendation scoring. Used for product-to-product comparison.

```mermaid
flowchart LR
    subgraph Signals["Three Similarity Signals"]
        S1["S1: Ingredient Similarity<br>TF-IDF weighted cosine<br>weight: 0.45"]
        S2["S2: Function Profile<br>Cosine on ~25-dim vectors<br>weight: 0.35"]
        S3["S3: Attribute Match<br>Jaccard on tag sets<br>weight: 0.20"]
    end

    S1 --> COMBINE["dupeScore =<br>S1 x 0.45 + S2 x 0.35 + S3 x 0.20"]
    S2 --> COMBINE
    S3 --> COMBINE

    CAT["Category<br>Constraint"] -->|"same category<br>only"| COMBINE
    COMBINE --> TOP["Top-50<br>per product"]
```

### S1: Ingredient Similarity (TF-IDF Weighted Cosine)

For products A and B, construct sparse TF-IDF vectors where each dimension is an ingredient:

```
vec_A[i] = idf_weight[i] × position_weight(pos_A[i])
vec_B[i] = idf_weight[i] × position_weight(pos_B[i])

S1 = cosine_similarity(vec_A, vec_B)
```

### S2: Function Profile Cosine

Construct ~25-dimensional function vectors where each dimension is a function category (humectant, emollient, etc.):

```
vec_A[f] = sum(function_multiplier[f] × position_weight(pos) for each ingredient with function f)
S2 = cosine_similarity(vec_A, vec_B)
```

### S3: Attribute Match (Jaccard)

```
// Derive certifications set from boolean flags on products table:
// certifications(p) = ['vegan' if p.is_vegan, 'reef_safe' if p.is_reef_safe, 'cruelty_free' if p.is_cruelty_free]

attrs_A = set(suited_for) ∪ set(key_actives) ∪ certifications(A)
attrs_B = set(suited_for) ∪ set(key_actives) ∪ certifications(B)
S3 = |attrs_A ∩ attrs_B| / |attrs_A ∪ attrs_B|
```

All three signals are in `[0, 1]`. Final `dupeScore` is also in `[0, 1]`.

### Position Weighting

```
position_weight(pos) = max(0.9 ^ pos, 0.01)  -- floor at 0.01 to avoid over-interpreting tail positions

Position 0 (first):  1.000
Position 1:          0.900
Position 2:          0.810
Position 5:          0.590
Position 10:         0.349
Position 20:         0.122
Position 30:         0.042
Position 50+:        0.010 (floor)
```

### Function Category Multipliers

| Category | Multiplier | Rationale |
|----------|-----------|-----------|
| Active/efficacy (retinol, niacinamide, vitamin C) | 3.0x | Defines product purpose |
| Product-defining (surfactants, SPF filters) | 2.5x | Category-specific |
| Core moisturizing (humectants, emollients, occlusives) | 2.0x | Base formulation |
| Soothing (centella, allantoin, bisabolol) | 1.5x | Skin benefit |
| Formulation helpers (emulsifiers, thickeners) | 0.5x | Not consumer-relevant |
| Preservatives | 0.3x | Minimal differentiator |
| Fragrance | 0.3x | Not efficacy-related |

## 7. Edge Cases

| Condition | Behavior |
|-----------|----------|
| Empty `ingredient_slugs` | Skip enrichment; `activesScore = 0`; product still eligible for hard filter pass |
| Empty `key_actives` | `activesScore = 0` |
| Empty `suited_for` | Passes skin type filter (no restriction); `concernScore = 0` (no suited_for overlap possible) |
| All-unknown ingredients (none in DB) | `safe_for_pregnancy = false`; `activesScore = 0`; low ranking but not excluded |
| Missing weather input | `weatherScore = 0.50` (neutral default) |
| User has no concerns | `concernScore = 0.50` (neutral default) |
| User has no avoid tags | No avoid-tag filter applied |
| User budget not set | Default to `balanced` (allows drugstore + balanced) |
| Zero candidates after hard filter | Return empty results with `meta.totalCandidates = 0` |

All component scores are guaranteed in `[0.0, 1.0]`. Final score is also in `[0.0, 1.0]`.

## 8. Testing

### Unit Test Cases

- Hard filter: each filter stage independently (pregnancy, avoid, budget, cert, skin type, age)
- Scorer: known profile x product combinations with expected score ranges
- Weather: all weather condition combinations
- Match reasons: verify human-readable output

### Benchmark Dataset

- 30 known dupe pairs from SkinSort (ground truth)
- 50 recommendation queries with expected top-5 products
- Precision@10, Recall@10, NDCG metrics
