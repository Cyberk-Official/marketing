# Template: Implementation Anatomy (Giải Phẫu Quy Trình Thực Thi)

**Đối tượng:** CTO, Tech Lead, Product Manager.
**Mục tiêu:** Giúp lãnh đạo hình dung rõ lộ trình kỹ thuật để quản lý, ước lượng nguồn lực và giảm thiểu rủi ro. Không dạy gõ code từng dòng.

---

## 1. Tầm Nhìn & Kết Quả (The Vision)

*Explain: Thiết lập kỳ vọng và mục đích kinh doanh của việc thực thi kỹ thuật này.*
*Instruction: Mô tả trạng thái thành công (Success State) rõ ràng. Tại sao chúng ta lại tốn công sức làm việc này?*

*   **The Strategic Why:**
    *   *Bad Example: "Hôm nay chúng ta sẽ học cách dùng Hardhat." (Tư duy công cụ).*
    *   *Good Example: "Việc tự xây dựng Marketplace thay vì dùng OpenSea giúp chúng ta kiểm soát 100% phí giao dịch và sở hữu dữ liệu người dùng." (Tư duy kinh doanh).*

*   **The End State:**
    *   *Good Example: "Kết quả: Một hệ thống phi tập trung chịu tải 10k CCU, phí gas < $0.01/giao dịch."*

## 2. Yêu Cầu Nguồn Lực (Resource Requirements)

*Explain: Giúp người quản lý chuẩn bị "cơm áo gạo tiền" trước khi ra trận.*
*Instruction: Liệt kê con người, thời gian và ngân sách. Đừng liệt kê thư viện phần mềm.*

*   **Ước lượng:**
    *   *Bad Example: "Cần Node.js v14, React v18."*
    *   *Good Example: "Nhân sự: 1 Senior Blockchain Dev ($5k/tháng), 1 Frontend ($3k/tháng). Thời gian: 4 tuần MVP."*

## 3. Bản Đồ Thực Thi (The Execution Roadmap)

*Explain: Cái nhìn tổng quan từ trực thăng (Helicopter View).*
*Instruction: Vẽ ra 3-5 giai đoạn lớn của dự án.*

*   *Good Example: "Phase 1: Smart Contract Logic (Week 1-2) -> Phase 2: Indexing & API (Week 3) -> Phase 3: Frontend & Integration (Week 4)."*

## 4. Giải Phẫu Chi Tiết (Deep Dive into Milestones)

### Milestone [X]: [Tên Giai Đoạn]

*Explain: Đi sâu vào từng giai đoạn nhưng vẫn giữ tư duy quản lý.*
*Instruction: Với mỗi giai đoạn, hãy tập trung vào Logic nghiệp vụ và Rủi ro, không sa đà vào cú pháp code.*

*   **Logic Cốt Lõi (Business Logic):**
    *   *Bad Example: (Dán 50 dòng code Solidity).*
    *   *Good Example: "Hàm `mint()` sử dụng Merkle Tree để whitelist nhằm tiết kiệm gas. (Xem đoạn code minh họa bên dưới về cách verify Merkle Proof)."*

*   **Nút Thắt Chiến Lược (Strategic Bottleneck):**
    *   *Explain: Những chỗ dễ "chết" nhất.*
    *   *Good Example: "Lưu ý: Việc generate Merkle Root phải được thực hiện off-chain cẩn thận. Nếu lộ danh sách gốc, whitelist sẽ vô nghĩa."*

*   **Câu hỏi kiểm tra (Manager's Checklist):**
    *   *Explain: Những câu hỏi để Sếp hỏi nhân viên nhằm kiểm tra tiến độ/chất lượng.*
    *   *Good Example: "Dev đã test trường hợp user cố tình mint vượt quá số lượng cho phép chưa?"*

## 5. Hệ Quả Vận Hành (Operational Implications)

*Explain: Những chi phí và công sức ẩn sau khi hệ thống đã chạy (Go-live).*
*Instruction: Đề cập đến bảo trì, giám sát và chi phí định kỳ.*

*   *Good Example: "Hệ thống Indexing The Graph tốn khoảng $200/tháng phí query. Cần người trực page mỗi khi có đợt drop lớn."*

## 6. Lời Kết & Cảm Hứng (Conclusion)

*Explain: Khép lại bài viết bằng một lời động viên hoặc thách thức.*
*Instruction: Nhắc nhở về giá trị lâu dài của việc xây dựng hệ thống bài bản.*

*   *Good Example: "Xây dựng marketplace riêng là con đường chông gai, nhưng nó biến bạn từ 'người thuê nhà' trên OpenSea thành 'chủ đất' thực sự trong Metaverse."*
