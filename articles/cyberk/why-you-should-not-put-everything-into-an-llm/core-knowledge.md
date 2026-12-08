# Skincare Recommendation System — Architecture Design

> Version: 1.0 | March 2026
> Stack: Cloudflare Workers · Hono · Drizzle · Neon PostgreSQL · Upstash Redis · Vercel AI SDK · Google Gemini

## 1. System Goals

Build a skincare recommendation system that:

1. **Recommends products** based on user skin profile, concerns, and weather conditions
2. **Finds dupes** — similar/cheaper alternatives to any given product
3. **Looks up external products** via image upload (OCR)
4. **Searches semantically** — natural language queries in English

**Scope for MVP:** Simple evaluation UI (image upload only, no camera), full backend with unit tests, test scripts, and local benchmark datasets.

## 2. High-Level Architecture

```mermaid
graph TB
    subgraph Clients
        SPA["React SPA (apps/web)<br>Quiz form · Upload image<br>Search bar · Product cards"]
    end

    SPA -->|"oRPC (type-safe)"| API

    subgraph API["API Layer — apps/server · Hono + oRPC on CF Workers"]
        R1["Profile<br>Router"]
        R2["Recommend<br>Router"]
        R3["External Lookup<br>Router"]
        R4["Search<br>Router"]

        subgraph ENGINE["Shared Scoring Engine"]
            HF["Hard Filter"] --> SC["Scorer"] --> WA["Weather<br>Adjuster"] --> RK["Ranker<br>(top-K)"]
        end

        R1 --> ENGINE
        R2 --> ENGINE
        R3 --> ENGINE
        R4 --> ENGINE
    end

    ENGINE --> NEON[("Neon PostgreSQL + pgvector<br>products · profiles<br>embeddings · similarities")]
    ENGINE --> REDIS[("Upstash Redis<br>rec cache · search cache")]
    API --> GEMINI["Google Gemini AI<br>flash-lite · flash · embedding"]
    API --> EXT["External APIs<br>OpenMeteo · OpenBeautyFacts"]
```

## 3. Core Components

### 3.1 Feature Matrix

| Feature | Input | Output | AI Required | Latency Target |
|---------|-------|--------|-------------|----------------|
| Personalized Recommendation | Quiz profile + weather | Top-20 products | No | <100ms (cache miss) |
| Dupe Finding (internal) | Product slug | Top-50 similar | No (batch pre-computed) | <5ms |
| External Product Lookup | Image upload | Product info + Top-20 dupes | Gemini Flash (OCR) | <2.5s |
| Semantic Search | Natural language query | Top-20 products | Flash-Lite (intent) + Embedding | <700ms |

### 3.2 Shared Scoring Engine

Recommendation and search features share a scoring engine with 4 stages (dupe finding uses pre-computed similarity tables; external lookup uses IDF-weighted containment — see respective design docs):

```mermaid
flowchart LR
    Input --> HF["Hard Filter"] --> SC["Scorer"] --> WA["Weather Adjuster"] --> RK["Ranker"] --> Output
```

**Hard Filter** — eliminates products that violate hard constraints:
- Pregnancy-unsafe ingredients when `is_pregnant` or `intent.pregnancySafe` (retinoids, hydroquinone, oxybenzone, high-position salicylic acid — conservative heuristic, no concentration data available)
- User-avoided ingredient tags (fragrance, sulfates, parabens, etc.)
- Budget tier mismatch (note: all products default to `'balanced'` until price data is available)
- Certification requirements (vegan, reef-safe, cruelty-free)
- Skin type incompatibility
- Age gate (under_18: exclude retinoids)

**Scorer** — weighted multi-signal scoring:
```
finalScore = concernScore × 0.45
           + activesScore × 0.30
           + ageSexScore  × 0.15
           + weatherScore × 0.10
```

**Weather Adjuster** — modifies scores based on real-time weather (humidity, UV index, temperature) from OpenMeteo API.

**Ranker** — sorts scored products, returns top-K with match reasons and score breakdown.

### 3.3 AI Model Stack

| Model | Task | Pricing | Usage |
|-------|------|---------|-------|
| `gemini-2.5-flash-lite` | Intent parsing, structured JSON | $0.10/$0.40 per 1M tokens | Semantic search |
| `gemini-2.5-flash-preview` | OCR from product image | $0.50/$3.00 per 1M tokens | External lookup |
| `gemini-embedding-2` | Vector embeddings (1536 dims via MRL) | Preview (TBD) | Semantic search, product indexing |

All AI calls go through **Vercel AI SDK** directly to Google Gemini API.

### 3.4 Dupe Finding Engine

Two-layer similarity computation inspired by SkinSort:

**Layer 1 — Ingredient Similarity (weight: 0.45)**
- TF-IDF weighted sparse vectors (20K ingredient vocabulary)
- Position-based weighting: `w(i) = 0.9^i` (exponential decay for INCI concentration ordering)
- IDF naturally downweights ubiquitous ingredients (Water, Glycerin)

**Layer 2 — Functional Profile Similarity (weight: 0.35)**
- ~25-dimension function-category vectors (humectant, emollient, surfactant, antioxidant, etc.)
- CosIng database for ingredient function classification

**Layer 3 — Attribute Match (weight: 0.20)**
- Category constraint (same category only)
- Skin type suitability overlap
- Active ingredient overlap
- Certification match

Pre-computed daily via batch job, top-50 per product stored in `product_similarities` table.

## 4. Monorepo Structure

