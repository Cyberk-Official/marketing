# Vì Sao Kịch Bản Test Thông Thường Vô Dụng Khi Build AI Agent? (Bài Học Từ Dự Án Skin Agent)

![Cover](./thumbnail.svg)

Làm phần mềm truyền thống vốn dĩ rất thong thả. Đầu vào 1 thì máy chắc chắn nhả ra 1. QA team có thể kê cao gối ngủ nếu bộ kiểm thử (test suite) nhuộm một màu xanh "Pass". Nhưng nếu bạn là một CTO, Tech Lead hay Founder đang vác đội ngũ nhảy vào tích hợp LLM để build AI Agent, thì chào mừng bạn đến với vùng đất của sự bất định. 

Mọi rắc rối bắt đầu bằng một bài toán rất thật mà team Cyberk vừa nếm mùi: Dự án "Skin Agent".

## Canh Bạc Mang Tên "Kiểm Thử Hộp Đen"

Khách hàng giao cho chúng tôi một hệ thống tư vấn da liễu với kho 160.000 sản phẩm và hàng nghìn thành phần hóa học chéo ngoe. Câu hỏi sinh tử treo lơ lửng trên đầu cả team lúc đó là: *Làm thế nào để cam đoan 100% con AI này không "vui tính" kê sai một tuýp kem chứa Retinol cho một bà bầu?*

Mình nhớ cái đợt đầu nhảy vào làm, cả đội QA ngồi cặm cụi gõ tay hàng trăm test case suốt nửa ngày trời. Đóng vai đủ loại user, nhập đủ kiểu câu hỏi éo le để xem AI trả lời có xịt không. Đến xế chiều, bảng test xanh mượt, mọi kèo tư vấn đều chuẩn xác. Test pass. Ai nấy thở phào tắt máy đi về.

Thế nhưng sáng hôm sau, team Dev lẳng lặng đổi sang một Model giá mềm hơn một chút để tối ưu phần cost chạy thật, tiện tay mông má lại vài dòng System Prompt trước giờ deploy. Và rồi... bùm. Toàn bộ kịch bản test hôm qua nổ tung. Bảng report đỏ lòm. Con AI ngoan ngoãn chiều qua bỗng dưng quay ngoắt 180 độ. Nó lôi một hãng kem lạ hoắc ra tư vấn, chém gió ra những đường link bài viết không hề tồn tại trên đời (Hallucination). Thậm chí, khi mình thử vào đóng vai user cố tình "vặn vẹo" vài câu, nó sẵn lòng nhả luôn cả luồng quy trình nội bộ một cách ngây ngô.

Cả team lại phải chạy vật vã thêm một ngày nữa để vá lỗi. Nhưng vá chỗ này, nó lại lủng chỗ khác. Nhất là khi ghép nhiều con Agent lại với nhau (Multi-Agent). Ông Agent A nhả ra một dữ liệu rác, ông Agent B vô tư nuốt trọn đoạn rác đó làm input tiếp theo. Một cơn bão domino tẩu hỏa nhập ma nổ ra, và cả đội QA ngồi nhìn nhau không biết phải túm cổ ông AI nào ra mà mắng.

Lúc ấy, mình mới thấm thía cái cảm giác bất lực: chạy theo sau đuôi AI để bắt nó học thuộc bài là một việc làm quá sức vô nghĩa. Lấy thước đo đúng/sai nhị phân của phần cứng ngắc để ép lên một thực thể mang tư duy ngôn ngữ vô định, thì người ôm phần thua chắc chắn là mình.

## Thoát Khỏi Ma Trận: Xây Dựng "Metric System"

Cyberk nhận ra rằng, chúng ta không thể nào bắt một cỗ máy ngôn ngữ phải học thuộc lòng kiến thức y khoa chuyên sâu rồi tự vận hành vô tội vạ. Tương lai của hệ thống phụ thuộc vào việc xây dựng một đường biên tuyệt đối. Đã đến lúc phải tước đi quyền "suy luận tự do" của hộp đen AI.

Thay vì test đầu ra của AI, chúng tôi lật ngược bàn cờ: **Xây dựng một Hệ thống Tư duy lõi (Metric System).**

