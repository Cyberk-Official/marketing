# Vì Sao Các Kịch Bản Test Thông Thường Trở Nên Vô Dụng Khi Build AI Agent?

![Cover](./cover.webp)

Làm phần mềm truyền thống rất khỏe. Code chạy đúng logic như 1+1=2, không sửa code thì không bao giờ sợ gãy tính năng. Kịch bản test chỉ xoay quanh một trục nhị phân: Pass hoặc Fail. Nhưng sau các dự án build AI Agentic, mình và anh em team Cyberk nghiệm ra một điều: bước vào vùng đất của AI, các kịch bản kiểm thử theo tư duy truyền thống hoàn toàn "bó tay".

Đây không phải là bài học từ sách vở, mà là những "vết sẹo" thực chiến mà anh em dev/CTO Web3 nào đụng vào AI rồi thì trước sau cũng sẽ nếm mùi.

---

## Sự Bất Định Và "Tính Cách" Đảo Lộn

Ở dự án phần mềm tĩnh, thuật toán ổn định. Nhưng với AI Agent, biến số đổi từng ngày. Cùng một dòng input, cùng một ngữ cảnh, cỗ máy lại trả về những câu trả lời khác nhau ở mỗi lần vận hành.

Nỗi đau này càng thấu xương khi cả team quyết định thay đổi Model giá rẻ hơn phút chót để tối ưu chi phí, hoặc "mông má" lại vài dòng System Prompt. Kết quả? Toàn bộ "tính cách" của AI đảo chiều 180 độ. Những kịch bản vừa xanh lè hôm qua, hôm nay đỏ quạch. 

Nỗ lực kiểm thử nhân lên gấp đôi không phải vì lỗi mình code sai, mà do chúng ta phải thẩm định một thiết chế tư duy chưa hề ổn định của máy móc. Với LLM, sự bất định là bản chất, và nó biến kịch bản test tự động thành một ván bài lật ngửa.

## Hiệu Ứng Domino Từ "Ảo Giác"

Cái khốn khổ thứ hai của đội ngũ QA khi giáp lá cà với AI là chứng "ảo giác" (Hallucination). AI có khả năng "chém ró" thần sầu. Điển hình như dự án hệ thống tư vấn Marketing, AI rất tự tin thả những chiến lược hay ho kèm các đường link, lời khuyên sắc lẹm.

Nhưng ráp vào thực tế: đường link rỗng, chiến lược vi phạm quy chuẩn nền tảng. Nhắm mắt nghe nó, account của bạn sẽ bay màu trong phút mốt.

Khi thiết kế hệ thống Multi-Agent (nhiều Agent tương tác với nhau), cục diện còn rối não hơn. Agent A nhổ ra một output kèm ảo giác, Agent B nuốt vào làm input rồi sinh ra một kết quả bậy bạ gắp đôi. Hiệu ứng Domino nổ ra không kiểm soát. Lúc này, QA không đi rà từng dòng bug mà phải vuốt trán đóng vai "trọng tài" để phân xử xem ông AI nào đang làm gãy cái luồng tư duy dông dài đó.

![Quá trình định hình khung kiểm thử cho AI Agent](./image-1.webp)

Chưa kể User cực kỳ khoái chọc ngoáy hệ thống (Prompt Injection) để lừa AI xì tài liệu nội bộ (Jailbreak). Kịch bản test mà không lấp được lỗ hổng "bảo mật" ngôn từ này, hệ thống rất dễ biến thành một nết xấu trơ trẽn trả lời luôn các câu hỏi ngoài phạm vi (out-of-scope).

## Lối Thoát Khỏi Ma Trận: Từ Góc Nhìn Kiến Trúc Sư

Cách trị căn bệnh này không nằm ở việc bắt bẻ code, mà ở thay đổi tư duy kiểm thử (Mindset Shift):

**1. Vứt bỏ thước đo Pass/Fail nhị phân**
QA phải xây dựng bộ tiêu chí đánh giá (Methodology) dựa trên tính an toàn và giá trị chuyên gia. Để bới được lỗi, QA bắt buộc phải thăng cấp thành một **Domain Expert**. Dù chuyên ngành là Crypto, Marketing hay Y tế, người check phải trình độ đủ sâu để giật mình tỉnh dấc khi AI bắt đầu "bịa chuyện".

**2. Lấy "độc" trị "độc": Dùng Agent Test Agent (với Langfuse)**
Thay vì huy động đội QA dò tay từng response, giải pháp kiến trúc thực dụng là dùng chính AI để giám sát AI. Bọn mình tạo ra một Agent độc lập đóng vai "Giám khảo" (Evaluator). Kịch bản test giờ đây là các bộ prompt đánh giá chuẩn trị được tích hợp trơn tru qua nền tảng Langfuse. Cứ mỗi khi Agent sản phẩm nhả kết quả, Langfuse sẽ vứt data qua cho Agent Giám khảo tự động chấm điểm logic, rà quét "ảo giác" và bắt lỗi bảo mật. Dựng xong luồng này, team giảm được cục nợ review thủ công khổng lồ.

**3. Gắn thêm Lớp vỏ UX (The UX Layer)**
Test AI Agentic không phải là tra output đúng/sai. Nó là kiểm tra xem tính **Trải nghiệm (UX)** có mượt không. Một Agentic tốt không phải cái máy chat hỏi-đáp, mà là một cỗ máy biết tự thu thập, tự đánh giá và hoàn thành nhiệm vụ mà không cần khều khều ra lệnh. Gọt giũa lớp UX vô hình này ngốn của team rất nhiều công sức tốn kém ngầm nhưng lại tạo ra sản phẩm thật sự đắt giá.

## Tóm lại

Build AI MVP tốc độ cao theo xu hướng thị trường không có nghĩa là nhét đại cái API vào ứng dụng. Các Founder/CTO bắt buộc phải nhìn vào trade-off: Tối ưu cost của Model có thể đánh đổi bằng sự sụp đổ về tính ổn định nếu hệ thống phòng thủ QA không đủ cứng. Đầu tư vào thẩm định và tinh giản UX chính là thứ quyết định cái Agent đó là "cỗ máy ra tiền" hay "kẻ gây rắc rối".
