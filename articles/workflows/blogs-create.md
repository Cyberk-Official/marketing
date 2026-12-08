# Workflow: Viết Blog Đơn Giản, Gần Gũi & Hiệu Quả ✍️

> "Kiến trúc tốt là kiến trúc đơn giản. Bài viết tốt là bài viết đọc xong hiểu ngay, áp dụng được liền."

Quy trình này hướng dẫn cách mình (Anderson/Cyberk) viết blog. Mục tiêu là đóng gói những kiến thức kỹ thuật phức tạp thành các bài viết dễ tiếp thu cho anh em Tech Founder, CTO, và Web3 Builder. Không sáo rỗng, không màu mè, đi thẳng vào vấn đề.

Để quy trình viết thật sự tinh gọn và hiệu quả, mỗi bài blog sẽ nằm trong một thư mục riêng biệt với **cấu trúc 3 thành phần cốt lõi**, lấy cảm hứng từ nguyên tắc "chia để trị" trong thiết kế hệ thống (System Design).

---

## Khung Cấu Trúc Bắt Buộc (The Blueprint)

Mỗi khi bắt tay vào sản xuất một bài viết mới, hãy tạo một thư mục riêng (ví dụ: `bai-viet-moi/`) và chuẩn bị đúng 3 mảnh ghép này:

### 1. `core-knowledge` (hoặc `core-knowledge.md`) - Vùng Chứa Dữ Liệu

**Mục tiêu:** Nơi tập hợp mọi nguyên liệu thô, thông tin tham chiếu, code snippet, link tài liệu hoặc system doc liên quan.

- **Tại sao cần?** Bộ não của mình dùng để xử lý luồng ý tưởng, không phải để nhớ thông tin vặt. Giống như một database, cần gì thì query.
- **Hành động:** Ném tất cả số liệu, context, problem statement, meeting note... vào đây. Không cần format đẹp, miễn là đủ thông tin làm bằng chứng tham chiếu.

### 2. `outline.md` - Giàn Giáo Xây Dựng

**Mục tiêu:** Lên dàn ý triển khai ý tưởng, viết bằng tiếng Việt.

- **Tại sao cần?** Giúp mình tự review mạch logic trước khi viết cụ thể. Đừng code khi chưa có blueprint, đừng viết khi chưa gạch đầu dòng.
- **Yêu cầu:**
  - Vạch rõ các ý chính sẽ đi qua: Bài toán thực tế là gì -> Điểm nghẽn ở đâu -> Giải pháp / Trade-off ra sao.
  - Sắp xếp logic sao cho trôi chảy, xem lại một mạch các ý chính trước khi chuyển sang bước đắp thịt.
  - **Metadata (Bắt buộc dùng Tiếng Anh):** Chú ý! Các thông tin này sẽ dùng để render ảnh Thumbnail, nên 100% phải dùng tiếng Anh.
    1. **Tags:** (ví dụ: `AI Agents, QA`).
    2. **Headline:** (ví dụ: `The AI Testing Trap`).
    3. **Title:** (ví dụ: `Why Traditional Tests Fail on AI Agents`).
    4. **Ảnh background:** (link dẫn đến folder / file ảnh được sử dụng làm cover).

### 3. `article-vn.md` & `article-en.md` - Thành Phẩm Cuối Cùng

**Mục tiêu:** Cặp bài viết hoàn chỉnh (Việt - Anh), focus vào cô đọng nội dung để đọc xong trong 3 - 5 phút.

- **Tại sao cần?** Đối tượng độc giả chính là các CTO, Dev Leader. Họ đang gặp áp lực, đau đầu với hệ thống của họ, họ rất bận. Họ cần 1 "insight" sài được liền, chứ không rảnh để đọc lan man.
- **Yêu cầu khi viết:**
  - **Nhập vai:** Đọc và thấm nhuần `anderson/personas/author_profile.md` (giọng điệu của Anderson/Cyberk) và `anderson/personas/audience_profile.md` (chân dung vị Web3 CTO).
  - **Giọng điệu (Tone & Voice):** Xưng "mình", xưng "anh em". Trầm tĩnh, chân thành. Lời người thợ lành nghề kể kinh nghiệm thực chiến cho người thợ khác. Không hô hào.
  - **Súc tích:** Dùng câu ngắn, dứt khoát. Đi thẳng vào vấn đề, bỏ các từ sáo rỗng.
  - **Giá trị:** Trả lời triệt để góc nhìn trade-off (được gì mất gì) để CTO có the blueprint áp dụng. Nếu là dạng triết lý thì viết suy tư nhẹ nhàng.

---

## 🚀 Các Bước Thực Thi (Action Plan)

**Bước 1: Khai thác nguyên liệu (Data Dumping)**

- Xác định chủ đề.
- Tạo thư mục mang tên bài viết.
- Tạo file/thư mục `core-knowledge` và đổ file hệ thống, bug log, thông tin học hỏi vào. Trút bỏ mọi gánh nặng ghi nhớ.

**Bước 2: Chốt dàn ý (Structural Outline)**

- Từ mớ nguyên liệu thô kia, chắt lọc mạch logic thẳng tiến để ráp vào `outline.md`.
- Sườn bài chuẩn: (1) Nêu cái đau/gãy -> (2) Tại sao nó gãy -> (3) Góc nhìn kĩ sư / Kiến trúc -> (4) Kết bài/Rút kinh nghiệm.

**Bước 3: Đắp da thịt bản Việt (Drafting VN - `article-vn.md`)**

- Bật mindset của `author_profile` và `audience_profile` lên.
- Trình bày theo lối kể chuyện thực tế. Hào phóng chia sẻ case study, không dạy đời.
- Xưng "mình" tự nhiên, dùng văn phong thợ lành nghề nói với thợ khác. Tránh các từ ngữ sáo rỗng.

**Bước 4: Dịch sang Tiếng Anh (English Translation - `article-en.md`)**

- Dịch nội dung từ Việt sang Anh với kim chỉ nam: đơn giản, dễ đọc, dễ hiểu.
- ⚠️ Không khoa trương, không nặng nề văn vẻ, không lạm dụng biệt ngữ (jargons) phức tạp. Người bận rộn cần nắm "the blueprint" ngay lập tức.

**Bước 5: Tạo Thumbnail (Cover Image Generation)**

- Tại script gốc của web (ví dụ `cyberk-io-static/skills/blog-generate/create-blog-cover.js`), tiến hành chạy sinh ảnh.
- Lúc này, luồng sẽ móc cụm **Metadata tiếng Anh** (Tags, Headline, Title) đã chốt ở `outline.md` và bắn ra file SVG ngay lập tức.
- ⚠️ **Lưu ý Cốt Lõi:** Ảnh cover được chèn trực tiếp trong nội dung các file `article-vn.md` hay `article-en.md`... BẮT BUỘC phải là **ảnh đã được build** (hiện tại là file Thumbnail SVG). Tuyệt đối không dùng ảnh gốc (file JPG/PNG/WebP gốc chưa chứa metadata text) để chèn vào bài.
**Bước 6: Cắt tỉa & Kết thúc luồng (Refinement)**

- Đọc lại cặp file bài viết một lượt. Chẻ nhỏ những câu lê thê. Lược bỏ từ dư thừa.
- 🛑 **LƯU Ý QUAN TRỌNG:** Tới đây tiến trình hoàn tất. TUYỆT ĐỐI **KHÔNG** thực thi các task publish bài thành HTML để đẩy lên web trong cụm workflow này. Quá trình xuất bản HTML là một workflow khác hoàn toàn.
