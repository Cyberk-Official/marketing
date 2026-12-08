# Tôi Phát Triển 20 Tính Năng 1 Lúc

![Cover](./assets/thumbnail.svg)

Ở bài viết trước, chúng ta đã áp dụng phương pháp Context Engineering để minh bạch hoá toàn bộ quá trình xác định việc cần làm. Bằng cách thiết lập chốt chặn an toàn (Human Gate), luồng xử lý thực thi được ngăn ngừa triệt để các hạn chế rủi ro hệ thống trước khi đụng vào code gốc của khối dự án.

Từ nền tảng đó, chúng ta có thể hướng tới một cấp độ làm việc ở biên độ rộng hơn: Khả năng triển khai codebase song song.

Khi các vấn đề tương lai của hệ thống đã được khoanh vùng minh bạch, lập trình viên không còn phải xử lý từng logic tính năng một cách tuần tự hay mù quáng. Việc implement có thể giải phóng hiệu suất cho toàn dự án cùng một lúc. Hãy coi việc phát triển là sở hữu nhiều bản vẽ kế hoạch chốt sẵn hướng đi, chia từng luồng nhỏ và hoạch định hoàn toàn độc lập với nhau.

Cơ sở lõi của tư duy này tập trung vào sự tiêu chuẩn hoá các luồng công việc thay đổi — thuật ngữ kỹ thuật gọi là các Specs. Nguyên tắc bắt buộc: Mỗi một Spec phải được đẽo gọt đủ nhỏ gọn để gói gọn trong một phiên (session) duy nhất của AI. Việc này đảm bảo máy móc luôn làm chủ dữ liệu mà không sợ nạp quá dung lượng suy luận (overview/context-length) trong một phiên phân tích giới hạn.

## Cụ Thể Hoá Bài Toán Thiết Kế Hệ Thống

Hệ thống quản lý bằng Spec không phải là bảng ghi chép ngẫu hứng. Để cỗ máy tự động nhận diện thiết kế, mọi luồng Specs mới sinh ra lập tức buộc phải đi qua Trạm phân định mức độ hệ thống (Complexity Triage), quyết định phân mức độ các label từ Trivial , Small  cho tới Standard.

Nhiều thay đổi ở mức Trivial sẽ được quy trình tự động cắt bỏ giai đoạn lập Design để tối ưu nguồn lực. Tuy nhiên ở phương diện khắt khe, nếu hệ thống cờ cảnh báo (Escalation Flags) bắt trúng các hành động như thêm mới thư viện cài đặt (`new-dependency`), cấu trúc di chuyển sơ đồ dữ liệu (`data-migration`) hay can thiệp giao tiếp hệ thống xuyên tầng (`cross-boundary`) — việc khởi phát và vẽ kiến trúc bắt buộc thực thi thành một tệp `design.md`.

Các hồ sơ Design này được cấu trúc lại như sau:

- **Gap Analysis**: Việc thay đổi sinh ra giúp hệ thống lấp ráp khoảng hụt nào.
- **Architecture Decisions**: Phương án kiến trúc chốt hạ cuối là gì và lý do loại trừ các biến thể khác.
- **Risk Map**: Chiến lược phòng vệ side-effects.

Riêng đối phó với luồng thay đổi mang chỉ số rủi ro tính từ Medium trở lên, không cho phép viết cấu trúc chay. Lập trình viên ép AI biên dịch toàn bộ logic xử lý qua hệ sơ đồ luồng dữ liệu (Mermaid Diagram). Hệ thống ràng buộc các sự chằng chịt trong kiến trúc bộc lộ hoàn toàn chờ lập trình viên vào review.

## Băm Nhỏ Tasks – Trọng Tâm Của Quá Trình Thực Thi

Phía sau các mảng cấu trúc Architecture Decisions, hệ thống sinh hàng loạt nhóm các mảnh Tasks nhỏ liên kết chặt chẽ với quy tắc (Execution-ordered checklist). Danh sách công việc bị khóa vào cấu trật tự ưu tiên: Task dưới móc cứng chờ Task trên chạy hoàn thiện mới được quyền khởi động. Giai đoạn gen-code của `cf-build` (Agent đóng vai trò lập trình) đọc thuần túy theo tuần tự này để trơn tru mọi liên kết rãnh logic.

Khung phân giải độ lớn của Task bị ép cứng: Việc vận dụng code bắt buộc xong toàn vẹn từ từ 50-200 lines của một phiên (session) AI. Các nhóm Tasks động đến từ 5 file hệ thống di sản trở lên bắt buộc bị báo động đỏ và băm nhỏ thành các phase liên tiếp để AI triệt tiêu "Epic Task".

Quản trị cấu trúc của từng Task bám chặt vào 4 hạng mục:

