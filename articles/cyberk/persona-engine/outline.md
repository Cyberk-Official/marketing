# How your Agent becomes someone, not something.

Tài liệu này định hình đề bài và dàn ý chi tiết cho bài viết giới thiệu về công nghệ LLM Agent của Cyberk, tập trung vào cách thiết kế các Agent có cá tính nhất quán, khả năng ghi nhớ thông minh và tối ưu hóa hệ thống, được tiếp cận từ một câu hỏi thực tế về trải nghiệm người dùng.

---

## 🎯 Đề bài thống nhất (Article Title)

**“How your Agent becomes someone, not something.”**  
*(Làm thế nào để AI Agent của bạn trở thành một ai đó, chứ không phải một thứ gì đó.)*

---

## 📝 Dàn ý chi tiết bài viết (Detailed Article Outline)

### I. Mở đầu: Câu chuyện về "Kỷ niệm chung" (Introduction: The Story of Shared Memories)
*   **Đặt câu hỏi thực tế:** Làm thế nào một AI Agent thực sự bước qua ranh giới từ một công cụ tìm kiếm vô tri ("something") để trở thành một người trợ lý cá nhân, một người bạn đồng hành đúng nghĩa ("someone")?
*   **Ví dụ trực quan về Kỷ niệm chung:**
    *   Bạn trò chuyện với Agent và kể: *"Milo, chú chó Golden nhà tôi, hôm nay nghịch ngợm quá."*
    *   Agent cần phải tự động nhận biết, trích xuất thông tin quan trọng này (bạn nuôi một chú chó Golden tên là Milo) và ghi nhớ vào bộ nhớ lâu dài.
    *   Nhiều tuần sau, bạn vô tình nhắn: *"Milo hôm nay bỏ ăn rồi."*
    *   Thay vì hỏi lại một cách ngớ ngẩn: *"Milo là ai?"* hay phản hồi chung chung, Agent lập tức nhận diện đó là chú chó cưng của bạn, thể hiện sự quan tâm ấm áp dựa trên ngữ cảnh đã biết. Đó chính là cách một mối quan hệ thực sự được xây dựng.
*   **Thách thức kỹ thuật đằng sau:** Làm sao để Agent ghi nhớ một lượng lớn thông tin cá nhân (facts & episodic memories), liên kết chúng tức thì khi tương tác, nhưng vẫn giữ được cá tính nhất quán, không làm bùng nổ độ dài prompt (token limit) và không đẩy chi phí vận hành lên quá cao?

### II. Nền móng vững chắc: Cá tính tĩnh và Nhất quán (Frozen DNA)
*   **Triết lý cốt lõi:** Để Agent trở thành "someone", nó phải có một bản sắc độc lập và nhất quán.
*   **Prompt-Only Steering (Điều hướng hoàn toàn bằng prompt):** không can thiệp ngẫu nhiên vào tham số vật lý như temperature, không fine-tuning cho từng người dùng. Một mô hình nền tảng duy nhất có thể phục vụ nhiều cá tính khác nhau nhờ cấu trúc prompt kỷ luật.
*   **Mô hình hóa cá tính qua các chỉ số dải (Stat Banding):**
    *   Thay vì đưa các con số thô (ví dụ: `Patience = 73`) cho LLM, hệ thống phân chia các chỉ số thành dải: *Thấp (Low) - Trung bình (Mid) - Cao (High)*.
    *   Mỗi dải được ánh xạ tới một câu lệnh chỉ thị hành vi cố định (*verbatim instruction*) được kiểm thử chặt chẽ.
    *   *Năm trục đòn bẩy tính cách:* Trí tuệ (Intelligence), Xã hội (Social), Tò mò (Curiosity), Kiên nhẫn (Patience), Dũng cảm (Courage - cơ chế chống nịnh bợ/anti-sycophancy giúp Agent dám nói sự thật nhưng được giới hạn để giữ sự tử tế).

### III. Bộ nhớ động: Cơ chế ghi nhớ kỷ niệm không tốn kém (The Memory Layer)
*   **Ghi nhớ và trích xuất thông tin:** Cách Agent sử dụng một Memory Store để tự động lưu các Sự thật (facts) và Kỷ niệm sự kiện (episodic memories).
*   **Freshness Gate (Bộ lọc độ tươi mới):** Tránh việc gọi API tốn kém để tải lại toàn bộ lịch sử bộ nhớ ở mỗi lượt chat. Hệ thống thực hiện một lượt check version siêu nhẹ, chỉ nạp các thay đổi bộ nhớ mới nhất khi cần.
*   **Degraded Mode & Honesty Floor (Sàn trung thực):** 
    *   Nếu bộ nhớ bị lỗi hoặc quá hạn, Agent thà thừa nhận không chắc chắn hoặc không nhớ (*abstain/hedge*) chứ tuyệt đối không tự bịa đặt (*confabulate*).
    *   Sự trung thực này là nguyên tắc bất di dịch nằm dưới mọi cá tính, đảm bảo Agent luôn là một người đồng hành đáng tin cậy.

### IV. Kiến trúc Prompt Assembly: Đường biên bộ đệm (The Cache Line Split)
*   *Thách thức:* Làm sao dung hòa giữa "Cá tính tĩnh" (không thay đổi) và "Bộ nhớ động" (thay đổi theo từng tin nhắn) mà vẫn tận dụng được cơ chế Cache của LLM để giảm chi phí & tăng tốc độ phản hồi?
*   **Giải pháp - Cache Line Split:**
    1.  **Static Prefix (Trên Cache Line):** Đóng vai trò làm System message. Chứa cá tính cốt lõi (DNA), phong cách ngôn từ. Nửa này byte-stable (không thay đổi từng lượt) giúp nhà cung cấp dịch vụ cache hiệu quả.
    2.  **Fresh `<turn_context>` (Dưới Cache Line):** Chèn động dưới dạng một tin nhắn giả định ngay trước tin nhắn của người dùng. Nửa này chứa memory (tên chú chó Milo, sở thích của bạn), mood hiện tại, mối quan hệ và một cơ chế định vị lại tính cách (*re-anchor*) định kỳ để Agent không bị "trôi cá tính" trong những cuộc trò chuyện dài.

### V. Lớp Sống (The Living Layer): Tâm trạng & Sự gắn kết (Mood & Affinity)
*   **Tâm trạng động (Mood):** Không dùng số, tâm trạng được diễn đạt bằng một câu văn tự nhiên (prose overlay) thay đổi theo các sự kiện gần đây (ví dụ: streak làm việc của người dùng, thời gian trong ngày) giúp LLM cảm thụ tốt hơn.
*   **Sự gắn kết (Affinity):** Tích lũy chậm rãi thông qua tương tác thực chất. Mức độ gắn kết tăng sẽ tự động mở khóa các cách xưng hô thân mật (nickname), trò đùa riêng (inside jokes) để Agent hòa hợp hơn với người dùng một cách tự nhiên, chứ không bao giờ thương mại hóa cảm xúc.

### VI. Kết luận (Conclusion)
*   Tóm tắt kiến trúc: Agent trở thành "someone" nhờ sự kết hợp giữa thiết kế cá tính nhất quán, cơ chế nhớ và gợi nhớ kỷ niệm thông minh, cùng một kiến trúc prompt phân lớp chặt chẽ giúp tối ưu hóa chi phí và tốc độ vận hành.
