# Metadata

- **Tags**: AI Agents, Software Planning, Spec-Driven Dev
- **Headline**: The Missing Step Before AI Writes Your Code
- **Title**: Why Planning Is the Most Important Phase in AI-Driven Development
- **Cover Image**: ./assets/thumbnail.svg

---

# Dàn Ý — Bài 1: Đặt vấn đề & Stages 1–4

## 1. Mở bài: Cái Hook

- Cảnh quen thuộc: Lovable, v0, Cursor — AI sinh ra app hoàn chỉnh trong vài phút. Founder hào hứng. Demo sáng bóng.
- Câu hỏi treo lơ lửng: *Nhưng 3 tháng sau, khi cần thay đổi một tính năng — ai là người thực sự hiểu cái hệ thống đó đang chạy như thế nào?*
- **Thông điệp mở:** Vấn đề không phải AI viết code sai. AI viết rất nhanh và trông rất đúng. Vấn đề là **tốc độ đó khiến chúng ta dần mất kiểm soát code** — cho tới khi có sự cố, chúng ta mới nhận ra không ai thực sự hiểu hệ thống đang chạy.

## 2. Phân Tích Vấn Đề: Tại Sao Bạn Mất Kiểm Soát Code?

Cần viết thành nhiều điểm độc lập, mỗi điểm có ví dụ thực tế để thuyết phục. Đây là phần dày nhất của bài — đây là "nỗi đau" cần được khắc họa đủ sâu.

### Point 1: Ảo giác review — "It looks quite good"

- Nghiên cứu thực tế: con người chỉ có thể review hiệu quả khoảng 200–400 dòng code trước khi não bắt đầu bỏ qua.
- Khi dùng AI: một task đơn giản có thể sinh ra 500–1000 dòng. Reviewer nhìn vào, thấy cấu trúc hợp lý, cú pháp đúng → approve.
- **Ví dụ thật:** Một developer dùng AI hoàn thành toàn bộ tính năng dashboard trong một buổi sáng: tạo DB schema, viết API, xây FE có responsive, dựng các bảng phụ, biểu đồ. Changes ~500 dòng. PR được tạo lúc 11 giửd sáng.
- Reviewer nhìn vào: nếu muốn review tử tế, phải mổ từng query, kiểm tra schema migration, trace lại API contract, chạy thử các cạnh edge-case — mất vài tiếng. Trong khi vẫn còn đống task của mình chưa xử lý xong.
- Kết quả tự nhiên: thỏa hiệp. Nhìn qua, code AI trông có vẻ 'uy tín', cấu trúc ngăn nắp, AI-generated comments đầy đủ — Approve.
- **Cái nguy hiểm không phải ở PR đó.** Nó là ở việc mỗi lần thêm một tính năng lớn, vùng code mà cả team không thực sự hiểu lại phình ra thêm. Tích lũy dần. Đến lúc cần sửa, không ai dám đụng vào.

### Point 2: Điểm mù tích lũy — Vùng "không ai thực sự hiểu"

