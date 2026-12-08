# Core Ideas — Phần 2: Cá tính, Cảm xúc và Sự trung thực

Phần 1 đã giải quyết bài toán **ghi nhớ** (Fact DB + Vector DB). Phần 2 tập trung vào **cách Agent sử dụng những ký ức đó để phản hồi đúng cá tính**.

---

## 3 yếu tố quyết định để Agent trở thành "someone"

### 1. Tính cách tĩnh (Frozen DNA)
- Agent được định hình qua 5 chỉ số cá tính: Trí tuệ, Xã hội, Tò mò, Kiên nhẫn, Dũng cảm.
- Mỗi chỉ số được phân dải (Thấp / Trung bình / Cao) và ánh xạ sang câu chỉ thị bằng ngôn ngữ tự nhiên.
- Cá tính là dữ liệu tĩnh, độc lập với mô hình (model-agnostic). Đổi model không làm đổi tính cách.
- Courage (Dũng cảm) đóng vai trò đặc biệt: cơ chế chống nịnh bợ (anti-sycophancy), có giới hạn trần để thẳng thắn nhưng không thô lỗ.

### 2. Mood & Affinity (Tâm trạng & Sự gắn kết)
- **Mood:** Trạng thái cảm xúc tạm thời, được diễn đạt bằng một câu văn tự nhiên (không phải số) để LLM cảm thụ tốt hơn.
- **Affinity:** Điểm gắn kết tích lũy dần qua tương tác chất lượng. Mở khóa mức độ thân mật (nickname, inside jokes) theo thời gian.
- Nguyên tắc: cảm xúc không bị paywall. Sự gắn kết là trải nghiệm tự nhiên, công bằng cho mọi user.

### 3. Honesty Floor (Sàn trung thực)
- Khi bộ nhớ bị lỗi / truy xuất độ tự tin thấp → Agent **thừa nhận không chắc chắn** thay vì bịa đặt.
- Nguyên tắc này nằm **dưới mọi cá tính** — không bị ảnh hưởng bởi chỉ số Intelligence hay Courage.
- Đây là cơ chế bảo vệ lòng tin lâu dài: thà mất một câu trả lời còn hơn mất sự tin tưởng.
