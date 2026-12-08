# Outline: Khi Các Kịch Bản Test Phần Mềm Thông Thường "Bó Tay" Với AI Agent

## 1. Nêu bài toán thực tế (The Realistic Pain)

- **Bối cảnh truyền thống:** Test phần mềm truyền thống rất khỏe, logic là đường thẳng (1+1=2).
- **Bài toán Skin Agent:** Tưởng tượng tư duy bạn build một con "Skin Agent" tư vấn da liễu với kho 160.000 sản phẩm và hàng trăm loại thành phần hóa học khác nhau. Câu hỏi sinh tử: Làm thế nào để cam đoan 100% AI không vui tính gợi ý một loại kem có chứa thành phần chống chỉ định cho một bà bầu?
- **Sự sụp đổ của Test truyền thống:** Nếu áp dụng kiểm thử thông thường dựa trên Output của LLM, thì một cái đổi Model để tối ưu cost ngày mai, hay một câu chỉnh prompt lúc chót cũng đủ làm AI đổi tính và kê đơn sai bét.

## 2. Tại sao nó gãy? (The Bottlenecks)

- **Bản chất bất định:** LLM không phải máy tính logic. Cùng input, cùng ngữ cảnh nhưng output có thể khác nhau. Đặc trương này biến mọi test case tự động thành một canh bạc.
- **Hiệu ứng "Ảo giác" chết người:** AI tự tin chế ra các đường dẫn không có thật, đưa lời khuyên Marketing vi phạm quy tắc nền tảng. Nhắm mắt tin AI là account bay màu.
- **Multi-Agent "tẩu hoả nhập ma":** Trong hệ thống phức tạp, output Agent A là input Agent B. Chỉ cần A sai con chữ, kéo theo B lỗi logic (Domino effect). QA lúc này phải làm trọng tài phân xử tư duy chứ không phải dò bug code.
- **Nhẹ dạ cả tin trước User (Prompt Injection):** AI dễ bị lừa (Jailbreak), sẵn sàng tiết lộ System Prompt hoặc "lanh chanh" trả lời mấy thứ out-of-scope nhạy cảm.

## 3. Kiến trúc Giải Pháp: Tách Khỏi Đáy Hộp Đen (The Blueprint)

- **Xây dựng Hệ thống Metric (Metric System):** Để quản lý tính an toàn, kỹ sư kiến trúc không cho phép LLM tự suy luận vô tội vạ. Phải thiết kế một Metric System cốt lõi - nơi vận hành bằng Logic một cách tuyệt đối (Ví dụ: Thành phần X + Có thai = Phủ quyết). Agent chỉ được quyền làm lớp ngôn ngữ lấy câu trả lời cuối cùng từ metric này.
- **Dùng Automation Test cho Metric, thay vì kiểm thử Agent:** Bài toán đổi chiều. Việc của chúng ta là viết code Automation Test để gõ búa 100% độ chính xác của hệ thống Metric, thay vì vật lộn ép AI phải học thuộc bài.
- **Agent-in-the-loop (Langfuse):** Lớp phòng thủ ngoài cùng. Dùng một Evaluator Agent độc lập cắm trên Langfuse để làm trọng tài tự đánh giá chéo xem câu phát ngôn của Product Agent có rủi ro không.
- **Lớp vỏ UX (The UX Layer):** Test AI không chỉ test Output đúng/sai, mà còn test Trải Nghiệm. Agentic phải như lớp đệm tâm giao, thấu hiểu rủi ro và ngăn cản hành động tai hại thay vì vâng lời user một cách máy móc.

## 4. Kết bài & Rút kinh nghiệm (Takeaway)

- Build AI-first product không chỉ là lắp ráp API. Nó là sự tốn kém ngầm ở khâu thẩm định và mài giũa UX. Khách hàng/CTO cần nhìn thẳng vào sự thật này: Tối ưu chi phí Model luôn đi kèm với đánh đổi về độ ổn định nếu không có bộ giáp QA vững chắc.

---

### Metadata

1. **Tags:** `AI Agents, QA`
2. **Headline:** `The AI Testing Trap`
3. **Title:** `Why Traditional Tests Fail on AI Agents`
4. **Ảnh background:** `cover.png
`
