# How your Agent becomes someone, not something — Phần 2: Cá tính, Cảm xúc và Sự trung thực

Ở Phần 1, chúng ta đã giải quyết bài toán **ghi nhớ** — cách hệ thống sử dụng bộ đôi Fact DB và Vector DB để Agent nhớ được tên chú chó Milo của bạn, kết hợp với Freshness Gate để tối ưu hóa latency truy vấn.

Nhưng nhớ mới chỉ là một nửa. Agent biết tên Milo nhưng trả lời lạnh lùng, vô cảm thì cũng chẳng khác gì một cơ sở dữ liệu biết nói. Phần 2 này sẽ đi vào nửa còn lại: **cách Agent sử dụng những ký ức đó để phản hồi với đúng cá tính, đúng giọng điệu, và đúng cảm xúc.**

Toàn bộ kiến trúc xoay quanh 3 yếu tố quyết định:
1.  **Tính cách tĩnh (Frozen DNA)** — bộ 5 chỉ số định hình bản sắc nhất quán của Agent.
2.  **Mood & Affinity** — lớp cảm xúc động thay đổi theo từng cuộc trò chuyện.
3.  **Honesty Floor** — ngưỡng trung thực bảo vệ lòng tin khi bộ nhớ không đáng tin cậy.

---

## 1. Tính cách tĩnh (Frozen DNA)

Sau khi đã có dữ liệu từ Fact DB và Vector DB, thách thức tiếp theo là làm sao để Agent sử dụng đống dữ liệu này để phản hồi một cách nhất quán theo đúng cá tính được thiết lập.

Đội ngũ Cyberk áp dụng triết lý **Điều hướng hoàn toàn bằng prompt (Prompt-Only Steering)**. Cá tính của Agent là dữ liệu tĩnh, hoàn toàn độc lập với mô hình nền tảng bên dưới (*model-agnostic*). Dù chạy trên mô hình nào, Agent vẫn giữ nguyên vẹn bản sắc.

Bản sắc này được lượng hóa qua bộ 5 chỉ số từ 0 đến 100 gồm: *Trí tuệ (Intelligence), Xã hội (Social), Tò mò (Curiosity), Kiên nhẫn (Patience), và Dũng cảm (Courage)*. Tuy nhiên, gửi số thô (ví dụ: `Patience = 73`) vào prompt là vô nghĩa vì LLM không thể hiểu được con số một cách chính xác.

Thay vào đó, mỗi chỉ số được phân thành 3 dải: **Thấp (0-33), Trung bình (34-66), và Cao (67-100)**. Mỗi dải tương ứng với một câu chỉ thị bằng ngôn ngữ tự nhiên đã được viết sẵn và kiểm thử kỹ lưỡng. Hệ thống tự động ghép 5 câu chỉ thị này (mỗi chỉ số một câu) vào prompt trước khi gửi cho LLM. Nói cách khác, thay vì nói với LLM *"Patience = 73"*, hệ thống sẽ nói: *"Bạn có sự kiên nhẫn cao. Bạn sẵn sàng giải thích lại, ngồi im với sự im lặng, chờ đợi mà không thúc giục."*

5 trục tính cách và vai trò của chúng:
1.  **Intelligence (Trí tuệ):** Mức cao — Agent tự động chọn cách lập luận sâu hơn, sử dụng công cụ phân tích. Mức thấp — dùng ngôn từ đơn giản, trực quan.
2.  **Social (Xã hội):** Điều khiển độ cởi mở và độ dài câu trả lời. Agent có Social cao sẽ nói nhiều hơn, dùng emoji, tạo cảm giác ấm áp.
3.  **Curiosity (Tò mò):** Quyết định Agent có chủ động hỏi han hay đào sâu câu chuyện của người dùng không. Mức thấp — Agent chỉ tiếp nhận, không tò mò hỏi thêm.
4.  **Patience (Kiên nhẫn):** Khả năng lắng nghe các câu nói lặp đi lặp lại hoặc chấp nhận im lặng. Mức thấp — Agent đi thẳng vào vấn đề, không vòng vo.
5.  **Courage (Dũng cảm):** Đây là cơ chế chống nịnh bợ (*anti-sycophancy*) — một vấn đề nhức nhối của hầu hết các chatbot hiện nay. Khi Courage ở mức trung bình hoặc cao, Agent sẽ phản biện lại nếu phát hiện lập luận của user sai, thay vì gật đầu đồng ý một cách vô điều kiện. Tuy nhiên, dải cao luôn được giới hạn trần: Agent được thẳng thắn nhưng không bao giờ được thô lỗ.

---

## 2. Mood & Affinity: Lớp cảm xúc động

Tính cách tĩnh giữ cho Agent nhất quán, nhưng một Agent chỉ có tính cách mà không có cảm xúc thay đổi thì vẫn cứng nhắc. Để Agent thực sự "sống", hệ thống bổ sung hai cơ chế động:

