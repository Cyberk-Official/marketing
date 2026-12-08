# Outline — Data Pipeline for AI

> Bài viết kỹ thuật dạng case study. Cùng hệ thống skincare 58K products, nhưng góc nhìn khác với bài "Why you should not put everything into an LLM" (bài trước focus kiến trúc AI/deterministic, bài này focus dữ liệu).

---

## Metadata (English — dùng cho Thumbnail + SEO)

- **Tags:** Data Pipeline, AI Engineering
- **Headline:** Your AI Is Only As Smart As Your Data Pipeline
- **Title:** How We Turned 58,000 Messy Product Records Into an AI-Ready Dataset
- **Background image:** pipeline/data-flow diagram aesthetic

---

## Góc nhìn cốt lõi (The Big Insight)

**"AI không thông minh nhờ model. AI thông minh nhờ dữ liệu đã được dọn dẹp."**

Mọi người cuốn vào cuộc đua model (GPT-5, Claude Opus, Gemini Ultra) — nhưng thực tế, hầu hết AI products thất bại không phải vì model yếu mà vì **dữ liệu bẩn, thiếu cấu trúc, và chưa được enrichment đúng cách**. Bài viết này kể lại quá trình biến 58,000 bản ghi Products thô (JSONL) thành một dataset production-ready cho hệ thống recommendation skincare — từ việc xử lý junk tokens, normalize categories, tính IDF weights, đến pre-compute similarities.

---

## Dàn ý (Outline)

### Mở bài: "Garbage in, garbage out" không phải cliché — đó là thực tế hàng ngày

- Hook: mình có 58,000 sản phẩm skincare từ nguồn crawl. Nghe impressive. Vấn đề: hơn 10% chứa data rác mà không ai nhận ra cho đến khi AI bắt đầu recommend sai.
- "click-here" nằm trong ingredient list. Marketing phrases bị parse thành thành phần. Cùng một nguyên liệu tồn tại dưới 3 cái tên khác nhau.
- Nếu mình ném trực tiếp 58K records này vào embedding → search kết quả sẽ "trông có lý" nhưng sai về bản chất. Đây là cái bẫy nguy hiểm nhất của AI: **kết quả sai nhưng tự tin.**

---

### Phần 1: Anatomy of dirty data — cái bẫy nằm trong chi tiết

**Ý chính:** Dữ liệu nhìn sạch nhưng thực ra đầy mìn. Show 3 ví dụ thực tế:

1. **Junk tokens trong ingredient list:**
   - `"click-here"`, `"see-full-list"`, empty strings trộn lẫn với ingredients thật.
   - Không lỗi syntax → không trigger lỗi validation thông thường → chỉ thấy khi AI recommend sản phẩm "chứa click-here" trong thành phần.

2. **Ingredient aliasing:**
   - `"aqua"` và `"water"` là cùng một thứ, nhưng AI coi chúng là 2 ingredients khác nhau.
   - `"parfum"` vs `"fragrance"` — cùng một chất, 2 slugs → duplicate count, IDF lệch, similarity tính sai.

3. **Category chaos:**
   - `"Face cleanser"`, `"Micellar water"`, `"Oil cleanser"` — 3 tên khác nhau cho cùng 1 nhóm `cleanser`.
   - Nếu không normalize → similarity engine chỉ so sánh sản phẩm trong cùng raw category → bỏ lỡ hàng ngàn dupes thực tế.

---

### Phần 2: 7-step pipeline — từ raw data đến AI-ready

**Ý chính:** Pipeline không phải "script chạy 1 lần". Mỗi bước là 1 lớp tin tưởng (trust layer) được thiết kế để bắt lỗi sớm.

1. **Seed Ingredients** (28K records) — parse, normalize function tags, setup IDF = NULL (chưa tính).
2. **Seed Products** (58K records, 1158 JSONL files) — canonicalize slugs (drop junk, resolve aliases, deduplicate, preserve INCI order), normalize categories, parse boolean features (vegan, cruelty-free, reef-safe).
3. **Enrich Products** — compute derived fields: `key_actives`, `avoid_tags`, `weather_tags`, `safe_for_pregnancy`. Mỗi field là business logic thuần — không dùng AI.
4. **Populate Junction Table** — product × ingredient với position weights (exponential decay 0.9^i). Ingredients ở vị trí đầu (nồng độ cao) quan trọng hơn ingredients ở cuối.
5. **Compute IDF** — `log(N / (df + 1))` cho mỗi ingredient. Water xuất hiện trong 90% sản phẩm → IDF gần 0 → đúng: water không phân biệt sản phẩm nào cả. Niacinamide xuất hiện trong 12% → IDF cao → đúng: niacinamide là đặc trưng.
6. **Embed Products** — Gemini Embedding 2, batch 100, chỉ chạy trên products chưa có embedding. Nhưng trước khi embed: fix missing whitespace (`"Serumwith"` → `"Serum with"`), strip boilerplate, fallback cho descriptions quá ngắn.
7. **Compute Similarities** — TF-IDF weighted cosine + function profile + attribute Jaccard. Top-50 per product. Chỉ compare trong cùng category. Runtime: <15 phút cho 58K products.