```mermaid
graph LR
    subgraph apps["apps/"]
        server["server/<br>Hono + oRPC (CF Workers)<br>routers/ · engine/ · ai/<br>services/ · lib/"]
        web["web/<br>React SPA (eval UI)<br>routes/ · components/"]
    end
    subgraph packages["packages/"]
        api["api/ — oRPC contract"]
        db["db/ — Drizzle schema"]
        auth["auth/ — Better-Auth"]
        env["env/ — validation"]
        testing["testing/ — PGlite"]
        ui["ui/ — shared components"]
    end
    subgraph scripts["scripts/"]
        seed["seed-products.ts<br>seed-ingredients.ts"]
        batch["embed-products.ts<br>compute-similarities.ts"]
        bench["benchmark.ts"]
    end
    subgraph datasets["datasets/"]
        fix["fixtures/"]
        bm["benchmarks/"]
    end

    web --> api --> server
    server --> db
    server --> auth
    server --> env
```

## 5. Infrastructure & Deployment

| Service | Purpose | Cost |
|---------|---------|------|
| Cloudflare Workers | API runtime | Free tier |
| Neon PostgreSQL | Database + pgvector | Paid tier (~$19/mo, 10 GB) |
| Upstash Redis | Caching | Free tier / ~$0.02/mo |
| Google Gemini AI | Intent parsing, OCR, embeddings | ~$1-5/mo |
| OpenMeteo | Weather API | Free |
| Open Beauty Facts | Optional product enrichment | Free |
| GitHub Actions | Daily batch jobs (embed, similarity) | Free (2000 min/mo) |

**Total estimated cost: <$5/month**

## 6. Data Sources

| Source | Data | Volume | Format |
|--------|------|--------|--------|
| SkinSort (parsed) | Products with ingredients, categories, suited_for | ~58K products (1158 JSONL files) | JSONL |
| SkinSort (raw) | Ingredient database with functions, concerns, INCI names | ~28K ingredients | JSON |
| Open Beauty Facts | Additional product data with barcodes | ~64K entries | JSONL |
| CosIng (EU) | Ingredient function classification | ~30K ingredients | CSV (external) |

### Data Model Summary

**Product** — slug, name, brand, category, ingredients_text, ingredient_slugs[], suited_for[], cool_features[], image_url, description
**Ingredient** — slug, name, description, functions[], concerns[], inci_name, cosing_id, prevalence_pct, safety_label
**User / Auth** — Better-Auth managed tables (`user`, `session`, `account`, `verification`) auto-generated via migration. `user_profiles` links to `user.id`.

## 7. Cross-Cutting Concerns

### 7.1 Caching Strategy (canonical key formats)

All cache keys are defined here as the single source of truth:

| Feature | Key Format | TTL | Storage |
|---------|-----------|-----|---------|
| Recommendation | `rec:{userId}:v{profileVersion}:{weatherHash}:{category}` | 1-6h (dynamic by weather) | Redis |
| Search | `search:{sha256(query)}:{userId\|'anon'}:v{profileVersion\|0}:{weatherHash}:L{limit}` | 1h | Redis |
| External lookup | `cache_key` = SHA256(sorted normalized ingredient slugs) | 7 days | DB table |

- **Profile version bump** on update → new cache key → automatic miss for rec + search
- **Weather hash** format: `{humidity_bucket}-{uv_bucket}-{temp_bucket}` (see scoring-engine.md Section 3.5)

### 7.2 Observability
- **CF Workers logs** — request-level logging with requestId correlation
- **Alerts** — error rate >5%, latency p95 thresholds

### 7.3 Testing Strategy
- **Unit tests** — Bun test runner, PGlite for in-memory Postgres
- **Test fixtures** — small product/ingredient subsets for deterministic testing
- **Benchmark datasets** — curated query-result pairs for scoring accuracy evaluation
- **Integration tests** — end-to-end API testing with mock AI responses

### 7.4 Security
- Better-Auth for user authentication
- Rate limiting: 30 req/min (search), 10 req/min (OCR)
- No sensitive data in cache keys
- Environment variable validation via `packages/env`

## 8. Key Design Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| No dedicated vector DB | pgvector on Neon | 100K products is small; pre-computed similarities cover 99% of queries; $0 extra cost |
| Batch similarity computation | GitHub Actions daily job | Within-category pairwise (~3.8K avg/category) takes <15 min; candidate generation for large categories; no real-time ANN needed |
| Gemini over Claude/OpenAI | Google Gemini via Vercel AI SDK | 2-5x cheaper for intent parsing; embedding model supports multimodal; single API key |
| Direct Google AI calls | No observability proxy | Simpler architecture; Helicone removed due to region compatibility issues |
| Simple UI for MVP | React SPA with upload | Evaluate backend accuracy first; no camera/AR complexity |
| TF-IDF + multi-signal scoring | Hybrid scoring | Proven by SkinSort/SKINSKOOL at production scale; interpretable; computationally trivial at 100K. Internal dupes use 3-signal cosine; external lookup uses IDF-weighted containment (see design docs). |

## 9. References

- `docs/research/claude-recommendation-system-design.md` — Draft system design (primary reference)
- `docs/research/claude-findupe-solution1.md` — Dupe finding algorithms
- `docs/research/claude-findupe-solution2.md` — Dupe finding implementation details
- `docs/research/claude-findupe-infra.md` — Infrastructure for similarity computation
- `docs/research/claude-skincare-datasource.md` — Data source evaluation
- `docs/research/claude-tasks.md` — Original task breakdown
