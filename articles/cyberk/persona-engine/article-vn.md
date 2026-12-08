# How your Agent becomes someone, not something.

Làm thế nào để một AI Agent trở thành trợ lý cá nhân đúng nghĩa, hay thậm chí là một người bạn đồng hành của người dùng? 

Đó là câu hỏi lớn mà bất kỳ đội ngũ phát triển Agent nào cũng phải đối mặt. Ranh giới giữa một công cụ vô tri ("something") và một thực thể có cá tính ("someone") thực ra rất mong manh. Nó nằm ở việc Agent đó có khả năng tạo ra và gợi nhắc về những "kỷ niệm chung" hay không.

Hãy quan sát một tình huống thực tế:
*   **Lượt chat thứ nhất:** Người dùng chia sẻ: *"Milo, con Golden nhà mình hôm nay nghịch quá."* Agent trả lời vui vẻ, ghi nhận thông tin.
*   **Hai tuần sau:** Người dùng hỏi ngắn gọn: *"Milo đỡ chưa?"* (sau một đợt ốm ngắn).

Nếu Agent phản hồi bằng một câu hỏi ngây ngô: *"Milo là ai vậy bạn?"* hoặc đưa ra lời khuyên y tế chung chung – ảo ảnh về một người đồng hành sẽ lập tức tan vỡ. Agent lúc này chỉ là một cỗ máy trơ lỳ không ký ức. 
Nhưng nếu nó trả lời: *"Đỡ rồi bạn, hôm trước bạn nói nó bỏ ăn làm mình cũng lo. Cu cậu chịu ăn lại chưa?"* – mối liên kết giữa người và máy lập tức được thiết lập. 

Để giải quyết bài toán này mà vẫn tối ưu được latency, chi phí vận hành (cost) và tính nhất quán của cá tính, đội ngũ kỹ sư tại Cyberk thiết kế một kiến trúc xử lý prompt đặc biệt. Dưới đây là cách hệ thống hiện thực hóa nó.

---

## 1. Ý tưởng thiết kế cốt lõi: Bộ đôi Fact DB và Vector DB

Để tạo ra trải nghiệm "nhớ Milo" như trên, hệ thống không thể nhồi nhét toàn bộ lịch sử trò chuyện vào prompt. Giới hạn token của LLM và chi phí API sẽ nhanh chóng làm phình ngân sách vận hành trước khi sản phẩm có người dùng thật. Thay vào đó, kiến trúc dữ liệu được thiết kế xoay quanh hai cột trụ chính: **Fact DB** và **Vector DB**.

```
                      [ Tin nhắn của User ]
                                │
                                ▼
         ┌──────────────────────┴──────────────────────┐
         ▼                                             ▼
  [ Fact DB (SQL) ]                            [ Vector DB ]
 - Lưu trữ sự thật cô đọng                    - Lưu episodic memories
 - Ví dụ: "nuôi chó: Milo"                   - Vector search ngữ cảnh cũ
 - Fact-check thông tin mới                   - Lấy k = 6 đoạn liên quan nhất
         │                                             │
         └──────────────────────┬──────────────────────┘
                                ▼
                       [ Freshness Gate ]
                    - Một check version siêu rẻ
                    - Chỉ fetch memory khi version đổi
                                │
                                ▼
                     [ Tiêm vào Turn Context ]
```

### Fact DB (Cơ sở dữ liệu Sự thật)
Đây là nơi lưu trữ các thông tin thực tế, có tính chất xác thực cao về người dùng dưới dạng key-value cô đọng (ví dụ: `nuôi_chó: Golden, tên: Milo`). Hệ thống giới hạn tối đa 32 facts để tránh làm phình prompt. 

Mỗi khi người dùng đưa ra thông tin mới, hệ thống không ghi nhớ bừa bãi. Một quy trình **Fact-check** chạy ngầm để đối chiếu thông tin mới với các facts đã lưu trong Fact DB:
*   *Nếu là thông tin bổ sung* (ví dụ: *"Milo nhà em hôm nay tròn 2 tuổi"*), hệ thống cập nhật hoặc thêm mới thuộc tính `tuổi: 2`.
*   *Nếu có sự mâu thuẫn* (ví dụ trước nói Milo là chó Golden, nay lại bảo Milo là mèo Ba Tư), Agent sẽ kích hoạt cơ chế làm rõ hoặc xử lý ngoại lệ thay vì lưu trữ dữ liệu rác.

### Vector DB (Truy xuất kỷ niệm nhanh)
Bộ nhớ sự kiện (Episodic Memories) được lưu trữ dưới dạng các vector nhúng (embeddings) trong Vector DB. Khi người dùng nhắn: *"Milo đỡ chưa?"*, hệ thống thực hiện vector search để quét và truy xuất `k = 6` đoạn hội thoại cũ có độ tương đồng ngữ cảnh cao nhất. Quá trình này diễn ra trong vài mili-giây, giúp Agent lập tức tái hiện lại bối cảnh Milo bị ốm để trả lời người dùng.

### Freshness Gate (Cổng lọc độ tươi mới)
Để giảm thiểu độ trễ mạng khi gọi API truy vấn dữ liệu ở mỗi lượt chat, Agent sử dụng một **Freshness Gate**. Trước khi lắp ráp prompt, hệ thống chỉ chạy một lệnh kiểm tra phiên bản bộ nhớ (version poll) siêu nhẹ qua RPC. Nếu phiên bản không đổi (trường hợp phổ biến nhất), Agent dùng luôn snapshot bộ nhớ đã cache cục bộ. Chỉ khi phát hiện phiên bản mới, nó mới fetch các phần delta thay đổi.

---

Đến đây, hệ thống đã có khả năng ghi nhớ và truy xuất kỷ niệm chung một cách thông minh. Nhưng **nhớ** mới chỉ là một nửa — nửa còn lại là **cách Agent sử dụng những ký ức đó để phản hồi với đúng cá tính, đúng giọng điệu và đúng cảm xúc**. 

Trong **Phần 2**, chúng ta sẽ đi sâu vào kiến trúc Frozen DNA (cá tính tĩnh), Cache Line Split (tối ưu chi phí prompt), và Living Layer (lớp cảm xúc động) — những cơ chế biến một Agent biết nhớ thành một Agent biết *cảm*.