**Key point:** 6/7 bước không dùng AI. AI chỉ xuất hiện ở bước 6 (embedding). Phần lớn "trí tuệ" nằm ở engineering — không phải ở model.

---

### Phần 3: Idempotency — pipeline phải chạy lại được mà không sợ

**Ý chính:** Data pipeline production khác script thử nghiệm ở 1 điểm: **phải chạy lại bất kỳ lúc nào mà không phá data**.

- Upsert (ON CONFLICT DO UPDATE) thay vì insert.
- Batch processing 500 records/chunk — fail thì retry chunk, rồi fallback xuống từng record để isolate bad record.
- Error logs riêng cho mỗi script (`logs/{script}-errors.jsonl`) → review sau.
- Progress tracking: mỗi 1000 records log 1 lần → biết pipeline đang ở đâu nếu bị crash.
- Embedding có `embedding_input_hash` — nếu input text thay đổi (vì logic clean thay đổi), tự detect stale embedding và re-embed. Không phải re-embed toàn bộ.

Trích kinh nghiệm: bước `canonicalize slugs` mình phải chạy lại 4 lần trước khi sạch. Nếu pipeline không idempotent, mỗi lần chạy lại sẽ tạo ra duplicates hoặc corrupt data.

---

### Phần 4: The scoring engine — tại sao data enrichment quyết định chất lượng recommendation

**Ý chính:** Scoring engine (Hard Filter → Scorer → Weather Adjuster → Ranker) không dùng AI — nhưng nó phụ thuộc 100% vào data enrichment chất lượng.

- **Hard Filter** loại sản phẩm không an toàn (pregnancy, allergens, budget) → nếu `safe_for_pregnancy` sai vì enrichment lỗi → nguy hiểm.
- **Scorer** dựa trên `key_actives`, `suited_for`, `weather_tags` → nếu enrichment bỏ sót actives → recommendation lệch.
- **Similarity engine** dựa trên IDF weights + position weights → nếu IDF sai vì ingredient aliasing chưa resolve → dupes bị bỏ lỡ.

**Trade-off rõ ràng:** Enrichment = business logic tay (rules-based, testable, deterministic). Chậm. Tốn công. Nhưng output đáng tin cậy. Nếu dùng AI để enrichment → nhanh hơn, nhưng mỗi lần chạy cho kết quả khác nhau → không test được → không triển khai production được.

---

### Phần 5: Cost at scale — pipeline vs AI-for-everything

**Ý chính:** Nhắc lại bảng cost từ bài trước, nhưng focus vào pipeline cost:

| Scale | Pipeline cost | AI cost (embedding only) | Total |
|-------|--------------|--------------------------|-------|
| Dev (0 users) | $0 (local scripts) | ~$0 | ~$0 |
| 1K users | $0 (pre-computed) | ~$1 (embedding updates) | ~$1 |
| 10K users | $0 | ~$5 | ~$5 |
| 100K users | $0 (GitHub Actions free tier) | ~$15 | ~$15 |

So sánh: nếu enrichment bằng AI thay vì rules → mỗi lần re-enrich 58K products tốn $50–$200 (tùy model). Và phải re-enrich mỗi khi logic thay đổi.

---

### Kết bài: "The boring stuff" là competitive advantage

- Mọi người muốn nói về models, về prompts, về AGI. Ít ai muốn nói về data cleaning, normalization, IDF weights.
- Nhưng khi 2 sản phẩm AI dùng cùng model, cùng framework — sản phẩm nào có data pipeline tốt hơn sẽ thắng. Không exceptions.
- Bài học: trước khi hỏi "nên dùng model nào?", hãy hỏi "dữ liệu của mình đã sạch chưa?"

---

## Quan hệ với bài trước

- Bài "Why you should not put everything into an LLM" → focus **kiến trúc**: tách AI ra khỏi decision logic.
- Bài này → focus **dữ liệu**: biến raw data thành foundation mà kiến trúc đó dựa vào.
- Có thể đặt subtitle: *"Part 2 of the Skincare AI Series"*
- Cross-link lẫn nhau ở cuối mỗi bài.

---

## Ước lượng

- **Độ dài:** 2,500 – 3,500 từ (EN), tương đương VN.
- **Đọc trong:** 5 – 7 phút.
- **Đối tượng:** CTO, Dev Lead, AI Engineers đang build production AI systems.
- **Tone:** Thợ lành nghề chia sẻ kinh nghiệm thực chiến. Xưng "mình". Câu ngắn. Show code snippets + numbers.
