# Outline: Tại sao không nên bỏ hết vào LLM

> **Thể loại:** Blog triết lý kỹ thuật — giọng "mình", minimalist, không chỉ mục
> **Case study:** Dự án Skincare Agent (dự án thật, tham chiếu DESIGN.md)
> **Đối tượng:** CTO, Dev, Founders đang build sản phẩm AI-powered
> **Tone:** Giọng triết lý / blog cá nhân theo author_profile.md

---

## Dòng chảy bài viết

### Mở — Cái bẫy "bỏ hết vào LLM"

- LLM có một sức hấp dẫn rất nguy hiểm: nó làm demo quá đẹp. Bạn gửi một câu hỏi, nó trả lời đúng, tự nhiên, đầy đủ. Mười phút là có prototype. Ai cũng nghĩ: "vậy thì cứ bỏ hết vào đây."
- Mình cũng từng nghĩ vậy. Rồi mình đi build thật.
- Khoảng cách giữa demo và production là nơi mà hầu hết sản phẩm AI chết. Demo không có 100K user gọi cùng lúc. Demo không cần trả tiền cho mỗi API call. Demo không cần giải thích tại sao nó recommend sản phẩm khác nhau mỗi lần refresh. Demo không bị kiện khi nó hallucinate sai thành phần mỹ phẩm.
- Vấn đề không phải AI không tốt. Vấn đề là khi bạn biến AI thành kiến trúc thay vì công cụ, bạn mất kiểm soát — về cost, về chất lượng, về khả năng debug. Và bạn chỉ nhận ra điều đó khi đã quá muộn để thay đổi.

### Vấn đề thực tế khi bỏ hết vào LLM

- Context: mình build Skincare Agent — hệ thống recommend mỹ phẩm với 58K sản phẩm. Bốn vấn đề mình gặp, mỗi cái đều có hệ quả sâu hơn cái nhìn đầu tiên:

- **Cost không scale tuyến tính — nó scale theo mỗi hành động của user.**
  - Mỗi recommendation call tốn ~$0.01-0.05. Nghe thì rẻ.
  - Nhưng hành vi user không phải 1 call/ngày. Họ thử lại, đổi filter, so sánh — trung bình 5+ call/session.
  - 100K user × 5 calls/ngày = $5K-25K/tháng chỉ riêng AI. Con số đó lớn hơn cả revenue của phần lớn startup ở giai đoạn này.
  - Hệ quả: startup có lãi trên giấy nhưng âm vì infra. Chết không phải vì không có user — chết vì có quá nhiều user.

- **Hallucination không phải bug — nó là đặc tính.**
  - Trong chatbot thông thường, hallucination là khó chịu. Trong skincare, nó nguy hiểm.
  - LLM recommend sản phẩm không tồn tại trong database. Hoặc tệ hơn: recommend đúng sản phẩm nhưng sai thành phần — nói "không chứa retinol" cho sản phẩm có retinol, cho phụ nữ mang thai.
  - Trust mất một lần là không recover được. User không cho bạn cơ hội thứ hai khi liên quan đến sức khoẻ.
  - Hệ quả: bạn cần một lớp verification bên ngoài LLM dù sao đi nữa. Vậy tại sao không để lớp đó làm luôn phần core?

- **Non-deterministic = không thể test = không dám ship.**
  - Cùng input, LLM trả kết quả khác nhau mỗi lần. Temperature 0 cũng không đảm bảo hoàn toàn.
  - Viết unit test cho cái gì khi output thay đổi? QA engineer verify bằng cách nào?
  - Hệ quả: team mất tự tin khi deploy. Mỗi lần ship là một canh bạc. Velocity chậm dần vì không ai dám merge mà không kiểm tra thủ công.

- **Latency phá huỷ UX mà không ai để ý.**
  - LLM call trung bình 1-3 giây. Với recommendation — thứ user kỳ vọng xảy ra instantly — 3 giây là vĩnh cửu.
  - User không biết (và không quan tâm) bạn đang gọi AI phía sau. Họ chỉ thấy: chậm.
  - Hệ quả: bounce rate tăng, engagement giảm, rồi bạn tốn thêm tiền marketing để kéo user quay lại — vòng xoáy đi xuống.

### Lật lại bài toán: AI ở đâu, code ở đâu?

- Sau khi đập bốn bức tường đó, mình rút ra một nguyên tắc: **tách phần "hiểu" ra khỏi phần "quyết định".**
  - AI giỏi **hiểu** — đọc ngôn ngữ tự nhiên, nhận diện hình ảnh, parse intent từ câu hỏi mơ hồ. Đó là thế mạnh không thể thay thế.
  - Nhưng AI tệ ở **quyết định** — chọn sản phẩm nào, xếp hạng ra sao, lọc theo tiêu chí gì. Những thứ này cần deterministic: cùng input phải ra cùng output, nhanh, test được, debug được.
  - Khi bạn ném cả hai vào LLM, bạn ép AI làm cái nó không giỏi. Khi bạn tách ra, mỗi phần được giải quyết bằng công cụ đúng.

- **Pattern 1: Multi-stage deterministic pipeline.**
  - Thay vì một LLM call trả kết quả cuối cùng, bạn xây pipeline nhiều bước: filter → score → adjust → rank. Mỗi bước có input/output rõ ràng, test độc lập được, thay thế được.
  - Ví dụ trong Skincare Agent: Hard Filter loại sản phẩm không an toàn (thai kỳ, dị ứng) → Scorer tính điểm dựa trên profile → Weather Adjuster điều chỉnh theo thời tiết realtime → Ranker chọn top-K. Toàn bộ <100ms, $0, deterministic.
  - Tại sao tốt hơn LLM: mỗi stage có thể debug riêng. Khi kết quả sai, bạn biết chính xác sai ở bước nào. Với LLM, bạn chỉ có "prompt engineering" và cầu nguyện.

