# AI Giúp Chúng Tôi Rút Ngắn Thời Gian Hiểu Dự Án Như Thế Nào?

Chúng tôi từng mất 3 tuần để onboard một lập trình viên senior vào dự án đang chạy. Anh ấy có kinh nghiệm, đọc tài liệu nghiêm túc, hỏi đúng câu hỏi. Nhưng đến ngày thứ 15, khi cần sửa một luồng thanh toán, anh ấy vẫn phải gọi người cũ hỏi "cái service này gọi từ đâu?". Không phải vì tài liệu thiếu. Tài liệu đầy đủ, architecture docs, wiki, README, thậm chí cả video recording từ đợt bàn giao trước. Nhưng ai cũng biết chuyện gì xảy ra với mấy thứ đó: người ta lướt qua, gật gù, rồi khi đụng vào logic thật thì vẫn mù mờ.

Đây không phải vấn đề riêng của team chúng tôi. Đưa tài liệu cho người ta đọc là chuyển giao thụ động, và chuyển giao thụ động thì hiệu quả rất thấp. "Đọc" không bằng "hiểu", "hiểu" không bằng "tự giải thích được". Ai từng training người mới đều biết điều này.

Chúng tôi thử một cách khác.

---

## Socrates không giảng bài, ông hỏi

Hơn 2.400 năm trước, triết gia Socrates có một phương pháp dạy rất đặc biệt: ông không bao giờ giảng. Ông chỉ hỏi. Liên tục, có chủ đích, cho đến khi người đối diện tự nhận ra mình đang sai ở đâu.

Nguyên lý đơn giản: khi bị hỏi, bạn buộc phải nghĩ. Bạn không giả vờ hiểu được nếu phải giải thích lại bằng lời mình. Cái khoảnh khắc bạn ngập ngừng, trả lời sai, hoặc nói "em chưa rõ phần này" thì điểm mù đã lộ ra. Và lúc đó việc học thật sự mới bắt đầu, vì người dạy biết chính xác cần dạy gì.

Phương pháp này hiệu quả nhưng có một giới hạn rất thực tế: cần một người đủ hiểu biết ngồi 1:1 với từng người. Scale tới 5 người đã khó, 50 người thì không ai đủ thời gian. Cho đến khi chúng tôi nhận ra AI hoàn toàn có thể làm việc này, và nó không bao giờ mệt.

---

## Teach-Me

Vì vậy chúng tôi xây dựng teach-me, một skill trong hệ thống AI nội bộ, chuyên làm một việc: onboard lập trình viên vào dự án bằng phương pháp Socratic. Thay vì đưa tài liệu rồi hy vọng người ta tự đọc hiểu, teach-me chủ động hỏi để tìm ra dev chưa biết gì, rồi dạy đúng chỗ đó.

Quy trình bắt đầu từ việc teach-me phân tích codebase rồi tổng hợp lại: kiến trúc tổng quan, các module chính, luồng nghiệp vụ. Dev đọc trước để có bức tranh toàn cảnh. Phần này chỉ là chuẩn bị.

Phần quan trọng là sau đó. AI bắt đầu hỏi.

Không phải hỏi "hiểu chưa?" kiểu cho có. Nó hỏi cụ thể: *"Module authentication xử lý token refresh ra sao khi session hết hạn?"* hoặc *"Nếu payment service không phản hồi trong 30 giây, hệ thống xử lý thế nào?"*

Dev phải trả lời bằng lời mình. Qua câu trả lời đó, phần nào hiểu đúng, phần nào hiểu sai, phần nào hoàn toàn chưa biết, tất cả đều lộ ra. Không ai cần đoán, vì chính dev đã tự bộc lộ qua cách họ diễn đạt.

Khi phát hiện blind spot, AI không quay lại giảng từ đầu. Nó chỉ giải thích đúng phần đang thiếu, rồi hỏi lại để xác nhận. Một người đã quen với hệ thống tương tự có thể chỉ cần học 20% nội dung mới, phần còn lại AI xác nhận rồi bỏ qua. Vòng lặp cứ thế: hỏi, tìm gap, dạy gap, hỏi lại, cho đến khi đạt ngưỡng rồi chuyển sang module tiếp theo.

Và AI không dạy theo thứ tự A-Z của tài liệu. Nó bắt đầu từ phần quan trọng nhất, critical path trước, edge case sau. Kiểu truyền thống thì dev mất 4-6 tuần đọc từ đầu đến cuối mà vẫn không rõ phần nào cần ưu tiên. Với cách này, tuần đầu tiên họ đã nắm được lõi hệ thống, tuần thứ hai bắt đầu contribute code thật. Phần còn lại học dần khi cần. Không ai bắt phải hiểu hết mới được sờ vào code.

---

## Quản lý nhìn thấy, không cần hỏi

Có một thứ chúng tôi rất thích ở quy trình này: toàn bộ quá trình onboarding được ghi lại. Câu hỏi AI đặt, câu trả lời của dev, phần nào pass, phần nào cần học lại. Tất cả thành báo cáo.

Manager không cần gọi dev lên hỏi "onboard tới đâu rồi?" rồi nhận câu trả lời chung chung. Data nó nằm đó: Anderson chưa nắm rõ payment flow, trong khi cả team hiện chỉ có Kane là hiểu nghiệp vụ smart contract phần đó. Manager thấy ngay, kéo Kane vào pair 1 buổi là xong. Trước đây kiểu này phải đợi đến khi Anderson sờ vào code rồi phá mới biết.

## Kết quả

Trước teach-me, onboard một member mới vào công ty mất khoảng 1 tháng. Giờ còn 2 tuần. Onboard vào dự án cụ thể thì từ 5 ngày xuống còn 1 ngày, vì phần lớn kiến thức nền đã được xử lý trong giai đoạn onboard công ty.

Quản lý dự án giờ có knowledge reports, một dạng dashboard cho thấy từng member đang hiểu gì, kẹt ở đâu. Không cần đoán, không cần hỏi miệng. Khi ai đó gặp khó khăn thì data hiện ra trước khi người đó kịp báo.

Và có một thứ chúng tôi không ngờ tới: teach-me giải quyết luôn bài toán "dự án cũ không ai hiểu". Những dự án kết thúc cách đây 1-2 năm, nhân sự cũ đã rời công ty, không liên lạc được, trước đây muốn maintain hay bàn giao lại thì gần như phải đọc code từ đầu. Giờ quản lý dự án có thể tự chạy teach-me để onboard người mới hoặc kiểm tra lại hệ thống mà không phụ thuộc vào bất kỳ senior nào.

---

Onboarding nhanh không phải vì chúng tôi bỏ bớt bước nào. Mà vì phần lãng phí lớn nhất trong quy trình cũ bị loại: dạy lại thứ người ta đã biết, và bỏ sót thứ người ta chưa biết. AI làm đúng thứ Socrates đã làm 2.400 năm trước: hỏi đúng câu, tìm đúng chỗ hổng, dạy đúng phần cần. Chỉ khác là nó làm 24/7 và không mất kiên nhẫn sau người thứ ba.

Dev của bạn có đang thật sự hiểu hệ thống, hay chỉ đang đọc tài liệu rồi gật?
