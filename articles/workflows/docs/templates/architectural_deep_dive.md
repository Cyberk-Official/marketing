# Template: Comprehensive System Architecture (Kiến Trúc Hệ Thống Toàn Diện)

**Đối tượng:** CTO, System Architect, Senior Engineers.
**Mục tiêu:** Nhìn thấu cấu trúc tổng thể, hiểu rõ dòng chảy dữ liệu và các điểm trọng yếu.

---

## 1. Bức Tranh Lớn (The Big Picture)

*Explain: Cho người đọc thấy khu rừng trước khi nhìn thấy cây.*
*Instruction: Bắt đầu từ mục tiêu kinh doanh, sau đó map sang sơ đồ kỹ thuật tổng quan.*

*   **The High-Level View:**
    *   *Bad Example: Liệt kê danh sách các file trong project.*
    *   *Good Example: "Hệ thống gồm 3 lớp: Lớp On-chain (Bảo mật), Lớp Indexing (Xử lý dữ liệu), và Lớp Client (Giao diện người dùng). Sơ đồ dưới đây mô tả cách chúng giao tiếp."*

## 2. Các Trụ Cột Kiến Trúc (Architectural Pillars)

*Explain: Đi sâu vào từng khối chức năng lớn.*
*Instruction: Giải thích vai trò, công nghệ sử dụng và lý do tại sao chọn công nghệ đó (Design Decision).*

*   **Giải thích Quyết định:**
    *   *Bad Example: "Chúng tôi dùng The Graph."*
    *   *Good Example: "Chúng tôi chọn The Graph thay vì tự build server riêng vì tính phi tập trung và khả năng scale tự động, dù chấp nhận độ trễ 2-3 block."*

## 3. Dòng Chảy Nghiệp Vụ (Critical Data Flows)

*Explain: Hệ thống sống động nhờ dữ liệu di chuyển. Mô tả sự chuyển động này.*
*Instruction: Chọn 1 luồng quan trọng nhất (ví dụ: Mua hàng) và đi theo từng bước.*

*   **Tracing the Flow:**
    *   *Good Example: "Bước 1: User ký lệnh. Bước 2: Smart Contract kiểm tra số dư. Bước 3: Chuyển NFT & Tiền. Bước 4: Emit Event 'Sold'. Bước 5: Frontend bắt event và hiện thông báo."*

## 4. Các Yếu Tố Phi Chức Năng (Non-Functional Requirements - NFRs)

*Explain: Những thứ vô hình nhưng quyết định chất lượng hệ thống (Scalability, Security, Cost).*
*Instruction: Đặt câu hỏi 'What if' (Điều gì xảy ra nếu...).*

*   **Scenario Analysis:**
    *   *Good Example: "What if: Polygon network bị tắc nghẽn? Giải pháp: Hệ thống có cơ chế Gas Station để tự động tăng gas fee hoặc queue giao dịch."*

## 5. Đề Xuất Tech Stack (Recommended Stack)

*Explain: Gợi ý cụ thể các công cụ.*
*Instruction: Phân loại rõ ràng: Nên dùng (Proven) và Cân nhắc (Experimental).*

## 6. Lời Kết (Inspiration)

*Explain: Tôn vinh vẻ đẹp của tư duy hệ thống.*
*Instruction: Kết thúc bằng tầm nhìn về sự bền vững.*

*   *Good Example: "Một kiến trúc tốt giống như móng nhà vững chắc. Nó cho phép bạn xây thêm tầng (tính năng mới) mà không sợ sập đổ. Hãy đầu tư thời gian cho nó ngay từ đầu."*

