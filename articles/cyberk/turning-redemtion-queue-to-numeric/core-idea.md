# Core Ideas

1. **Procedural queue là throughput trap**: Redemption queue kiểu truyền thống (array/linked list) phải iterate qua từng request để settle → gas tăng tuyến tính O(n), state transitions dễ lỗi (partial fills, cancellations, rounding), attack surface lớn.

2. **Reframe bài toán: từ "quản lý queue" sang "so sánh hai số"**: Thay vì hỏi "request nào đã được trả?", hỏi "tổng collateral đã disbursed tới đâu?" và "request này nằm ở vị trí nào trên trục số tích lũy?".

3. **Hai hàm tích lũy (Mathematical Accumulation Functions)**: Cumulative Redemption R(n) = tổng tất cả request, Cumulative Disbursement D(m) = tổng tất cả collateral đã disbursed. Mỗi request được gán snapshot S_n = R(n), chiếm một "liquidity window" xác định [R(n-1), R(n)] trên trục số.

4. **Settlement = O(1) numeric comparison**: Fully settled khi D_current >= S_n. Partial settlement = clamp D_current vào window rồi trừ → chỉ cần một phép so sánh + phép trừ trên uint256, không loop.

5. **FIFO là hệ quả toán học, không cần enforce bằng pointer**: Vì S_n tăng nghiêm ngặt theo thứ tự request, request sớm hơn luôn "đứng trước" trên trục số → FIFO tự động đảm bảo.

6. **Scale 10x-100x mà không hy sinh correctness**: O(1) claims bất kể queue size, giảm contention (chỉ update 1 accumulator thay vì per-request status), attack surface nhỏ hơn vì math thay thế procedural state machine.
