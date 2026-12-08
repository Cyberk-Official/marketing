# Spec-Driven AI: Kỷ Luật Mới Để Không Bị AI Dẫn Dắt

Chúng ta đang ở trong một giai đoạn mà tốc độ tạo ra phần mềm chưa bao giờ nhanh đến thế. Với những công cụ như Cursor hay Lovable, một ý tưởng có thể biến thành ứng dụng chạy mượt mà ngay trên máy tính của bạn chỉ sau vài giờ. Founder hài lòng, sản phẩm thành hình, tiến độ vượt kỳ vọng.

Nhưng có một câu hỏi mà chúng tôi luôn đặt ra cho các dự án phát triển quá nhanh: **Ba tháng sau, khi bạn cần thay đổi một luồng logic cốt lõi, ai trong team thực sự hiểu hệ thống này đang vận hành như thế nào?**

Vấn đề không nằm ở chất lượng code do AI sinh ra. AI viết code nhanh, tối ưu và hầu hết đều chạy đúng yêu cầu ở thời điểm đó. Vấn đề nằm ở chỗ: **Chính tốc độ này lại là nguyên nhân khiến một dự án dần mất đi quyền kiểm soát mã nguồn.**

Tại Cyberk, qua hàng chục dự án tiếp nhận và tái cấu trúc, chúng tôi nhận ra một quy luật: **AI cần kỷ luật, và mã nguồn cần bản thiết kế (blueprint).**

---

## Sự Trượt Dốc Về Kiến Trúc (The Loss of Architecture)

Để thấy rõ điều này, hãy nhìn vào hành trình quen thuộc của một dòng code (Pull Request) từ lúc sinh ra đến lúc bị gộp vào hệ thống.

Vấn đề bắt đầu ngay từ **Ảo giác Review Code**. Độ tập trung của con người thường chỉ giới hạn ở việc xem xét 200–400 dòng code. Nhưng một cú chốt với AI có thể lập tức đổ xuống 500–1000 dòng mã nhằng nhịt. Khi phải đối mặt với một thay đổi phình to – nhét chung cả cấu trúc Database, luồng API, đến thiết kế giao diện vào một buổi sáng – người Reviewer bị đẩy vào thế bí. Thật khó để có đủ thời gian gỡ tung từng luồng dữ liệu hay giả lập các trường hợp ngoại lệ. Và nếu giao diện lên màu mượt mà, định dạng code trông "chuẩn chỉ", PR đó thường được bấm Duyệt. Sự nguy hiểm không nằm ở lần duyệt dễ dãi đó, mà ở việc nó dần trở thành văn hóa của tổ chức.

Hệ quả đến ngay sau đó là **Sự tích tụ liên tục của các hộp đen**. Vì lập trình viên không trực tiếp viết ra logic mà chỉ "đặt hàng", dần dà dự án hình thành những vùng code rộng lớn mà không cá nhân nào tường tận. Mọi nguyên lý vận hành lớp bên dưới bị che phủ. Khi được hỏi tại sao tính năng lại được rẽ nhánh như thế, câu trả lời thường thấy là: *"Vì AI mớm cho như vậy."*

Tiếp đến là **Sự lệch pha với môi trường thực tế**. Trí tuệ nhân tạo chỉ tối ưu hóa mã để chạy "xanh" trên môi trường kiểm thử ở đúng thời điểm nó học ngữ cảnh. Nó không tự bám rễ vào bối cảnh kinh doanh ngoài đời. Lượng truy cập ồ ạt, những bước xác thực phức tạp phân mảnh từ ngân hàng gốc, hay độ trễ cân bằng tải là những thứ khác biệt hoàn toàn giữa Sandbox và Production. Một mã nguồn chạy êm ru trên máy cục bộ có thể giật sập cả hệ thống vào ngày Go-live đầu tiên. Đó là vì AI không bị đóng khung trong một bộ quy tắc (edge-case specs) ngay từ lúc gõ dòng code đầu tiên.

Khi mọi thứ đạt đến điểm giới hạn, **Sự vắng bóng tính làm chủ (Ownership Vacuum)** sẽ đưa dự án vào vòng xoáy tận cùng. Dấu hiệu ban đầu rất nhỏ: một vài lỗi (bugs) lặt vặt xuất hiện. Lập trình viên không thể lật lại nguyên lý gốc để vá lỗi. Suy nghĩ tự nhiên nhất? Lại quẳng mớ log lỗi vào chat và ép AI phải "fix nó đi". Bug dễ xử được dập tắt nhanh chóng, khiến vòng lặp vá lỗi diễn ra ngày càng vội vã. Nhưng mỗi lần AI "chữa cháy", nó lại lén lút trát thêm những lớp logic gượng ép (patch) phá hỏng kiến trúc ban đầu.

Đến khi vòng lặp quay đủ nhanh, bạn hoàn toàn mất đi khả năng kiểm soát mã nguồn. Lỗi khó hơn xuất hiện, vỡ liên đới nhiều nơi cùng lúc, biến toàn bộ dự án thành một mớ spaghetti đan chéo không thể cứu vãn. Và khi đứng trước một hệ thống đã nát bươm, mọi team engineer đều đưa ra chung một quyết định: **Đập đi viết lại từ đầu.** Đây luôn là khoản thuế đắt đỏ nhất trong phát triển phần mềm.

---

## Giải Pháp: Tầng Hoạch Định (The Planning Layer)

Gốc rễ của vòng xoáy này đều hội tụ về một điểm: **Chúng ta đang thả cho AI quyết định cả "hướng đi" lẫn "cách làm" trong cùng một nhịp đập.**

