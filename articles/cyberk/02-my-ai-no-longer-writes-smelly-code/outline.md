# Metadata

- **Tags**: AI Agents, Architecture, Context Engineering, Planning
- **Headline**: Context Engineering
- **Title**: Dùng AI Kiểm Soát AI Bằng Sự Minh Bạch
- **Cover Image**: ./cover.png

---

# Dàn Ý — Context Engineering: Dùng AI Kiểm Soát AI Bằng Sự Minh Bạch

## 1. Mở bài: Triết lý đảo ngược

- Nhắc lại vấn đề bài trước: Tốc độ sinh code của AI vượt trần gây sụp đổ kiến trúc qua các rủi ro (Ảo giác Review, tích tụ hộp đen, rạn nứt sandbox, break-fix loop).
- Phản biện phương pháp truyền thống: Bắt con người "đọc chậm lại" hay kìm hãm máy móc là chối bỏ năng lực vốn có của AI.
- Đề xuất cốt lõi của Cyberk: Dùng AI kiểm soát chính AI thông qua minh bạch hóa. Chuyển dịch sức mạnh của AI từ "Thực thi" lên tầng "Hoạch định (Planning/Research)".

## 2. Giải Quyết Nghịch Lý Context-Length và Side-effect

- Đào sâu lại vấn đề của bài trước: Giới hạn rủi ro nhất của AI là **context-length** và điểm mù về **side-effect**. Ta không thể nhồi nhét toàn bộ source code và requirement vào chung một prompt vì sẽ gây quá tải giới hạn suy luận.
- Ý tưởng cốt lõi: Thay vì bắt AI đọc source code lặp đi lặp lại hay phải tự phỏng đoán hệ thống, ta mở ra một giai đoạn đặc biệt để rà soát. Ta cho AI đọc toàn bộ source một lượt, sau đó tư duy và đúc kết thiết lập lại bối cảnh vào một file duy nhất gọi là "Context" (Phương pháp Context Engineering).
- Kết quả: Khi bước vào khâu gõ code thực tế, ta chỉ cần nhồi file Context này cho AI đọc. Chiếc lược này tiết kiệm khổng lồ tài nguyên bộ nhớ cho AI, đồng thời bao phủ hoàn hảo gốc nhìn hệ thống để triệt tiêu các side-effect không ai lường trước.
- Tại sao chúng lại hiệu quả?
  Bởi vì chúng ta sẽ yêu cầu AI trước khi bắt đầu suy luận chúng cần phải cân nhắc đầy đủ các khía cạnh của dự án như:
  - Side effect: khi thay đổi tính năng thì những module nào bị ảnh hưởng.
  - Bảo mật, Khả năng mở rộng, Tính consistency.
  - etcs
  Sau đó chúng ta lập thành một bản mô tả hoàn chỉnh. Chúng là định dạng ưa thích của AI -> thuần text. AI dễ dàng đọc hiểu, giúp tối đa khả năng suy luận của chúng trong khi không tiêu tốn nhiều context-length.

## 3. Quá Trình Minh Bạch Hóa Các Thay Đổi

Trình bày tổ hợp AI tự động để rà soát kiến trúc qua 3 trạm kiểm định trước khi đi vào sinh code:

- **Trạm 1: Phân loại rủi ro (Complexity Triage)**
  - Quét mọi yêu cầu để chấm điểm rủi ro qua thuật toán.
  - Vô hiệu hóa tư duy tự đại kiểu: "tính năng này chỉ cần 15 phút là xong". Chắn bảo mật tối đa nếu đụng đến hạ tầng cốt lõi.
- **Trạm 2: Định vị Codebase (Discovery)**
  - AI tự động quét và tài liệu hóa cấu trúc hiện hành.
  - Kỹ sư không phải mò mẫm đọc lại luồng code cũ; ngăn chặn việc đổ thêm code mù quáng khi chưa xác định vị trí thực tại.
- **Trạm 3: Đề xuất và Lập luận (Proposal)**
  - Mạng lưới Agent tự do phản biện chéo, đối chiếu dữ liệu, Design Patterns.
  - Phơi bày toàn cảnh con đường sẽ đi thành một Bản Đề Xuất (Proposal) tường minh và dễ đọc thay vì đẻ ra code trực tiếp.

- **Tại sao quy trình này tạo ra sự khác biệt?**
  - Giăng sẵn một chốt chặn an toàn (Human Gate): Đòi hỏi lập trình viên phải kiểm tra lại định hướng và kế hoạch trước khi động vào code gốc.
  - Thay vì AI ngay lập tức chọc thẳng vào source code (trong khi lập trình viên mù mờ không đoán được nó định sửa những module nào), quy trình này vẽ ra toàn bộ lộ trình giúp kỹ sư dễ dàng bao quát và theo dõi quá trình implement.
  - Và nếu AI đi sai hướng? Không sao cả, source code hoàn toàn chưa bị tác động. Ta chỉ việc sửa lại bản Context/Proposal là xong.

## 4. Đi xa hơn

- Nguyên tắc gốc: AI rà soát và đề xuất ưu việt, nhưng quyền chốt hạ và chịu trách nhiệm vẫn phải thuộc về con người (Kỹ sư).
- Quy trình Defend (Bảo vệ): Kỹ sư phải đứng ra bảo vệ phương án của mình trước AI Oracle đóng vai trò luật sư của quỷ. Biên bản, lập luận đều được lưu làm nhật ký dự án -> Đây là đỉnh điểm minh bạch của Context Engineering.
- Nếu như trước đây chỉ có developer review code của developer, thì giờ đây ta có thể sử dụng AI để review lại kế hoạch, để chúng phản biện lẫn nhau.
- Thậm chí chúng ta có thể đưa lập trình viên tham gia vào quy trình phản biện và lập kế hoạch này, cho tới khi tất cả được thống nhất.
- Điều này giúp tăng thêm một lớp review nữa, làm cho kế hoạch và source code trở nên minh bạch. Và khi có vấn đề xảy ra ta dễ dàng review lại được toàn bộ quá trình, từ đó đưa ra phương án khắc phục dễ dàng hơn.

## 5. Kết luận & Mở hướng bài sau

- Tóm lược: Thiết kế kiến trúc và định chuẩn bằng AI trước khi làm không phải là phụ phí (overhead), mà nó là lớp áo giáp phanh hãm rủi ro.
- Dẫn dắt sang phần sau: Proposal trên giấy chỉ là phần đầu cơ sở. Bài tiếp theo sẽ đi vào "Spec-Driven - Kế hoạch hóa các thay đổi" thông qua tư duy TDD để giao thẳng cho AI thực thi triệt để mà không cần con người debug hay dò dẫm lại.
