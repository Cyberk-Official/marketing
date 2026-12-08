# Metadata

- **Tags**: AI Agents, Onboarding, Knowledge Transfer, Socratic Method
- **Headline**: Teach-Me
- **Title**: AI Giúp Chúng Tôi Rút Ngắn Thời Gian Hiểu Dự Án Như Thế Nào?
- **Cover Image**: ./cover.png

---

# Dàn Ý

## 1. Phương pháp Socratic — dạy bằng cách hỏi, không phải bằng cách giảng

- Socrates không giảng bài — ông đặt câu hỏi liên tục cho đến khi người học tự phát hiện lỗ hổng của mình.
- Khi bị hỏi, người học buộc phải xử lý thông tin chủ động — khác hoàn toàn với đọc tài liệu rồi gật gù.
- Phương pháp này phát hiện chính xác điểm mù, chỉ dạy phần chưa biết, bỏ qua phần đã hiểu — nhưng cần 1:1 nên không scale được.
- AI giải quyết giới hạn đó: thực hiện Socratic 24/7, với mọi lập trình viên, ở mọi dự án.

## 2. Teach-Me — skill AI nội bộ áp dụng phương pháp Socratic cho onboarding

- Giới thiệu teach-me: một skill trong hệ thống AI nội bộ, chuyên onboard dev bằng Socratic. Chủ động hỏi để tìm blind spot, dạy đúng chỗ hổng.
- Chuyển tiếp tự nhiên từ lý thuyết Socrates sang thứ chúng tôi thực sự build.

## 3. Socratic Loop — quy trình tìm điểm mù và dạy đúng chỗ hổng

- **Bước 1 — Cung cấp tài liệu:** AI phân tích codebase, tổng hợp kiến trúc, module, luồng nghiệp vụ thành tài liệu có cấu trúc. Dev đọc trước để nắm bức tranh tổng quan.
- **Bước 2 — Hỏi đáp Socratic:** AI đặt câu hỏi cụ thể, dev phải giải thích bằng lời mình. Câu trả lời bộc lộ chính xác phần nào hiểu đúng, phần nào hiểu sai, phần nào chưa biết.
- **Bước 3 — Dạy đúng chỗ hổng:** AI chỉ giải thích phần dev đang thiếu, không lặp lại phần đã biết. Dev học 20% chưa biết thay vì đọc lại 100%.
- Vòng lặp liên tục: hỏi → phát hiện gap → dạy gap → hỏi lại → đạt ngưỡng → chuyển module tiếp.
- AI dạy từ module quan trọng nhất đến ít quan trọng — dev contribute sớm mà không cần hiểu toàn bộ hệ thống trước.

## 3. Báo cáo minh bạch — manager thấy dev kẹt ở đâu, hỗ trợ đúng lúc

- Toàn bộ quá trình onboarding được lưu trữ: câu hỏi, câu trả lời, phần pass, phần cần học lại.
- Báo cáo chủ động cho quản lý: dev A hiểu 80% module X nhưng chỉ 30% module Y — manager biết chính xác cần hỗ trợ gì.
- Dev biết mình đang ở đâu, manager ra quyết định dựa trên dữ liệu — không ai phải đoán.

## 5. Kết quả

- Onboard member mới vào công ty: từ 1 tháng xuống 2 tuần.
- Onboard vào dự án cụ thể: từ 5 ngày xuống 1 ngày.
- Knowledge reports dashboard: quản lý thấy member hiểu gì, kẹt ở đâu, hỗ trợ kịp thời.
- Bài toán "dự án cũ không ai hiểu": quản lý tự chạy teach-me để onboard hoặc kiểm tra lại hệ thống mà không phụ thuộc senior hay nhân sự cũ đã rời công ty.

## 6. Kết luận

- Onboarding nhanh vì AI loại bỏ phần lãng phí lớn nhất: dạy lại thứ đã biết, bỏ qua thứ chưa biết.
- Thời gian từ "ngày đầu tiên" đến "commit có giá trị đầu tiên" rút ngắn đáng kể.

---

## Ghi chú cho bản thảo

- **Tone:** Architect-to-Architect — thực tế, không hype.
- **Target:** ~1200–1500 từ.
- **Nguồn:** Asimov Approach — Appendix 4: Socratic Transfer.