Đây là một tầng backend độc lập, lạnh lùng, vận hành bằng logic toán học và dữ liệu y khoa cực đoan. Trong hệ thống này, các luật cấm được đóng đinh (Ví dụ: `Thành phần X + Có thai = Phủ quyết`). Con AI Agent lanh lợi kia giờ đây bị giáng chức, nó tuyệt đối không được phép tự biên tự diễn kết luận y khoa nữa. Nhiệm vụ duy nhất của nó là làm một lớp vỏ bọc ngôn ngữ (UX Layer), nhận data trả ra từ Metric System, rồi dùng sự mượt mà của LLM để chuyển ngữ thành một lời khuyên tâm giao, dễ nghe cho User.

Khoảnh khắc đó, bài toán kiểm thử bỗng bẻ lái gọn gàng. Thay vì mòn mỏi dò tìm xem bề mặt AI chat với khách có đúng ngữ pháp y khoa hay không, đội QA quay xe tập trung toàn lực viết **Automation Test để đập liên tục vào hệ thống Metric lõi**. Chỉ cần cấu trúc Metric gõ búa trả đúng kết quả logic tuyệt đối cho toàn bộ 160.000 sản phẩm mỹ phẩm, con AI bề mặt sẽ không bao giờ có cơ hội kê đơn sai lệch vớ vẩn.

![Kiểm thử Hệ thống AI và Lớp Vỏ UX](./image-1.webp)

## Agent-in-the-loop: Lấy "Độc" Trị "Độc"

Cốt lõi Logic đã được Metric System bảo đảm. Vậy còn những rủi ro ở bề mặt giao tiếp? Làm sao để cấm Agent lan man nói bậy sang các nội dung ngoài lề lúc hầu chuyện với khách? Lời giải nằm ở chiêu bài: **Dùng chính AI để làm giám thị.**

Thay vì hao tổn sức người review từng đoạn log tẻ nhạt để xem AI có "ảo giác" hay đi chệch ranh giới không, chúng tôi gắn các tiêu chí thiết yếu lên một nền tảng giám sát hệ thống (như Langfuse). Cùng lúc, dựng lên một **Evaluator Agent** độc lập.

Cứ mỗi thao tác Skin Agent (Product Agent) phục vụ khách hàng, ông "giám khảo" Evaluator Agent sẽ ở phía sau cánh gà âm thầm chạy evaluate (đánh giá). Nó lướt log Langfuse để bắt lỗi ảo giác, đánh giá sự an toàn ngôn từ, và chấm điểm chéo cho chính đồng nghiệp AI của mình. Gọng kìm kiểm tra nội chéo này giúp team cắt bỏ 80% gánh nặng review thủ công, sẵn sàng scale lượng request lên cực lớn mà đội QA vẫn thảnh thơi nhâm nhi ly cà phê.

## Nhìn Lại Từ Những "Vết Sẹo"

Qua những ngày chạy KPI vật vã rã rời đó, mình tự thấm chặng đường build AI-first chưa bao giờ chỉ đơn giản là gọi xong vài cái API rồi vỗ tay ăn mừng. Đằng sau một con trợ lý ảo mượt mà, biết dừng đúng lúc thay vì mù quáng chiều theo mọi yêu cầu ngớ ngẩn của user, là những cuộc giằng co kiến trúc toát mồ hôi hột của cả đội ngũ kỹ sư.

Tối ưu chi phí Model là bài toán kinh tế hiển nhiên team nào cũng sẽ đụng phải, nhưng cái giá phải trả cho một hệ thống AI rẻ đôi khi là niềm tin của khách hàng bay màu trong chớp mắt. 

Trải qua ngần ấy sứt mẻ, cả team xúm lại và ngầm hiểu một nguyên tắc với nhau: Đừng nỗ lực dạy cho AI trở thành một vị thần hoàn hảo không bao giờ nói sai. Giải pháp thực tế nhất là xây cho nó một chiếc lồng giới hạn vô hình cực kỳ khắc nghiệt (Metric System), và cắt cử một người gác đền tận tụy đứng canh (Evaluator Agent). Chỉ khi máy móc chịu gò mình trong những giới hạn đời thực đó, nó mới thật sự mang lại trải nghiệm an toàn cho con người.
