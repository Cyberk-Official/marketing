Thiết kế một hệ thống rút stablecoin (backed bởi USDC/USDT) trên EVM với hai làn: làn nhanh (instant) giới hạn 0.5% tổng supply/ngày để UX tốt, và làn hàng đợi (queue) để bảo vệ thanh khoản. 

Điểm mấu chốt là làn hàng đợi không dùng cấu trúc dữ liệu queue truyền thống (array/linked list/pointer) — thay vào đó, biến queue thành bài toán so sánh số học bằng mô hình tích lũy: mỗi yêu cầu rút là một đoạn trên trục số tích lũy (snapshot S_n), việc claim chỉ cần so sánh totalDisbursed với snapshot đó, đạt O(1) cho mọi thao tác claim/settle mà không cần loop hay xử lý tuần tự.