Để AI trở thành đòn bẩy vững chắc thay vì quả bom nổ chậm, chúng ta cần chèn một "lớp kiểm soát" vào giữa ý tưởng và dòng code đầu tiên. Ở Cyberk, mọi lịch trình phát triển đều phải chạy qua lưới lọc của **Spec-Driven Development** (Lập trình dẫn động bằng Đặc tả).

Thay vì vật lộn review 500 dòng code lạnh lùng sau khi sự đã rồi, chúng tôi lùi lại một bước: Buộc lập trình viên phải đệ trình **Bản Kế Hoạch (Plan) không dài quá 1 mặt giấy A4**. Nguyên lý rất rõ ràng — Mọi thay đổi code là một Spec. Nếu việc giải thích phương án đó vượt quá 1 trang A4, nó là một Epic (tính năng lớn) và phải bị chém nhỏ lại. Chỉ khi nào Plan nằm vừa vặn trên 1 trang giấy, khối lượng thay đổi đó mới nằm trong vạch an toàn để con người kiểm soát.

Tờ A4 này yêu cầu người kỹ sư phải rạch ròi 3 điểm chết:

- **Phương pháp:** Tiếp cận bài toán bằng con đường nào? Vì sao các ngã rẽ khác bị loại bỏ?
- **Tác động (Side-effects):** Giải pháp này sẽ va đập vào những module hiện hữu nào?
- **Cảnh báo (Architecture Warning):** Nó có bẻ cong triết lý thiết kế tổng thể của toàn dự án không?

Với tờ A4 trên tay, Người kỹ sư phải đứng ra **bảo vệ (defend) phương án của mình** trước sự chất vấn của đồng nghiệp và hệ thống AI đóng vai trò phản biện. Mọi lập luận, nhượng bộ kỹ thuật đều được ghi chép lại thành "nhật ký dự án". Chỉ khi bản Plan sống sót qua màn mổ xẻ, nó mới được trao lại cho AI để bắt đầu gõ dòng code đầu tiên.

Trong giới công nghệ, kỹ thuật này được biết đến với tên gọi **Context Engineering** (Kỹ nghệ Ngữ cảnh). Không có phép màu nào ở đây cả. Khi bạn bón cho AI những ngữ cảnh đã được mài giũa cực kỳ sắc bén, nó không còn phải mông lung phỏng đoán. Token được tiết kiệm tối đa, và tỷ lệ code phải đập đi sửa lại tiệm cận mức 0.

---

## 4 Trạm Kiểm Duyệt Của CF-Plan

Để biến triết lý trên thành một cỗ máy chạy tự động, hệ thống điều phối `cf-plan` của chúng tôi vận hành qua 4 trạm kiểm định liền mạch.

**Trạm 1: Phân loại rủi ro (Complexity Triage).** Mọi yêu cầu đều phải đi qua máy quét. Nếu chỉ là đổi giao diện hay text, quy trình được rút gọn. Nhưng nếu đụng chạm tới dữ liệu, API hoặc kiến trúc hạ tầng, quy trình bảo mật cấp cao nhất tự động kích hoạt. Thuật toán đánh giá rủi ro hoàn toàn dựa trên dữ liệu, lạnh lùng gạt bỏ sự tự tin cảm tính của con người kiểu *"tính năng này chỉ cần 15 phút"*.

**Trạm 2: Định vị Codebase (Discovery).** Thay vì Kỹ sư phải mò mẫm đọc lại những luồng code di sản rỗng tuếch suốt nhiều giờ, hệ thống AI tự quét và tài liệu hóa cấu trúc hiện hành. Bạn phải biết hệ thống thực sự đang đứng ở đâu trước khi quyết định bảo AI chồng thêm khối logic mới lên nó.

**Trạm 3: Đề xuất và Lập luận (Proposal).** AI được giao nhiệm vụ rà soát các kho tài liệu, GitHub, Design Patterns để bung ra các lựa chọn thiết kế khả dĩ nhất. **Nhưng quyền chốt hạ thuộc về Người Kỹ sư.** Tại đây, kỹ sư phải đi qua một vòng phản biện 3 góc: AI giả lập vạch lá tìm sâu, Reviewer con người ép góc tính khả thi, và Kỹ sư phải cắn răng bảo vệ quyết định kỹ thuật của mình.

**Trạm 4: Đóng gói Specs và Tư duy TDD.** Sau khi đồng thuận, Bản Đặc tả (Specs) được chốt lại. Ràng buộc tối thượng ở bước này mang đậm tinh thần Test-Driven Development (TDD): **Mỗi Spec bắt buộc đi kèm Kịch bản kiểm thử (Scenarios) cụ thể.** Nếu không có test case rõ ràng, Spec lập tức bị hệ thống đá văng.

Khi bài toán đã bị ép xuống mức độ hạt cực nhỏ và sắc bén này, đội ngũ thực thi (AI Agents) ở trạm tiếp theo chỉ việc trải mã nguồn ra cho khớp với thiết kế đã vẽ. Rất trớ trêu nhưng lại là sự thật: Mã nguồn do AI viết ra theo cách này lại minh bạch và dễ truy xuất nguyên lý hơn cả thời đại chúng ta tự viết code bằng tay.

---

Thiết kế kiến trúc và định chuẩn kế hoạch (Planning) không phải là sự thừa thãi (overhead). Để làm chủ một cỗ máy sinh code tốc độ cao, bạn phải thiết kế một hệ thống phanh hãm tinh vi để giữ dự án bám trụ vững trên quỹ đạo ổn định.

Trong bài viết tiếp theo, chúng tôi sẽ chia sẻ **Cách mạng hóa quy trình Spec-Driven: Phân rã Task và tự động nghiệm thu code với AI Oracle.**