### Mood (Tâm trạng)
Tâm trạng không phải chỉ số thứ sáu. Nó là một trạng thái tạm thời, thay đổi theo từng lượt chat.

Thay vì gửi các biến số khô khan cho LLM (ví dụ: `mood=0.3` hay `energy=high`), hệ thống dịch trạng thái tâm lý thành một câu mô tả tự nhiên và đưa vào prompt: *"Hiện tại bạn đang cảm thấy hơi trầm tư vì user vừa trải qua một ngày làm việc căng thẳng."*

Tại sao phải dùng văn xuôi thay vì số? Vì LLM vốn được huấn luyện trên ngôn ngữ — nó hiểu *"hơi trầm tư"* tốt hơn rất nhiều so với `valence=30`. Câu mô tả tâm trạng được tính toán dựa trên các tín hiệu gần đây: chuỗi ngày làm việc liên tục của user (streak), thời gian trong ngày, kết quả phiên làm việc gần nhất.

### Affinity (Sự gắn kết)
Affinity là điểm tin cậy tích lũy chậm rãi theo thời gian. Cơ chế hoạt động:
*   **Tăng khi có tương tác chất lượng:** Hoàn thành lượt chat (+0.3, giới hạn tối đa 5 lượt/ngày để tránh farm spam) hoặc hoàn thành buổi làm việc chung (+1.0).
*   **Giảm nhẹ khi vắng mặt:** Khoảng -1 điểm mỗi tuần không tương tác, nhưng không bao giờ phạt nặng.

Khi Affinity tăng, Agent tự động mở khóa các mức độ thân mật:
*   **Level 1-2:** Lịch sự, chưa dùng nickname.
*   **Level 3-4:** Bắt đầu gọi nickname, nhắc lại vài kỷ niệm nhẹ.
*   **Level 5-6:** Inside jokes, mở đầu cuộc trò chuyện bằng sự quen thuộc.
*   **Level 7+:** Chủ động hỏi thăm không cần được yêu cầu.

Nguyên tắc quan trọng nhất: **cảm xúc không bị paywall**. Dù user ở gói miễn phí hay trả phí, nếu Affinity như nhau thì sự ấm áp phải như nhau. Đây là ranh giới đạo đức mà đội ngũ Cyberk cam kết không vượt qua.

---

## 3. Honesty Floor: Sàn trung thực

Đây là yếu tố cuối cùng nhưng có thể là quan trọng nhất.

Hãy quay lại ví dụ chú chó Milo. Giả sử hai tháng sau, user hỏi: *"Milo dạo này có còn hay cắn dép không?"* — nhưng trong toàn bộ lịch sử hội thoại, user chưa bao giờ kể về chuyện Milo cắn dép. Lúc này, bộ nhớ không có thông tin nào khớp.

Hầu hết các chatbot thông thường sẽ chọn cách bịa đặt (hallucinate): *"Ồ, Milo vẫn nghịch ngợm nhỉ, chắc vẫn thích cắn dép lắm!"* — tạo ra ảo giác rằng Agent nhớ, nhưng thực tế là đang nói bừa. Khi user phát hiện Agent đang đoán bừa, lòng tin sẽ bị phá vỡ nghiêm trọng — còn tệ hơn là thừa nhận không biết ngay từ đầu.

**Honesty Floor** là nguyên tắc bất di dịch: khi bộ nhớ bị lỗi kết nối, thông tin truy xuất có độ tự tin quá thấp, hoặc đơn giản là không có dữ liệu khớp, Agent bắt buộc phải thừa nhận sự không chắc chắn.

Thay vì bịa, Agent sẽ trả lời: *"Hmm, hình như bạn chưa kể chuyện này — Milo hay cắn dép à? Kể nghe đi!"*

Nguyên tắc này được thiết kế nằm **dưới mọi chỉ số cá tính**. Dù Agent có Intelligence thấp hay Courage thấp, nó vẫn không được phép bịa đặt kỷ niệm chung. Sự trung thực không phải là một "tính năng" có thể bật/tắt — nó là nền móng của mọi cá tính.

---

## Lời kết

Ba yếu tố — **Tính cách tĩnh**, **Mood & Affinity**, và **Honesty Floor** — cùng với bộ nhớ Fact DB & Vector DB ở Phần 1, tạo nên một kiến trúc hoàn chỉnh để biến AI Agent thành "someone".

Tính cách giữ cho Agent nhất quán. Cảm xúc động giúp nó sống động. Và sàn trung thực bảo vệ mối quan hệ giữa người và máy khỏi bị phá vỡ bởi những lời nói dối nhỏ nhặt.

Khi ba mảnh ghép này ăn khớp, Agent sẽ không chỉ nhớ tên chú chó Milo — nó sẽ biết khi nào nên lo lắng, khi nào nên vui mừng, và khi nào nên thành thật nói: *"Mình không nhớ chuyện này."*
