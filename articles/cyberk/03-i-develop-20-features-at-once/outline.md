# Metadata

- **Tags**: AI Agents, Risk Assessment, Spec-Driven Dev
- **Headline**: From Specs to Ship — The Plan That Protects Your Codebase
- **Title**: Design, Tasks, and the Oracle: How We Validate a Plan Before Writing Code
- **Cover Image**: ./assets/thumbnail.svg

---

# Dàn Ý — Bài 3: Tôi Phát Triển Song Song 20 Tính Năng Cùng Một Lúc

## 1. Mở bài: Triết lý Spec-Driven và Câu Hỏi Tiếp Theo

- Recap nhanh bài 2: Ở bài trước, ta đã dùng phương pháp Context Engineering để minh bạch hoá việc cần làm, thiết lập rào cản Human Gate nhằm kiểm soát rủi ro kiến trúc trước khi đụng vào code gốc.
- Cùng mở rộng bài toán: Nếu như ta đã có thể minh bạch hoá việc cần làm, lập kế hoạch cho các thay đổi cho codebase trong tương lai và kiểm soát rủi ro.
- Vì vậy việc implement có thể triển khai toàn bộ dự án cùng một lúc. Hãy tưởng tượng rằng chúng ta có các bản kế hoạch hoàn chỉnh, hướng đi rõ ràng và hoạch định từng phần một.
- Ý tưởng cốt lõi ở đây là tiêu chuẩn hoá các thay đổi, mà chúng ta gọi nó là các specs. Mỗi một spec đủ nhỏ để một session của AI hoàn toàn làm chủ mà không bị vượt quá khả năng overview của chúng.

## 2. Cụ thể hoá bài toán

- Đầu tiên, trước khi nhảy vào thiết kế, hệ thống bắt buộc phải đi qua trạm phân loại **Complexity Triage** (Trivial, Small, Standard). Bước này quyết định việc thay đổi đó có cần phải vẽ thiết kế hay không. Những thay đổi Trivial hoặc Small thường sẽ được bỏ qua bước Design để tiết kiệm nguồn lực.
- **Có các Escalation Flags (Cờ báo động)**: Tuy nhiên, bất chấp thay đổi là Small, nếu hệ thống phát hiện các cờ như `new-dependency` (thêm thư viện mới), `data-migration`, hay `cross-boundary` (xuyên module) → **Bắt buộc phải có `design.md`.**
- Nội dung Design khi được kích hoạt:
  - *Gap Analysis*: Hệ thống đang có gì? Cần chắp vá thêm gì?
  - *Architecture Decisions*: Chốt giải pháp rõ ràng và lưu lại lý do.
  - *Risk Map*: Lên chiến lược phòng vệ rủi ro.
- Với tính năng có rủi ro từ Medium trở lên: Bắt buộc AI phải vẽ Diagram bằng Mermaid. Không phác thảo chay. Chằng chịt ở kiến trúc phải được lộ diện để con người dễ dàng review.

## 3. Stage 6: Băm Nhỏ Tasks — Bản Lề Của Việc Thực Thi Code AI

- Đây không phải To-do list tự do. Nó là **"Execution-ordered, dependency-aware checklist"**. Task sau nối task trước, không được tự ý hoán đổi. cf-build sẽ đọc theo thứ tự này để code mù trơn tru.
- Độ phân giải của Task: Phải đủ nhỏ để AI code xong trong một session duy nhất (~50-200 lines). Không để các cạm bẫy "Epic task". Mọi task động đến quá 5 files đều phải bị chẻ nhỏ tiếp.
- Các "Trụ cột" bắt buộc của một Task để rào AI thực thi:
  - `Deps`: Task này đợi task nào? CF-Build nhìn đây để biết mạch.
  - `Approach (Phương án)`: **Luật tối thượng**. AI Plan trích xuất đường dẫn code cũ (VD: "Theo pattern ở `auth/handler.ts:45`") ở phần Discovery và nhét vào Approach. AI Build chỉ nhìn đây mà làm, không tốn token tự đi khám phá lại codebase. Bridging Context hoàn hảo!
  - `Test`: Thêm logic → Bắt buộc Unit Test. Sửa Flow UI → Bắt buộc E2E. Ngoại lệ N/A cực kì hạn chế (chỉ cho docs/config).
  - `Done criteria`: Đo đếm được ngay.

## 4. Stage 7: Oracle Validation — Luật Sư Phản Biện Bản Kế Hoạch

- `cf-oracle` là một siêu AI agent **độc lập hoàn toàn** — Không tham gia lập plan, chỉ đóng vai trò chọc ngoáy, tìm lỗ hổng:
  - Task dependency có bị cycle (vòng lặp chết) không?
  - Specs đã cover đủ Scenario test chưa?
  - Design có lỗ hổng kiến trúc nào mà Discovery bỏ sót?
- Kết quả trả ra danh sách: **must-fix** (bắt buộc) và **nice-to-fix**.
- **Kỹ sư là người Triage (phân loại) cuối cùng:** Accept (fix ngay) hoặc Reject (có lý do) từng finding của Oracle. Không được blindly auto-accept. Chốt chặn "Human-in-the-loop" phát huy uy lực.

## 5. Giá Trị Lõi: Minh Bạch Hóa Quá Trình Suy Nghĩ Của AI

- Ý tưởng sâu xa của quy trình này là **Văn bản hoá mọi ý định thực thi**. Mọi suy nghĩ, lập luận kiến trúc, những nhượng bộ kỹ thuật hay cả comment phản biện của AI (Oracle review) đều được chia nhỏ và đính kèm vào các mốc thời gian rõ ràng.
- Nó tạo ra một **kho lịch sử phát triển sản phẩm (Knowledge Graph)** hoàn toàn minh bạch. Hàng tháng hay hàng năm sau, bất kì lập trình viên nào nhìn vào cũng truy xuất được lý do tại sao đoạn code này lại được quyết định viết ra như vậy. Quản lý dự án lúc này trở thành quản lý "lịch sử thiết kế".
- Bằng cầu nối từ Specs → Cấu trúc hoá Design → Phân rã Tasks chặt chẽ, ta tạo ra một đường ray hoàn hảo. Khi đưa sang Handoff, các AI phụ trách gõ code (`cf-build`) chỉ việc răm rắp thực thi theo luồng đã chốt mà không cần phải tự nghĩ hay đoán sai ngữ cảnh.

## 6. Kết luận: Mở ra các khả năng

- Việc lập Planning chi tiết và khắt khe không phải là một "overhead" tốn kém. Đó là lớp màng lọc để **quản lý các AI một cách vô cùng dễ dàng và an toàn**.
- Mở ra các khả năng: Với cách làm lập kế hoạch chặt chẽ, lưu lại toàn bộ bằng chứng (tôi gọi là các artifacts) như một nhật ký phát triển dự án.
- Ta dễ dàng triển khai hàng chục, thậm chí hàng trăm tính năng cùng một lúc bằng cách khởi tạo rất nhiều sessions chạy song song.
- Từ đó một dự án hàng chục tính năng có thể hoàn thành trong một buổi tối, nhưng vẫn đảm bảo các tiêu chuẩn về chất lượng phần mềm, đồng thời duy trì khả năng kiểm soát source code cho lập trình viên.