- **Pattern 2: AI chỉ ở boundary — structured output làm contract.**
  - AI không chạm vào logic quyết định. AI chỉ xuất hiện ở biên — nơi input của user là mơ hồ (ngôn ngữ tự nhiên, hình ảnh) và cần chuyển thành structured data.
  - Điểm mấu chốt: buộc AI trả về JSON có schema cố định. Đây là contract giữa phần fuzzy (AI) và phần deterministic (code). AI parse "kem chống nắng nhẹ cho da dầu mùa hè" thành `{ skinType: "oily", category: "sunscreen", season: "summer" }` — từ đó pipeline xử lý hoàn toàn bằng code.
  - Khi AI sai ở boundary, bạn validate được ngay (schema mismatch, giá trị không hợp lệ). Khi AI sai ở core, bạn chỉ phát hiện khi user phàn nàn.

- **Pattern 3: Pre-computation thay vì real-time AI.**
  - Câu hỏi: output này thay đổi theo thời gian real-time, hay có thể tính trước?
  - Nhiều thứ tưởng cần AI real-time thực ra tính sẵn được. Ví dụ: dupe finding (sản phẩm thay thế) — tính similarity giữa 58K sản phẩm mỗi đêm bằng batch job (TF-IDF, cosine similarity), lưu top-50 per product. Kết quả: <5ms per query, $0, và không phụ thuộc bất kỳ AI model nào.
  - Embedding cũng vậy — compute một lần khi sản phẩm mới vào DB, lưu vector, dùng pgvector cho similarity search. Không cần gọi AI mỗi request.
  - Pattern này áp dụng rộng: recommendation score, content classification, fraud signals — bất cứ gì có thể batch được thì nên batch.

- **Pattern 4: Model tiering — rẻ nhất mà đủ tốt.**
  - Không phải mọi AI call đều cần model mạnh nhất. Parse intent từ search query? Flash-Lite ($0.10/1M tokens) đủ rồi — nó chỉ cần trả JSON có cấu trúc. OCR ảnh sản phẩm? Flash ($0.50/1M tokens) — cần vision, accuracy cao hơn. Không bao giờ dùng Pro cho task mà Lite làm được.
  - Tổng quát: map mỗi AI task vào model rẻ nhất đáp ứng yêu cầu. Đo accuracy ở mỗi tier, chỉ upgrade khi accuracy không đạt threshold.

- **Nhìn lại bốn vấn đề — giờ đã giải quyết bằng engineering, không phải bằng hy vọng:**
  - Cost: phần lớn traffic vào pipeline deterministic ($0). AI chỉ ở boundary + model tiering + pre-computation → chi phí AI giảm >90%.
  - Hallucination: AI không có quyền "nghĩ ra" kết quả. Nó chỉ parse input, pipeline quyết định output từ dữ liệu đã verify trong database.
  - Non-deterministic: pipeline hoàn toàn deterministic. Cùng input, cùng output. Unit test chạy, CI xanh, ship tự tin.
  - Latency: <100ms cho recommendation, <5ms cho dupe finding. AI call chỉ xảy ra ở OCR và semantic search — nơi user kỳ vọng chờ.

- **20% AI, 80% giá trị cảm nhận.** User thấy hệ thống "thông minh" — nhưng sự thông minh đến từ engineering, không phải từ việc dùng AI nhiều. Skincare Agent chỉ là một ví dụ; pattern này áp dụng cho bất kỳ AI product nào.

### Chọn đúng model cho đúng bài toán

- Không phải model đắt nhất là tốt nhất. Nguyên tắc: model rẻ nhất mà đủ tốt.
- Ví dụ thật từ Skincare Agent:
  - Parse intent từ search query? Flash-Lite đủ rồi — $0.10/1M tokens
  - OCR ảnh sản phẩm? Flash — cần vision, accuracy cao hơn
  - Embedding? Compute 1 lần rồi cache
- "Mình không bao giờ dùng Pro/Premium cho task mà Lite làm được."

### Kết quả: <$5/tháng cho hệ thống sẵn sàng 100K user

- Không phải magic. Là kết quả của việc đặt AI đúng chỗ + chọn stack pay-as-you-go.
- Bảng cost projection nhỏ gọn từ 0 → 100K user (giữ nguyên số từ DESIGN.md)
- Kiến trúc cho 10 user cũng là kiến trúc cho 100K user. Không cần re-architect.

### Kết — Framework quyết định

- Mỗi khi cân nhắc dùng AI cho một feature, mình tự hỏi:
  - Bài toán này giải bằng rule-based được không?
  - AI giải phần nào trong pipeline? Chỉ dùng cho phần đó.
  - Model nào rẻ nhất mà đủ tốt?
  - Cache được output AI không?
  - Nếu AI sai, có fallback không?
- Kết bài ngắn: hệ thống thông minh nhất là hệ thống biết khi nào không dùng AI.

---

## Ghi chú kỹ thuật

- Tham chiếu kiến trúc và con số từ DESIGN.md, nhưng không copy-paste bảng. Chỉ kể lại bằng giọng "mình".
- Giữ bảng cost projection vì nó có sức nặng bằng con số thật.
- Skincare Agent là case study minh hoạ, không phải trọng tâm. Trọng tâm là triết lý "AI đúng chỗ".
- Viết theo giọng blog cá nhân: ngôi "mình", không heading/chỉ mục trong bài viết cuối cùng, ngăn cách bằng `---`.
