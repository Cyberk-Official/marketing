# Foundation Setup Workflow: The Genesis 🏛️

> "Know thyself, and know thy audience."

Quy trình này là bước **KHỞI ĐẦU** bắt buộc trước khi viết bất kỳ nội dung nào. Tại đây, chúng ta không viết bài (Content Writing), mà chúng ta xây dựng **Bộ khung chiến lược (Strategic Framework)** gồm: Chân dung Tác giả (Author Persona) và Chân dung Độc giả (Audience Persona).

## Phases Overview

1. [**Phase 1: Initialization**](#phase-1-initialization) - Thiết lập không gian làm việc.
2. [**Phase 2: Author DNA Extraction**](#phase-2-author-dna-extraction) - Khai thác "Linh hồn" của tác giả.
3. [**Phase 3: Audience Empathy Mapping**](#phase-3-audience-empathy-mapping) - Thấu cảm "Nỗi đau" của độc giả.
4. [**Phase 4: Consistency Check**](#phase-4-consistency-check) - Kiểm soát chất lượng hệ thống.
5. [**Phase 5: Crystallization**](#phase-5-crystallization) - Đóng gói và lưu trữ.

---

### Phase 1: Initialization

**Mục tiêu:** Chuẩn bị môi trường làm việc sạch sẽ và có cấu trúc.

**Tham chiếu:** Sử dụng quy trình gốc tại `workflows/commons/project-init-workflow.md` nhưng áp dụng cho ngữ cảnh Personal Brand.

**Các bước thực hiện:**

1. **Xác định Tên Mã (Code Name):** Đặt tên cho Persona (ví dụ: `ceo-tech-visionary`, `cto-pragmatic`).
2. **Khởi tạo Thư mục:**
    - Tạo thư mục lưu trữ profile trong `workflows/personas/[code-name]/`.
    - Đảm bảo các file cấu hình (`memory.md`) đã sẵn sàng.

---

### Phase 2: Author DNA Extraction (Socratic Interrogation)

**Mục tiêu:** Xây dựng "Author Persona" - Phiên bản lãnh đạo lý tưởng mà bạn muốn thể hiện.

**Template sử dụng:** `workflows/docs/personas/author_questionnaire.md`

**Các bước thực hiện:**

1. **Phỏng vấn sâu (Deep Interview):**
    - AI đóng vai trò người phỏng vấn (Interviewer).
    - Yêu cầu người dùng trả lời từng câu hỏi trong `author_questionnaire.md`.
    - **Nguyên tắc Socratic:** Nếu câu trả lời hời hợt hoặc thiếu thông tin, AI **BẮT BUỘC** phải hỏi lại (Probing questions) để làm rõ động cơ và quan điểm sâu xa.
    - *Ví dụ:* Nếu User nói "Tôi muốn làm Thought Leader", AI phải hỏi: "Leader cho ai? Về mảng nào? Bạn muốn họ nể sợ hay yêu mến bạn?".
2. **Tổng hợp (Synthesis):**
    - Tổng hợp các câu trả lời thành một file `author_profile.md` hoàn chỉnh.

---

### Phase 3: Audience Empathy Mapping

**Mục tiêu:** Xác định chính xác ai là người đọc và họ đang cần gì (Jobs To Be Done).

**Template sử dụng:** `workflows/docs/personas/persona_template.md`

**Các bước thực hiện:**

1. **Xác định Đối tượng mục tiêu:**
    - Ai là người sẽ đọc bài viết này? (The Builder, The Executive, etc.).
2. **Điền Empathy Map:**
    - Sử dụng template để khai thác: Họ thấy gì? Họ nghe gì? Họ sợ gì? Họ muốn gì?
    - **Yêu cầu:** Không chấp nhận các mô tả chung chung (như "Nam, 25-35 tuổi"). Phải mô tả được tâm lý hành vi (Psychographics).
3. **Lưu trữ:**
    - Tạo file `audience_profile.md` tương ứng.

---

### Phase 4: Consistency Check (The Law)

**Mục tiêu:** Đảm bảo các file vừa tạo tuân thủ quy tắc hệ thống.

**Tham chiếu:** `.cursor/consistency-rules.mdc`

**Các bước thực hiện:**

1. **Kiểm tra Quy ước Đặt tên (Naming Convention):**
    - Các file có viết thường và dùng gạch nối không? (e.g., `author-profile.md` thay vì `AuthorProfile.md`).
2. **Kiểm tra Cấu trúc (Structure):**
    - Các file markdown có đúng header, đúng định dạng không?
3. **Kiểm tra Ngôn ngữ (Language):**
    - Các thuật ngữ chuyên ngành (Technical Terms) có được giữ nguyên tiếng Anh không?

---

### Phase 5: Crystallization (Publishing)

**Mục tiêu:** Lưu trữ hồ sơ đã hoàn thiện để Agent viết bài (Writing Agent) sử dụng sau này.

**Tham chiếu:** `workflows/commons/publishing-workflow.md`

**Các bước thực hiện:**

1. **Final Review:** Đọc lại một lần nữa để đảm bảo tính logic giữa Author và Audience (Author này có hấp dẫn Audience này không?).
2. **Commit:**
    - Lưu chính thức các file vào thư mục `workflows/personas/`.
    - (Tùy chọn) Tạo bản PDF tóm tắt hồ sơ năng lực (Brand Profile) nếu cần gửi cho bên thứ 3.