- Mỗi PR vibe-coded thêm vào một vùng mà chỉ người viết prompt (và AI) biết tại sao nó ở đó.
- Sau vài tháng: không có ai trong team hiểu >40-50% codebase. Mỗi người chỉ hiểu phần họ tự prompt.
- **Ví dụ thật [Dự án Blockchain]:** Cyberk nhận bàn giao một hệ thống 10,000–20,000 LOC từ team dev cũ. Không có knowledge transfer chính thức. Team mới phải học toàn bộ codebase từ video recording và documentation không đầy đủ. Rủi ro này được xác định ngay từ đầu là pain point nghiêm trọng nhất (#1 severity). Audit ban đầu kết luận: chi phí *rebuild lại từ đầu thấp hơn chi phí sửa các lỗi kiến trúc tích lũy trong hệ thống cũ*.

### Point 3: AI tối ưu cho "chạy được", không phải "chạy đúng khi production"

- LLM không biết context thực tế: flow thanh toán ngoài đời có bao nhiêu edge case? API bên thứ 3 hoạt động khác nhau giữa sandbox và production ra sao?
- Nó viết code đúng với môi trường dev, nhưng sai hoàn toàn với thực tế production.
- **Ví dụ thật [Dự án Fintech/Open Banking]:** Team tích hợp luồng thanh toán qua Open Banking API. Toàn bộ quá trình test trên sandbox đều pass. Lên production ngày đầu tiên: authorization flow giữa các ngân hàng khác nhau (OP vs Nordea) behave hoàn toàn khác sandbox → thanh toán lỗi hàng loạt. Không ai phát hiện trước vì AI không được hỏi: *"Sandbox và production API có cam kết behavior giống nhau không?"* Cyberk phải dự phòng thêm 25% timeline và 0.5 FTE QA chỉ để xử lý rủi ro này.

### Point 4: Ownership vacuum — Không ai chịu trách nhiệm

- Code do AI viết: khi bug xảy ra, không ai "sở hữu" nó. Không có người nào thực sự hiểu tại sao đoạn code đó lại được viết theo cách đó.
- Đây là dấu hiệu của một team đang **bị AI dắt đi**, không phải đang **dùng AI như công cụ**.

### Hệ Quả Cuối: Vòng Xoáy Diệt Vong (The Death Spiral)

Bốn điểm trên không xảy ra rời rạc. Chúng kết hợp thành một vòng xoáy:

- Kiến trúc ban đầu dần bị lệch theo từng PR — nhưng không ai nắm chắc được code còn tuân thủ thiết kế gốc hay không nữa.
- Bugs bắt đầu xuất hiện. Ban đầu nhỏ, dễ sửa. Team tiếp tục dùng AI để sửa — nhanh, tiện, không cần hiểu sâu. Vòng lặp quay nhanh hơn.
- Nhưng mỗi lần AI "sửa" một bug mà không hiểu nguyên nhân gốc rễ, nó đang vá víu lên một cấu trúc đang mục dần. Bugs khó hơn bắt đầu xuất hiện.
- Đến một điểm tới hạn: team nhận ra họ không còn control được source nữa. Sửa một chỗ, vỡ ba chỗ khác. Codebase đã trở thành **mớ spaghetti không thể cứu vãn**.
- Quyết định cuối cùng: **đập đi xây lại.** Toàn bộ chi phí và thời gian trước đó bị xóa sổ.

> Cái đắt nhất trong phát triển phần mềm không phải là viết code. Là phải viết lại nó.

## 3. Giải Pháp: Tầng Hoạch Định (The Planning Layer)

- **Bản chẩn:** điểm mù xuất hiện vì ta để AI *quyết định cả hướng đi lẫn cách làm* trong cùng một bước. Giải pháp: tách bạch hai việc này ra.
- **Giải pháp cụ thể:** Trước khi chạm vào code, buộc phải có một **bản kế hoạch trên 1 trang A4** đặc tả rõ:
  - **Phương pháp và cách làm:** Tiếp cận bài toán theo hướng nào? Tại sao chọn hướng này thay vì các hướng khác?
  - **Side-effects lên source code hiện tại:** Thay đổi này sẽ đụng vào những module nào? Rủi ro gì?
  - **Cảnh báo kiến trúc (Architecture Warning):** Nếu thay đổi có ảnh hưởng tới architectural decisions cũ, phải warning rõ ràng — không được để AI "lặng lẽ" thay đổi kiến trúc mà không ai hay.
- **Review và bảo vệ:** Plan này đi qua vòng phản biện. Lập trình viên phải **defend được giải pháp của mình** trước khi AI được phép viết một dòng code. Review một plan 1 trang dễ hơn review 500 dòng code gấp 10 lần — và bắt lỗi được sớm hơn nhiều.
- **Bonus: Context Engineering cho AI:** Khi AI được giao code cùng plan đó, nó biết chính xác *cài cód vào đâu, pattern nào, tại sao*. Token ít hơn. Độ chính xác cao hơn. AI không cần “đoán” nữa.

## 3. Quy trình cf-plan: Stage 1–4

## 4. Quy Trình cf-plan: 4 Stage Cụ Thể

### Triết Lý Nền: Chia Nhỏ Đến Khi Vừa Tầm Kiểm Soát

Trước khi nói về các stages, cần hiểu nguyên tắc cốt lõi:

- **Quy tắc 1 trang A4:** Nếu một thay đổi cần hơn 1 trang để mô tả → đó là **Epic**, không phải task. Epic phải được phân rã tiếp thành các specs nhỏ hơn. Chỉ khi nào plan vừa 1 trang → mới đủ nhỏ để control.
- **Spec-Driven:** Mọi code change đều được coi là một Spec. Mỗi Spec có một bản plan riêng. Không có Spec → không có code.
- **Lưu trữ như nhật ký:** Toàn bộ quá trình — plan, phản biện, quyết định, lý do — đều được lưu vào file. Sau này khi debug hoặc cần hiểu tại sao code được viết theo cách đó, team có thể truy lại nguồn gốc từng dòng quyết định.

> Đây là điểm đảo ngược tư duy: cách làm này khiến code **minh bạch hơn cả human-only**. Với dev truyền thống, chỉ có code — không có "tại sao". Với Spec-Driven AI, mọi quyết định đều có dấu vết.

---

### Stage 1: Complexity Triage — Thay Đổi Này Lớn Cỡ Nào?

- Hỏi ngay từ đầu: thay đổi này thuộc loại gì?
  - **Trivial** → đổi text, config nhỏ → skip phần lớn quy trình, ship nhanh.
  - **Small** → vài module → quy trình rút gọn.
  - **Standard** → cross-cutting, nhiều package → **full ceremony** — không được bỏ bước nào.
- **Escalation Flags** — cờ đỏ override mọi phân loại ban đầu:
  - `security-privacy`, `data-migration`, `new-api-contract` → bắt buộc thêm Design & Review gắt dù change trông có vẻ nhỏ.
  - Máy không "du di". Thấy cờ đỏ → kéo còi, không thương lượng.
- **Tại sao quan trọng?** Dev thường đánh giá sai mức độ bằng cảm tính — "cái này chỉ 15 phút". Triage đo bằng dữ liệu, không phải cảm giác.

### Stage 2: Discovery — Biết Mình Đang Đứng Ở Đâu

- Chạy code analysis tự động → document hóa kiến trúc hiện tại → codebase trở nên minh bạch.
- Agent đọc và tổng hợp. Không phải dev ngồi đọc tay mấy tiếng.
- Kết quả: bức tranh rõ ràng về hệ thống trước khi quyết định thay đổi gì.

### Stage 3: Proposal — Đề Xuất & Chọn Hướng Đi

> 📌 *Stage này đủ sâu để tách thành bài riêng: **"Cách chúng tôi research một task trước khi code"** — [→ Xem bài chi tiết]*

- AI research đa chiều: internet, codebase hiện tại, GitHub community.
- Tổng hợp thành **bảng so sánh các hướng giải pháp** — ưu nhược điểm rõ ràng.
- **Con người (Kỹ sư) chọn hướng đi.** AI đề xuất, không được tự quyết.
- Vòng phản biện:
  - **AI Oracle phản biện plan** — tìm lỗ hổng, rủi ro chưa được xét đến.
  - **Code Reviewer phản biện** — đánh giá tính khả thi, tác động lên codebase.
  - **Proposal bảo vệ** — Kỹ sư phải defend được lựa chọn của mình bằng lý do kỹ thuật cụ thể.
- Tất cả arguments, phản biện, và quyết định cuối → **lưu vào file**. Đây là "nhật ký" của từng Spec.

### Stage 4: Specs — Đóng Gói Thành Ngôn Ngữ Thực Thi

- Kỹ sư chốt hướng → AI đóng gói thành Spec với format chuẩn.
- Mỗi Spec **bắt buộc có Scenario kiểm thử** — không có Scenario → Spec bị reject, không được triển khai.
- Spec là "hợp đồng" giữa con người và máy: đây là những gì sẽ thay đổi, đây là cách đo thành công.
- Khi `cf-build` cầm Spec để code: nó biết chính xác code vào đâu, pattern nào, tại sao — **không cần đoán, không tự phát minh kiến trúc mới.**

## 4. Kết Bài 1: Blueprint Trước, Búa Sau

- Planning không phải overhead. Đó là thứ duy nhất giúp bạn kiểm soát khi AI đang làm 80% công việc.
- Bài tiếp theo: sau khi có Specs, ta làm gì? → Design, Tasks, và Oracle Review.
