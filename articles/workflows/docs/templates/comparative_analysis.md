# Template: Strategic Comparative Analysis (Phân Tích Chiến Lược So Sánh)

**Đối tượng:** CTO, VP of Engineering, Lead Architect.
**Mục tiêu:** Cung cấp khung tư duy ra quyết định (Decision Framework) dựa trên sự đánh đổi (Trade-offs).

---

## 1. Bối Cảnh & Vấn Đề (Context & The Dilemma)

*Explain: Đặt vấn đề tại sao sự lựa chọn này lại khó khăn và quan trọng.*
*Instruction: Nêu bật sự căng thẳng (Tension) giữa các lựa chọn.*

*   **The Dilemma:**
    *   *Bad Example: "Nên dùng React hay Vue?" (Câu hỏi sở thích).*
    *   *Good Example: "Cuộc chiến giữa ERC-721 (Chuẩn mực) và ERC-1155 (Hiệu suất) quyết định liệu dự án GameFi của bạn sẽ đốt $10k hay $100k tiền gas mỗi tháng."*

## 2. Hệ Quy Chiếu Đánh Giá (Evaluation Criteria)

*Explain: Xác định "luật chơi". Chúng ta so sánh dựa trên tiêu chí nào?*
*Instruction: Chọn 3-4 tiêu chí quan trọng nhất với Business (Tiền, Thời gian, Rủi ro).*

*   **Criteria Examples:**
    *   *Good Example: "1. TCO (Chi phí vận hành). 2. Hệ sinh thái Tooling. 3. Khả năng tương thích với OpenSea."*

## 3. Phân Tích Các Ứng Viên (The Contenders)

*Explain: Giới thiệu từng đối thủ một cách công bằng nhưng sắc sảo.*
*Instruction: Dùng cấu trúc: Triết lý -> Điểm mạnh -> Điểm yếu chết người -> Use case phù hợp.*

*   **Phân tích:**
    *   *Bad Example: "ERC-721 là chuẩn cũ. ERC-1155 là chuẩn mới."*
    *   *Good Example: "ERC-721 tối ưu cho tính 'Độc nhất' (Uniqueness), phù hợp với tranh nghệ thuật giá trị cao. Nhưng nó cực kỳ lãng phí khi mint số lượng lớn (Batch minting)."*

## 4. Bảng So Sánh Chiến Lược (Strategic Comparison Matrix)

*Explain: Hình ảnh hóa dữ liệu để dễ so sánh.*
*Instruction: Tạo bảng hoặc biểu đồ. Thêm phần 'Sự thật ngầm hiểu' (The Insight) mà bảng số liệu không nói lên được.*

*   **The Insight:**
    *   *Good Example: "Dù ERC-1155 rẻ hơn về gas, nhưng một số ví cũ vẫn chưa hiển thị ảnh đại diện của nó đẹp bằng ERC-721. Đây là điểm trừ về UX."*

## 5. Tổng Hợp & Khuyến Nghị (The Verdict)

*Explain: Đừng ba phải. Hãy đưa ra hướng dẫn cụ thể cho từng ngữ cảnh.*
*Instruction: Dùng cấu trúc 'If This, Then That'.*

*   **The Decision Matrix:**
    *   *Good Example: "Chọn ERC-721 nếu bạn bán 10 bức tranh giá $10k/bức. Chọn ERC-1155 nếu bạn bán 10,000 vật phẩm game giá $5/món."*

## 6. Lời Kết (Inspiration)

*Explain: Nhắc nhở người đọc rằng công nghệ chỉ là phương tiện.*
*Instruction: Khích lệ họ tự tin vào quyết định của mình dựa trên dữ liệu.*

*   *Good Example: "Không có 'công nghệ tốt nhất', chỉ có 'công nghệ phù hợp nhất'. Quyết định thông minh hôm nay sẽ tiết kiệm cho bạn hàng ngàn giờ nợ kỹ thuật (Technical Debt) ngày mai."*