- **Dependencies (Deps)**: Nhóm báo trước điểm kích hoạt luồng.
- **Approach (Phương án thực thi)**: Agent phân tích cấu trúc sẽ chuyển hóa cấu trúc thành path tĩnh. (Mẫu: "Tái sử dụng mô hình tại `auth/handler.ts:45`"). Bước Bridging context này khiến AI gen-code có ngay điểm đối chiếu mà không cần lật ngược dữ liệu code để tìm manh mối.
- **Tests**: Update logic xử lý buộc phải đi đôi Unit Test. Trùng tu luồng thao tác UI buộc chắp lại qua E2E Cấu trúc n/a (No tests) bị khoá giới hạn rất chặt (cho riêng sửa văn bản/dịch thuật).
- **Done Criteria**: Chỉ tiêu chốt kết cấu lập trình phải đo đếm cụ thể.

## Validation — Oracle Phản Biện Bản Kế Hoạch

Bộ máy review tự động gọi là `cf-oracle`— một Agent độc lập và cô lập tuyệt đối khỏi các quá trình tư duy phía trên. Chức năng thiết kế của Agent này chỉ chăm chăm tìm lỗ hổng logic:

- Dependency của hệ thống tính toán Task có dính các vòng lặp chết (cycle dependencies) nào không?
- Mô hình Specs đã phủ đủ hệ test scenario (kịch bản thử nghiệm góc hệ thống)?
- Cấu trúc Design lộ diện nhược điểm nào tại các khu vực module mà lúc đầu AI Discovery quét trượt dữ liệu?

Nhiệm vụ cho Agent Oracle đóng gói đầu ra qua nhóm kết quả: hệ **must-fix** (bắt buộc tinh chỉnh ngay) và hệ **nice-to-fix** (khuyến khích update).

Lúc này, chốt chặn con người phát huy trọng tâm kỹ thuật: Lập trình viên chính giữ vị trí cuối cùng trong khâu phân loại lỗi (Triage). Kỹ sư quyết nhận bản sửa đổi (Accept) cấu hình lỗi hay từ chối thẳng thừng (Reject) thông qua log reason đính kèm, hoàn toàn gạt bỏ nút Auto-Accept.

## Minh Bạch Hóa Quá Trình Thay Đổi

Một chuỗi thực hiện Specs không còn giới hạn ở các ticket quản lý, mà nâng lên cấp "Văn bản hóa toàn bộ ý định phát triển quy trình".

Sự đồng ý về một ý tưởng thiết kế kiên quyết đòi hỏi hàng loạt nhượng bộ, đánh giá phản đối, lý luận chuyên sâu giữa con người và Oracle, mọi thay đổi đều ghi nhận lưu timeline phát triển codebase vững chãi. Quy trình xây thành một Knowledge Graph (Bản đồ tài sản chất xám) rõ ràng mọi ngóc ngách của quá trình xây dựng lịch sử thiết kế. Từ mốc này, nhiều năm sau nhân sự đổi mới có đọc code vẫn nhanh chóng nắm bắt nguyên lý: Tại sao file code đó lại tốn tài nguyên chạy như vậy mà không triển khi quy trình logic rút gọn hơn?

Một khi đường băng đắp lên bằng dữ liệu Specs -> Design -> Tasks nối chặt, việc đẩy cho các trạm build code (`cf-build`) chạy tự động là chắc chắn. Cỗ máy gõ lệnh sẽ đi trên ray hoàn hảo không phỏng đoán hay bẻ ngang vi phạm cấu trúc hệ thống.

## Kết Luận: Mở Ra Các Khả Năng Mới

Quản lý một lộ trình thay đổi (Planning) đi sâu về phương pháp không hình thành phụ phí dư thừa (overhead). Các file văn bản kế hoạch gắt gao chính là chẩn mực cơ bản đóng gói an toàn và điều hướng cực lỳ hiệu quả các Agents AI.

Với một quy trình trơn tru ghi lại triệt để dạng Artifacts như một quyển nhật ký phát triển, dự án tự bung rào giới hạn lập trình: Các kĩ sư phần mềm không cần lúi húi chỉnh thủ công sửa lỗi 1 module, mà thả tay tung cùng lúc hàng ngàn tập session chạy song song, đảm nhận triển khai ngay hàng chục hay hàng trăm luồng tính năng cùng một lúc.

Đổi lại, vài ba nhóm phần mềm gồm vài chục khối chức năng mới có khả năng ship ra hệ thống chạy mượt trong vòng một đêm. Tất cả được bao bọc nhờ cơ chế đánh giá qua quy trình nghiêm túc. Tại điểm cuối của chuỗi quản lý, việc AI gõ code thần tốc và số lượng tính năng cực đại đã không còn là vấn đề quan ngại bởi con người đã nắm trọn khả năng kiểm soát source code trong tay.
