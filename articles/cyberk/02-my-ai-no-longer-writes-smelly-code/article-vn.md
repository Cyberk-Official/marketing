# AI Của Tôi Không Còn Viết Code Rác Nữa!

![Cover](./thumbnail.svg)

Ở bài viết trước, chúng ta đã làm rõ nguyên nhân thực sự khiến các dự án mất quyền kiểm soát source code: Tốc độ sinh code quá nhanh của AI đã đẩy các code reviewer vào tình trạng quá tải và thói quen duyệt code thiếu chặt chẽ. Khi trạng thái này kết hợp với xu hướng "vibe coding" – phó mặc cho AI tự xử lý lỗi mà lờ đi những hạn chế của context-length và rủi ro từ side-effect – nền tảng kiến trúc sẽ liên tục tích tụ technical debt cho tới khi hoàn toàn đứt gãy.

Để giải quyết vấn đề này, phương pháp cản trở tốc độ của AI hoặc bắt con người phải đọc chậm lại là cách làm đi ngược lại thực tế. Việc giới hạn AI bằng khả năng của con người đồng nghĩa với việc chối bỏ năng lực thật sự của chúng.

Tại Cyberk, giải pháp để ngăn chặn rủi ro kiến trúc nằm ở triết lý minh bạch hoá toàn bộ quá trình làm việc của AI bằng cách phân tách làm hai bước:

- Lên kế hoạch cho các thay đổi.
- Phản biện và chỉnh sửa liên tục.

Chúng ta sử dụng AI kết hợp cùng con người để cùng nhau thiết lập và thống nhất một bối cảnh (context) chuẩn xác nhất. Sự dịch chuyển trọng tâm từ khâu Thực thi (Execution) sang tầng Hoạch định (Planning) này là chìa khóa để bảo đảm mỗi dòng code được AI viết ra sau đó đều đạt độ chính xác tuyệt đối.

## Giải Quyết Nghịch Lý Context-Length và Side-effect

Một trong những vấn đề rủi ro lớn nhất của AI là giới hạn về context-length và điểm mù về side-effect. Trong một hệ thống phức tạp, ta không thể nhồi nhét toàn bộ source code và requirement vào chung một prompt vì nó vượt quá khả năng xử lý thực tế của model.

Giải pháp cho nghịch lý này là Context Engineering. Thay vì buộc AI phải nạp lại code liên tục hay tự phỏng đoán thiết kế hệ thống, quy trình được bổ sung một giai đoạn rà soát riêng biệt. Ở giai đoạn này, AI đọc toàn bộ source code một lượt để phân tích và tổng hợp lại bối cảnh hệ thống vào một file text duy nhất gọi là "Context".

Khi bước vào khâu viết code chính thức, lập trình viên chỉ cần cung cấp file Context này cho AI. Phương pháp này mang lại hiệu quả cao vì hai lý do chính:

- Tối ưu hóa suy luận: Nó buộc AI trước khi xử lý logic phải cân nhắc kỹ các yếu tố cốt lõi như side-effect (tính năng mới làm ảnh hưởng tới những module nào), các yêu cầu về bảo mật, khả năng mở rộng và code consistency.
- Tối ưu hóa bộ nhớ: Dữ liệu đầu ra là định dạng text thuần túy. Đây là định dạng AI xử lý tốt nhất, giúp tối đa hóa khả năng tổng hợp mà không làm phình to dung lượng context-length.

## Quá Trình Minh Bạch Hóa Các Thay Đổi

Để triển khai Context Engineering vào thực tế, các quy trình rà soát được tự động hóa qua 3 trạm kiểm định trước khi hệ thống bắt đầu sinh code:

**Trạm 1: Phân loại rủi ro (Complexity Triage).** Các yêu cầu mới được hệ thống quét và chấm điểm rủi ro qua thuật toán. Việc này nhằm loại trừ đánh giá chủ quan của con người (chẳng hạn như suy nghĩ: "tính năng này chỉ cần 15 phút"). Nếu yêu cầu có đụng chạm đến tầng hạ tầng (infrastructure) hay cơ sở dữ liệu cốt lõi, các luồng bảo mật nghiêm ngặt nhất sẽ tự động được kích hoạt.

**Trạm 2: Định vị Codebase (Discovery).** AI tiến hành quét tự động để trích xuất cấu trúc hiện hành. Lập trình viên không cần mất thời gian phân tích lại các module legacy, đồng thời hệ thống được ngăn chặn việc tự ý viết thêm code khi chưa nắm bản đồ cấu trúc tế.

**Trạm 3: Đề xuất và Lập luận (Proposal).** Một mạng lưới các Agent tự động đối chiếu dữ liệu, kiểm tra các Design Patterns và phản biện chéo lẫn nhau. Kết quả là toàn ảnh hướng triển khai được xuất ra dưới dạng một bản Proposal hoàn chỉnh thay vì sinh code trực tiếp.

Quy trình này tạo ra khác biệt lớn nhờ vào chốt chặn an toàn (Human Gate). Lập trình viên được yêu cầu phải đánh giá định hướng và kế hoạch trước khi hệ thống can thiệp vào source code. Việc AI trực tiếp thay đổi tính năng khiến lập trình viên mất đi khả năng bao quát toàn cục. Ngược lại, bản Proposal vạch sẵn các lộ trình implement rõ ràng và minh bạch. Trong trường hợp định hướng ban đầu bị sai lệch, source code vẫn an toàn tuyệt đối. Công việc lúc này chỉ đơn giản là tinh chỉnh lại bản Context hoặc Proposal mà không gây ra bất kỳ side-effect lỗi nào lên dự án thực.

## Đi Xa Hơn Trong Quy Trình Review

Mặc dù AI có năng lực rà soát và đề xuất, nguyên tắc cốt lõi của mạch tư duy này là: quyền quyết định và chịu trách nhiệm vẫn phải hoàn toàn thuộc về con người (kỹ sư).

Người kỹ sư thực hiện nhiệm vụ bảo vệ phương án đã đệ trình trước một AI Oracle đóng vai trò phản biện. Mọi biên bản, lập luận trong quá trình này sẽ được ghi nhận lại dưới dạng nhật ký dự án.

Trước đây, luồng công việc thường bị giới hạn ở việc developer review code của developer. Giờ đây, hệ thống cho phép sử dụng AI để đánh giá lại kế hoạch của chính nó, để các mô hình tự phản biện qua lại. Hơn nữa, lập trình viên trực tiếp thảo luận và đóng góp vào quá trình lập kế hoạch này cho đến khi toàn team thống nhất. Lớp review tăng cường này đảm bảo tính minh bạch từ lúc lên kế hoạch cho đến khi hình thành source code. Bất cứ khi nào có lỗi phát sinh sau này, bản thân team phát triển có thể lật lại dữ liệu log của quá trình để tìm nguyên nhân và đưa ra phương án điểu chỉnh nhanh chóng.

## Kết Luận

Thiết kế kiến trúc và định chuẩn bằng AI (qua Context Engineering) trước khi tiến hành viết code không phải là phụ phí thời gian (overhead). Thực chất, nó đóng vai trò là một chốt kiểm soát rủi ro.

Tuy nhiên, bản Proposal trên mặt giấy mới chỉ là khâu chuẩn bị bối cảnh. Ở bài tiếp theo, chúng ta sẽ đào sâu vào phần lõi của thực thi: phương pháp "Spec-Driven - Kế hoạch hóa các thay đổi". Chúng ta sẽ khai thác tư duy TDD (Test-Driven Development) để thiết lập luồng tự động biên dịch bản Proposal này thẳng thành code triệt để mà không cần kỹ sư phải debug thủ công.
