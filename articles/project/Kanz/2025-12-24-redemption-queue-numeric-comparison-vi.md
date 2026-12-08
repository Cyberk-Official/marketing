# Biến Redemption Queue thành Numeric Comparison (O(1)) bằng Mathematical Accumulation

Nếu bạn từng ship một stablecoin hay bất kỳ hệ thống **redemption / withdrawal** nào on-chain, bạn sẽ gặp cùng một “nỗi đau”: **queue**. Lúc traffic thấp thì mọi thứ trông ổn; đến ngày mainnet có spike, queue bắt đầu dài ra, **gas spikes**, tx fail, latency tăng, và team bị kéo vào vòng xoáy patch nóng mà vẫn không chắc đã tối ưu đúng chỗ.

Tôi muốn chia sẻ một pattern mà chúng tôi dùng ở Cyberk để tối ưu redemption cho stablecoin (backed by $USDT/$USDC): **transform a “Queue Management” problem into a simple “Numeric Comparison”** bằng **Mathematical Accumulation Functions**. Kết quả là **O(1) per request**, FIFO đúng nghĩa, và attack surface nhỏ hơn đáng kể so với mô hình procedural queue.

---

## 1) Vì sao procedural queue là bẫy throughput (dù logic “đúng”)

Mô hình phổ biến là procedural queue: lưu từng request vào array / linked list, rồi khi có collateral mới (deposit/disbursement), operator hoặc contract loop qua request để:

- update trạng thái từng request (pending → partially settled → settled)
- cộng/trừ số dư claimable
- quản lý pointer/index để biết “đang xử lý tới đâu”

Bạn sẽ thấy các implementation queue rất dài. Ví dụ:

- OpenZeppelin có `DoubleEndedQueue` (đúng chuẩn, nhưng bạn vẫn phải tự quản logic state).
- Lido/Ondo có `WithdrawalQueue.sol` (thực tế thường vượt **1,000 LOC**) vì phải xử lý vô số edge cases.

Ba vấn đề lớn của “truyền thống”:

- **Linear gas growth \(O(n)\)**: clear queue cần loop theo số lượng request. Queue càng dài, chi phí càng nổ.
- **State transition phức tạp**: partial fill, cancel, re-order, rounding, v.v. → dễ dính bug “không thấy trong happy path”.
- **Attack surface lớn**: càng nhiều nhánh logic, càng nhiều nơi có thể sai.

Điểm mấu chốt: procedural queue đang “mô phỏng FIFO” bằng data structure. Tôi muốn đảo ngược: **FIFO có thể là một hệ quả toán học**, không nhất thiết phải là một danh sách cần duyệt.

---

## 2) Đổi bài toán: từ “quản lý hàng đợi” sang “so sánh hai con số”

Aha moment: thay vì hỏi “request nào đã được trả?”, ta hỏi:

- **tổng collateral đã disburse tới đâu?**
- **request này nằm ở đoạn nào trong tổng redemption?**

Khi bạn nhìn redemption như **cumulative sums**, “queue” trở thành một **trục số**.

### Định nghĩa các biến

Gọi \(t\) là thứ tự giao dịch.

- \(r_i\): amount của request thứ \(i\)
- \(d_j\): amount collateral disbursed ở lần deposit thứ \(j\)

Hai hàm tích lũy (accumulation functions):

- **Cumulative Redemption**:
  \[
  R(n) = \sum\_{i=1}^{n} r_i
  \]

- **Cumulative Disbursement**:
  \[
  D(m) = \sum\_{j=1}^{m} d_j
  \]

### Snapshot cho từng request

Khi request thứ \(n\) được tạo, contract **chụp snapshot** của tổng redemption đến thời điểm đó:

\[
S_n = R(n)
\]

Nói cách khác, request \(n\) chiếm một “cửa sổ thanh khoản”:

\[
[R(n-1), R(n)]
\]

Đây là nơi FIFO trở nên “chắc như toán”: vì \(S_n\) tăng dần theo \(n\), request tạo trước luôn nằm “trước” trên trục số.

---

## 3) Settlement chỉ còn là numeric comparison (O(1) đúng nghĩa)

Tại mọi thời điểm, contract chỉ cần biết một số: \(D\_{current}\) — tổng collateral đã disburse.

Với request \(n\):

