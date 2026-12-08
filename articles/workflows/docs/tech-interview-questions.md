# Bộ Câu Hỏi Phỏng Vấn Dự Án Công Nghệ (Advanced Tech Interview Kit)

**Framework:** StoryBrand (SB7) + Technical Architectural Deep-Dive

**Mục tiêu:** Giúp Content Writer khai thác câu chuyện phát triển sản phẩm từ góc độ **Kỹ thuật chuyên sâu** nhưng vẫn giữ được mạch cảm xúc. Biến những dòng code khô khan thành một hành trình chinh phục thử thách.

---

## Phần 1: Bối Cảnh & "Kẻ Phản Diện" Kỹ Thuật (The Character & The Problem)

*SB7: Một nhân vật (User/System) gặp vấn đề (Villain).*

1. **"Trước khi có hệ thống này, quy trình cũ hoặc hệ thống cũ đang 'chảy máu' ở đâu về mặt kỹ thuật?"**
    * *Gợi ý:* Tốn tài nguyên server? Độ trễ (latency) cao? Dữ liệu không đồng bộ? Hay bảo mật kém?
2. **"Ai hay cái gì là 'Kẻ phản diện' (Villain) thực sự trong dự án này?"**
    * *Gợi ý:* Có phải là lượng traffic đột biến (Scaling)? Hay là một Tech Debt (nợ công nghệ) từ 3 năm trước để lại? Hay là sự phức tạp của nghiệp vụ (Business Logic)?
3. **"Hậu quả xấu nhất sẽ xảy ra nếu chúng ta không giải quyết vấn đề kỹ thuật này là gì?" (The Stakes)**
    * *Ví dụ:* Sập hệ thống vào giờ cao điểm? Lộ dữ liệu người dùng? Chi phí vận hành tăng phi mã?

## Phần 2: Kiến Trúc & Chiến Lược (The Plan - High-Level Design)

*Đây là phần quan trọng nhất để thể hiện chiều sâu kỹ thuật. Yêu cầu Interviewee vẽ hoặc mô tả sơ đồ hệ thống.*

4. **"Anh/chị hãy vẽ sơ lược (hoặc mô tả) kiến trúc High-Level của dự án này. Tại sao lại sắp xếp các khối (block) như vậy?"**
    * *Chi tiết:* Chúng ta đang dùng mô hình nào? (Monolith, Microservices, Serverless, Clean Architecture, hay Event-Driven...?)
    * *Tại sao:* Tại sao mô hình này lại phù hợp nhất với bài toán hiện tại hơn các mô hình khác?
5. **"Dự án có tuân theo các Tiêu chuẩn (Standards) hay Giao thức (Protocols) đặc thù nào không?"**
    * *Blockchain:* Có dùng các chuẩn ERC (ERC-20, ERC-721, ERC-1155...) hay EIP nào không? Tại sao?
    * *Web/System:* Có tuân thủ RESTful, GraphQL, OAuth2, hay các chuẩn bảo mật (ISO 27001, PCI-DSS) không?
    * *Ý nghĩa:* Việc tuân thủ này giúp gì cho việc tích hợp hoặc mở rộng sau này?
6. **"Tại sao lại chọn Tech Stack này (Ngôn ngữ/Database/Framework)?"**
    * *Câu hỏi đào sâu:* "Tại sao chọn [Công nghệ A] thay vì [Công nghệ B] đang hot hơn? Có phải vì hiệu năng, hay vì sự ổn định?"

## Phần 3: Cân Nhắc & Đánh Đổi (Considerations & Trade-offs)

*Trong kỹ thuật, không có giải pháp hoàn hảo, chỉ có sự đánh đổi dựa trên các ưu tiên.*

7. **"Trước khi đặt viên gạch đầu tiên, đâu là 3 yếu tố hàng đầu anh/chị phải đặt lên bàn cân (Design Considerations)?"**
    * *Gợi ý:* Cost (Chi phí) vs Performance (Hiệu năng)? Time-to-market (Tốc độ ra mắt) vs Maintainability (Khả năng bảo trì)? Security (Bảo mật) vs Usability (Tiện dụng)?
8. **"Để đạt được [Tính năng A/Hiệu năng B], team đã phải chấp nhận hy sinh điều gì?" (CAP Theorem)**
    * *Ví dụ:* Chấp nhận dữ liệu chậm 1 vài giây (Eventual Consistency) để đổi lấy việc hệ thống luôn sẵn sàng (High Availability)?
9. **"Trong quá trình thực thi, 'Con quái vật' nào bất ngờ xuất hiện mà team không lường trước được?"**
    * *Gợi ý:* Memory leak? Deadlock database? Gas fee quá cao? API bên thứ 3 bị lỗi?

## Phần 4: Vai Trò Người Dẫn Dắt & "Trái Tim" Hệ Thống (The Guide & The Core)

*SB7: Người dẫn đường có sự thấu cảm và năng lực.*

10. **"Đâu là 'Trái tim' (Core Engine) của hệ thống này? Nó hoạt động phức tạp như thế nào?"**
    * *Mục đích:* Tìm ra module khó nhất, giá trị nhất của dự án (ví dụ: Matching Engine, AI Model, Smart Contract Core).
11. **"Team đã áp dụng nguyên lý kỹ thuật (Engineering Principle) nào làm kim chỉ nam?"**
    * *Ví dụ:* "Keep it Simple" (KISS), "Don't Repeat Yourself" (DRY), hay "Fail Fast"?

## Phần 5: Kết Quả & Sự Chuyển Hóa (Success & Transformation)

*Minh chứng bằng con số và trạng thái mới.*

12. **"Hãy cho tôi những con số biết nói (Metrics) chứng minh sự thành công về mặt kỹ thuật."**
    * *Ví dụ:* Giảm load time từ 3s xuống 0.5s? Chịu tải 100k CCU? Tiết kiệm 40% phí gas?
13. **"Nếu nhìn vào bản thiết kế High-Level này, đâu là điểm anh/chị tự hào nhất? Đâu là điểm 'nghệ thuật' nhất trong đống code đó?"**

---

## 💡 Hướng dẫn cho Writer: Cách "Bóc Tách" Insight

Khi nhận được câu trả lời, hãy dùng công thức **"Problem - Consideration - Solution"**:

* **Problem:** Cần lưu trữ lịch sử giao dịch vĩnh viễn nhưng chi phí on-chain quá đắt.
* **Consideration:** Phải cân nhắc giữa phi tập trung hoàn toàn (đắt) và lưu trữ tập trung (rẻ nhưng kém tin cậy).
* **Solution (Architectural Decision):** Dùng kiến trúc Hybrid - Lưu hash lên Blockchain (ERC standard) để xác thực, còn dữ liệu chi tiết lưu IPFS/Off-chain. -> *Đây là tech insight đắt giá.*
