# Metadata

- **Tags**: AI Agents, Architecture, Tech Debt
- **Headline**: Vibe Coding
- **Title**: Is Vibe Coding the Root of All Problems?
- **Cover Image**: ./cover.png

---

# Dàn Ý — Vibe Coding Có Phải Là Nguyên Nhân Của Mọi Vấn Đề?

## 1. Mở bài: Sự đánh đổi của tốc độ

- Mở đầu với viễn cảnh phát triển phần mềm siêu nhanh nhờ AI (Cursor, Lovable).
- Câu hỏi cốt lõi: "3 tháng sau, ai thực sự hiểu hệ thống vận hành thế nào?"
- Nhấn mạnh: Mất kiểm soát mã nguồn mới là nguồn gốc của mọi rắc rối.

Cùng đào sâu vào các giới hạn của AI:

1. Context length: về cơ bản các model cần nạp context vào để bắt đầu suy luận, vấn đề ở chỗ là context length là có giới hạn. Ta không thể nạp cho nó toàn bộ source code, requirements, hình ảnh, unit test...

Vì thế các công cụ hiện nay sử dụng các session để chia nhỏ context length. Giúp cho AI chỉ cần suy luận trong đúng vùng mà nó cần.

Vì vậy đương nhiên, mỗi khi AI làm việc nó không thể đảm bảo mọi dòng code nó sinh ra là chính xác về mặt tổng thể. Vì vậy lập trình viên ở đây đóng vai trò là người điều phối. (hãy đọc thêm về AI-driven development)

Dẫn tới có rất nhiều hạn chế. Cùng một lần code AI không thể cân nhắc về bảo mật, khả năng mở rộng, mức độ modular, code consistency...etc tất cả điều đó có thể là quá sức cho AI hoặc trong 1 prompt.

2. Side-effect: 
Khi thêm 1 tính năng thường cần đi kèm theo các thay đổi mang tính hệ thống kéo theo. Cần phân tích -> đọc lại source code, thay đổi kiến trúc hoặc sửa lại để đúng abstract, hoặc đảm bảo design pattern. 

Nhưng vibe coder có xu hướng hoàn thành task càng nhanh càng tốt, càng sớm ship càng tốt. Dẫn tới các công việc này thường bị bỏ qua.

## 2. Quá trình trượt dốc

- Vì tốc độ sinh code quá nhanh của AI, Các lập trình viên có xu hướng commit/pushs một feature lớn, phức tạp lên repo. Với phương pháp làm việc truyền thống, để tránh Bias chúng ta có một bước là code review, nhằm đảm bảo code mới được tạo ra đạt tiêu chuẩn, Bước này có thể qua 1 hoặc nhiều vòng review, review về bảo mật, kiến trúc, mức độ consystency... trước khi được merge vào nhánh chính
- Vấn đề phát sinh ở đây là Lượng code sản sinh quá nhanh, dẫn tới người review gần như quá tải trong việc kiểm soát chất lượng code cần phải review. Nếu một pull-request có 10 dòng code, code reviewer có thể đọc kỹ, phản biện và tìm ra lỗ hổng, nhưng nếu chúng là 500 dòng, Code reviewer sẽ có xu hướng bỏ qua các tiểu tiết, hoặc Approve cho xong. Nếu đọc code, phản biện có thể mất cả ngày, trong khi approve thì quá hấp dẫn để task review của anh ấy được hoàn thành.

- Qua thời gian các technical dept này được tích tụ. Các develper dần mất quyền kiểm soát source code, họ không còn hiểu rõ hệ thống đang vận hành như thế nào, các dòng code được sinh ra từ AI không còn được kiểm soát chặt chẽ, dẫn tới các lỗi nhỏ dần được tích tụ.

- Vì vậy họ dần ỷ lại vào AI để giải quyết vấn đề, tìm ra bugs họ chủ động nhờ AI phân tích, sửa lỗi, lên kế hoạch ....vvv. nhưng họ lại khôgn hiểu được các side-effect ảnh hưởng lên dự án, càng như vậy vòng lặp của việc tích tự các vùng code không hiểu rõ, và technical dept càng nhiều. cho tới khi họ hoàn toàn không thể kiểm soát chúng được nữa.

## Kết luận

- Ở đây tôi muốn nhấn mạnh rằng, nguyên nhân gốc rễ của vấn đề sử dụng AI để code, vibe coding, hay các phương pháp hiện này không phải do AI
- Tôi cho rằng vấn đề nằm ở người sử dụng AI, chúng ta mất kiểm soát source code.

bài tiếp theo chúng ta cùng phân tích cách chúng ta giải quyết vấn đề này, và tôi sẽ đề xuất một chiến lược sử dụng AI để review code của AI.