### Full withdrawal condition

Request \(n\) settled toàn phần khi và chỉ khi:

\[
D\_{current} \ge S_n
\]

Không có loop. Không phải “process tới request n”. Chỉ là **so sánh hai con số**.

### Partial withdrawal (pro-rata theo tiến độ disbursement)

Nếu disbursement đã “đi vào” cửa sổ của request nhưng chưa “đi hết”:

\[
S*{n-1} < D*{current} < S_n
\]

Thì claimable amount (phần đã được cover) là:

\[
\Delta = D*{current} - S*{n-1}
\]

Đọc theo ngôn ngữ builder:

- mỗi request chỉ cần biết **đầu window** \(S\_{n-1}\) và **cuối window** \(S_n\)
- disbursement tiến vào giữa window → claim được phần tương ứng
- disbursement vượt qua cuối window → claim full

Toàn bộ hot path chỉ là **phép so sánh + phép trừ** trên vài `uint256`.

---

## 4) Vì sao model này scale 10x–100x mà vẫn giữ correctness

Tôi nhìn 3 thứ: throughput, contention, attack surface.

- **Throughput (gas/time)**: claim O(1). Queue dài không làm gas nổ theo n.
- **Contention**: deposit không phải update hàng loạt request; bạn chỉ update accumulator (ví dụ `totalDisbursed`). Ít write → ít contention.
- **Attack surface**: thay vì state machine dài với nhiều nhánh, bạn có vài điều kiện toán học rõ ràng. Ở đây “Math is the Auditor” không phải slogan — nó là cách giảm bug bằng cách giảm số nhánh logic.

---

## 5) Checklist triển khai (đọc xong làm được)

Nếu bạn muốn áp dụng model này cho redemption queue (EVM/Solana đều tương tự về tư duy), checklist tối thiểu:

### State (hot path)

- `totalRequested` = \(R(n)\) hiện tại
- `totalDisbursed` = \(D\_{current}\)

### createRequest(amount)

- `totalRequested += amount`
- `snapshot = totalRequested` (lưu \(S_n\))
- lưu `owner`, `amount`, `claimed` (để chống double-claim)
- cần cơ chế suy ra \(S\_{n-1}\): hoặc lưu `prevSnapshot`, hoặc lưu list snapshots theo index

### disburse(amount)

- `totalDisbursed += amount`

### claim(requestId)

- lấy `S_n` (snapshot)
- lấy `S_{n-1}` (đầu window)
- `covered = clamp(totalDisbursed, S_{n-1}, S_n)`
- `claimable = covered - S_{n-1}`
- `payable = claimable - claimedSoFar` (đảm bảo idempotent)

---

## 6) Invariants & test ideas (đừng merge nếu chưa có evidence)

Nếu bạn muốn audit-ready, tôi sẽ khóa vài invariant cơ bản:

- **Monotonicity**:
  - `totalRequested` chỉ tăng
  - `totalDisbursed` chỉ tăng
  - snapshots \(S_n\) tăng dần theo n
- **Bounded claim**:
  - với mọi request \(n\): \(0 \le claimable \le r_n\)
  - tổng claim của request không vượt `r_n`
- **Conservation**:
  - tổng amount đã claim của mọi user \(\le totalDisbursed\)

Test nhanh mà “ra số”:

- random sequence tạo requests + random disburse + random claim order
- so với một reference model FIFO off-chain (mô phỏng theo định nghĩa window) để đảm bảo output khớp

---

## 7) Kết: queue không nhất thiết phải là “queue”

Khi deadline dí và traffic tăng, bottleneck không chỉ nằm ở compute/gas — nó nằm ở **cách bạn mô hình hóa bài toán**.

Trong case này, đòn bẩy nằm ở việc: **transform a “Queue Management” problem into a simple “Numeric Comparison”** bằng **Mathematical Accumulation Functions**. Khi FIFO trở thành trục số, bạn không còn “dọn hàng đợi” nữa — bạn chỉ đo xem “dòng tiền đã chảy đến đâu”.

Nếu bạn đang build redemption/withdrawal flow, hãy thử hỏi: bạn đang trả giá vì một data structure, hay vì bản chất bài toán? Đôi khi, đổi mô hình là patch lớn nhất mà vẫn ra output nhanh nhất.
