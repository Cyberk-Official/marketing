# Vibe Coding Có Phải Là Nguyên Nhân Của Mọi Vấn Đề?

![Cover](./thumbnail.svg)

Chúng ta đang ở trong một giai đoạn mà tốc độ tạo ra phần mềm chưa bao giờ nhanh đến thế. Với những công cụ như Cursor hay Lovable, một ý tưởng có thể biến thành ứng dụng chạy mượt mà ngay trên máy tính của bạn chỉ sau vài giờ. Founder hài lòng, sản phẩm thành hình, tiến độ vượt kỳ vọng.

Nhưng có một câu hỏi mà chúng tôi luôn đặt ra cho các dự án phát triển quá nhanh: Ba tháng sau, khi bạn cần thay đổi một luồng logic cốt lõi, ai trong team thực sự hiểu hệ thống này đang vận hành như thế nào?

Vấn đề không nằm ở chất lượng code do AI sinh ra. AI viết code nhanh, tối ưu và hầu hết đều chạy đúng yêu cầu ở thời điểm đó. Vấn đề nằm ở chỗ: Chính tốc độ này lại là nguyên nhân khiến một dự án dần mất đi quyền kiểm soát source code.

Cùng đào sâu vào các giới hạn của AI:

Các model cần nạp context trước khi bắt đầu suy luận, vấn đề ở chỗ là context length là có giới hạn khoảng 100k cho các model nhỏ và 1 triệu -2 triệu cho các model lớn như Opus. Nhưng chúng vẫn không đủ để nạp cho nó toàn bộ source code, ví dụ như requirements, hình ảnh, unit test... Vì thế các công cụ hiện nay thường sử dụng các session để chia nhỏ context length. Giúp cho AI chỉ cần suy luận trong đúng vùng mà nó cần.

Vì vậy đương nhiên, mỗi khi AI làm việc nó không thể đảm bảo mọi dòng code nó sinh ra là chính xác về mặt tổng thể (bao gồm các yếu tố như code consistency, security, scalability hay architecture...). Vì vậy lập trình viên ở đây đóng vai trò là người điều phối. (hãy đọc thêm về AI-driven development)

Khi thêm 1 tính năng ta cũng thường kiểm tra thay đổi mang tính hệ thống kéo theo. Cần phân tích -> đọc lại source code, thay đổi kiến trúc hoặc sửa lại để đúng abstract, hoặc đảm bảo design pattern. Vibe coder có xu hướng hoàn thành task càng nhanh càng tốt, càng sớm ship càng tốt. Dẫn tới các công việc này thường bị bỏ qua.

## Quá trình mất kiểm soát

Với phương pháp làm việc truyền thống, để tránh bias, chúng ta luôn có một bước gọi là code review. Bước này nhằm đảm bảo code mới được tạo ra đạt tiêu chuẩn, có thể trải qua một hoặc nhiều vòng kiểm tra về bảo mật, kiến trúc, code consistency... trước khi được merge vào main branch.

Vì tốc độ sinh code quá nhanh của AI, các lập trình viên có xu hướng commit/push những feature lớn và phức tạp trực tiếp lên repo. Tuy nhiên, vấn đề phát sinh ở đây là lượng code sản sinh quá nhanh dẫn tới code reviewer gần như rơi vào trạng thái quá tải. Nếu một Pull Request (PR) chỉ có 10 dòng, reviewer hoàn toàn có thể đọc kỹ, review và dễ dàng tìm ra bug. Nhưng nếu con số đó là 500 dòng, họ sẽ có xu hướng bỏ qua các tiểu tiết hoặc nhắm mắt approve cho xong. Đọc và review code tường tận có thể tiêu tốn cả một ngày dài, trong khi việc nhấn nút approve lại quá hấp dẫn để nhanh chóng đóng lại một task công việc.

Qua thời gian, các technical debt này ngày một phình to. Các lập trình viên dần đánh mất quyền kiểm soát source code; họ không còn thực sự hiểu rõ hệ thống đang vận hành ra sao. Khi những dòng code sinh ra từ AI không được kiểm soát chặt chẽ, các lỗi nhỏ sẽ rầm rập tích tụ ở bên dưới bề nổi.

Mất quyền kiểm soát, con người lại càng ỷ lại vào AI để giải quyết vấn đề. Gặp bug, họ lập tức ném cho AI phân tích, nhờ nó tự sửa lỗi, tự lên kế hoạch vá víu. Nhưng chính vì không còn nắm vững luồng logic lõi, họ hoàn toàn mù tịt về các hệ lụy phụ (side-effects) đang ăn mảnh vào dự án. Cứ thế, vòng lặp này lặp đi lặp lại: vùng code vô chủ ngày một nhiều, technical debt ngày một dày, cho tới khi không một cá nhân nào có thể kiểm soát hệ thống được nữa.

## Kết luận

Tôi muốn nhấn mạnh một điều: nguyên nhân gốc rễ của những hệ lụy khi sử dụng AI để code, "vibe coding", hay các trào lưu hiện nay không hoàn toàn  nằm ở bản thân công cụ AI.

Vấn đề nằm ở chính những người sử dụng AI — chúng ta đã tự tay buông bỏ quyền kiểm soát source code.Ở bài viết tiếp theo, chúng ta sẽ cùng đào sâu để tìm ra cách giải quyết triệt để vấn đề này, và tôi sẽ đề xuất một chiến lược thực chiến: đó là dùng chức năng của AI để tự động review lại code do chính AI sinh ra.
