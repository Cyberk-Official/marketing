# Template: Project Story (Kể chuyện làm dự án)

**Người viết:** Anderson (founder perspective, không phải dev perspective).
**Đối tượng:** Founders, CTO đang build product — những người muốn nghe kinh nghiệm thật, không cần lý thuyết.
**Mục tiêu:** Chia sẻ bài học từ một dự án cụ thể. Ngầm thể hiện Cyberk đã trải qua, đã đau, đã rút ra được gì — mà không cần nói thẳng "chúng tôi giỏi".

**Nguyên tắc viết:**

- Kể như đang ngồi cafe nói chuyện với một founder khác. Không diễn, không lên gân.
- Nói cái mình biết. Không biết thì nói không biết.
- Tối giản. Một ý = một đoạn ngắn. Không cần mở bài hoành tráng hay kết bài tầm nhìn vĩ mô.
- Dùng "tôi" hoặc "chúng tôi" — viết ở ngôi thứ nhất.
- Được phép dùng thuật ngữ kỹ thuật nếu đối tượng hiểu. Không cần giải thích lại serverless là gì.

---

## Mở — Dự án này là gì, tại sao làm

*Instruction: 2-3 câu. Dự án gì, cho ai, bài toán cốt lõi là gì. Không cần background dài dòng.*

Ví dụ:
> Chúng tôi nhận build một hệ thống recommendation skincare cho một startup. Bài toán: recommend sản phẩm dựa trên da, thời tiết, ngân sách — cho lượng user có thể lên đến 100K, mà chi phí infra phải gần $0 khi chưa có ai dùng.

---

## Phần chính — Những thứ chúng tôi đã gặp và cách xử lý

*Instruction: Đây là phần chính. Kể 2-4 điểm đáng nhớ nhất trong dự án — những chỗ bị đau, phải suy nghĩ lại, hoặc quyết định khó. Mỗi điểm viết theo flow tự nhiên:*

**Flow cho mỗi điểm:**
1. **Gặp gì** — vấn đề hoặc quyết định phải đưa ra (1-2 câu)
2. **Nghĩ gì** — suy nghĩ lúc đó, có thể bao gồm cả sai lầm ban đầu (1-2 câu)
3. **Làm gì** — cách xử lý cuối cùng, đủ cụ thể để người đọc học được (vài câu, có thể kèm số liệu hoặc snippet ngắn nếu cần)

*Không cần heading cho mỗi điểm. Viết liền mạch, tách bằng paragraph break.*

Ví dụ:

> Ban đầu chúng tôi định ném hết vào LLM — user hỏi gì thì gửi qua Gemini, lấy kết quả về. Prototype chạy đẹp. Nhưng khi ngồi tính cost: 100K user × 5 queries/ngày × ~$0.01/call = $5K/tháng chỉ riêng AI. Startup chưa có revenue mà burn $5K/tháng cho infra thì chết trước khi kịp grow.
>
> Nên chúng tôi tách ra: AI chỉ làm 2 việc — đọc ảnh (OCR) và hiểu câu hỏi tự nhiên. Phần recommend, ranking, filter — dùng scoring engine viết tay, deterministic, <100ms, $0/call. Kết quả: 2/4 tính năng chính không cần AI, cost AI giảm >90%.

---

## Kết — Rút ra được gì

*Instruction: 2-4 bullet ngắn. Mỗi bullet là một bài học cụ thể, viết kiểu "lần sau tôi sẽ..." hoặc "nếu bạn đang build X thì...". Không triết lý, không motivational quote.*

Ví dụ:

> - AI rất giỏi hiểu ngôn ngữ và đọc ảnh, nhưng đắt và chậm cho việc scoring/ranking. Tách rõ AI làm gì, code làm gì.
> - Tính năng ra tiền sớm nhất (dupe finding) lại là tính năng rẻ nhất — hoàn toàn rule-based, $0/call.
> - Chọn stack pay-as-you-go từ đầu. Không ai muốn trả $500/tháng cho server khi chưa có user nào.
