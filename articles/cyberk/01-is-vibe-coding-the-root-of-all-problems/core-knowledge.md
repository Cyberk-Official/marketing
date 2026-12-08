# Core Knowledge: Trượt Dốc Kiến Trúc (The Silent Architecture Death by AI)

## Bối cảnh & Điểm đau
- Sự bùng nổ của Vibe Coding và các AI tools (Cursor, Lovable) giúp sinh ra phần mềm, ứng dụng chạy mượt mà ngay trên máy tính chi trong vài giờ.
- Các Founders rất hài lòng vì tốc độ phát triển.
- Nhưng hệ quả đằng sau là: **Sau 3 tháng, khi thay đổi luồng logic, không có ai trong team thực sự hiểu hệ thống vận hành thế nào.**
- Tốc độ sinh code chính là nguyên nhân khiến dự án đi đến mất quyền kiểm soát mã nguồn.

## Triết lý/Bài học Rút ra (Cyberk Way)
- Chất lượng code do AI sinh ra không phải là vấn đề gốc rễ, nó vẫn tối ưu.
- Vấn đề cốt lõi: **AI cần kỷ luật, và mã nguồn cần bản thiết kế (blueprint).**

## Chuỗi dây chuyền sụp đổ kiến trúc (The Silent Architecture Degradation)
1. **Ảo giác Review Code (The Code Review Illusion)**
   - Giới hạn con người thường focus tốt khi đọc 200–400 dòng mã.
   - AI kéo xuống những PR 500–1000 dòng có đủ FE, BE, DB. 
   - Reviewer không thể theo dõi trace flow nên thoả hiệp duyệt (Approve) khi thấy UI chạy ổn. Sự dễ dãi thành văn hoá.

2. **Sự tích tụ liên tục các hộp đen (The Accumulation of "Black Boxes")**
   - Sự vắng mặt của việc trực tiếp viết logic từ con người.
   - Khi hỏi vì sao rẽ nhánh logic này, lý do trả lời là "AI mớm thế". Không ai hiểu tảng băng chìm.

3. **Lệch pha với môi trường thực tế (The Fracture in the Real-World Environment)**
   - Sandbox vs Production hoàn toàn khác nhau (độ trễ, ngân hàng, user traffic). 
   - AI tối ưu ở lúc học, do không bị đóng khung quy tắc kiểm thử cặn kẽ ban đầu nên khi Go-live thường rễ vỡ nát hệ thống.

4. **Khoảng trống tính làm chủ (Ownership Vacuum)**
   - Từ các bug siêu nhỏ, lập trình viên thói quen nhét thẳng log vào AI để "chữa cháy".
   - Vòng lặp vá lỗi diễn ra liên tục. AI thì lại vô tình trát thêm những đoạn logic gượng ép (patch) phá hỏng thiết kế cũ.
   - Vòng xoáy tận cùng bắt đầu, bugs liên đới nổ diện rộng, dự án biến thành spaghetti khó cứu vãn.
   - Quyết định cuối: **Đập đi viết lại (Rebuild from scratch)**. Mức thuế đắt nhất cho lập trình phần mềm.
