# Biến Redemption Queue thành Numeric Comparison (O(1)) bằng Mathematical Accumulation — _giữ nguyên công thức_

Nếu bạn từng ship một stablecoin (hoặc bất kỳ flow **redemption / withdrawal** nào on-chain), bạn sẽ gặp đúng một thứ làm throughput chết dần: **queue**. Lúc load thấp thì “ổn”. Nhưng đến ngày traffic spike: **gas spikes**, tx fail, latency tăng, operator bị ép “clear queue”, và team bị kéo vào hotfix mode.

Tôi muốn chia sẻ một pattern chúng tôi dùng ở Cyberk khi tối ưu redemption cho stablecoin backed by $USDT/$USDC: **transform a "Queue Management" problem into a simple "Numeric Comparison" by applying Mathematical Accumulation Functions**. Thực dụng vì nó giúp:

- cắt complexity từ procedural loop thành so sánh số (O(1))
- giữ FIFO như một invariant toán học (thay vì pointer/index)
- giảm attack surface (ít nhánh state transition hơn)

Lưu ý: **mọi công thức toán dưới đây được bê nguyên văn từ source**, không đổi ký hiệu để đảm bảo render/publish không bị “vỡ”.

---

## 1) Vấn đề của procedural queue: “đúng logic” nhưng sai về throughput

Hầu hết dApps xử lý redemption bằng procedural queue: lưu từng request vào array/linked list, rồi khi có collateral mới (deposit/disbursement), contract/operator loop qua requests để update trạng thái và số dư claimable.

Bạn sẽ thấy pattern này ở nhiều nơi (và thường “phình” rất nhanh):

- **OpenZeppelin Standard:** Using [DoubleEndedQueue](https://github.com/OpenZeppelin/openzeppelin-contracts/blob/master/contracts/utils/structs/DoubleEndedQueue.sol), which requires manual management of pointers and array storage.
- **Lido/Ondo Finance:** Their implementations (e.g., [WithdrawalQueue.sol](https://github.com/lidofinance/core/blob/master/contracts/0.8.9/WithdrawalQueue.sol)) often exceed **1,000 lines of code**. These contracts must handle complex logic to iterate through requests, update individual statuses, and manage pointers.

Vấn đề không nằm ở dev “code dở”. Nó nằm ở bản chất: procedural queue buộc bạn phải chạy qua state của từng request. Hai chi phí lớn nhất:

- **Linear Gas Growth ($O(n)$):** To clear the queue, an `operator` must loop through individual requests. If a request is at position $100$ in the sequence, the system must process 99 preceding requests before reaching it. This is an immense bottleneck on Ethereum or Solana.
- **Security Risk:** More lines of code mean a larger attack surface. Procedural queues are prone to edge-case bugs during state transitions and complex pointer updates.

Deadline dí thì bẫy là: **càng optimize procedural queue, bạn càng thêm code** (nhiều nhánh hơn) và càng khó audit/benchmark đúng chỗ.

---

## 2) Đổi mô hình: từ “quản queue” sang “so sánh hai con số”

Đòn bẩy thực sự là đổi câu hỏi. Thay vì “request nào đã được xử lý?”, hãy hỏi:

- “tổng collateral đã disburse tới đâu?”
- “request này nằm ở đoạn nào trên trục cumulative redemption?”

Đó là lý do chúng tôi làm như sau:

At Cyberk, we transform a "Queue Management" problem into a simple "Numeric Comparison." By applying **Accumulation Functions**, we achieve **$O(1)$ complexity**—meaning the system cost remains constant whether there are 10 or 10,000,000 requests.

Nói gọn: bạn biến queue thành một trục số. Mỗi request chiếm một “window” trên trục đó. Settlement chỉ còn là so sánh window với “độ dài” dòng tiền đã chảy qua.

---

## 3) Mathematical Accumulation Model (công thức là “state machine”)

### 3.1. Defining the Variables

Let $t$ represent the sequence of transactions.

- **$r_i$**: The amount of tokens in the **$i$-th Request**.
- **$d_j$**: The amount of collateral disbursed by the Admin in the **$j$-th Deposit**.
- **$R(n)$**: The **Cumulative Redemption Function** for the first $n$ requests.
  > $R(n) = \sum_{i=1}^{n} r_i$
- **$D(m)$**: The **Cumulative Disbursement Function** after $m$ deposits.
  > $D(m) = \sum_{j=1}^{m} d_j$

Ở đây, `R(n)` và `D(m)` là hai accumulator — state tối giản bạn muốn giữ on-chain.

### 3.2. Request Snapshotting (FIFO bằng snapshot, không bằng pointer)

Khi tạo request mới, ta chụp snapshot của cumulative redemption:

When a new request $n$ is created, the contract takes a "Snapshot" of the total accumulated requests at that moment. This snapshot $S_n$ defines the exact threshold of disbursed capital required for this specific request to be settled:

> Request Snapshot: $S_n = R(n)$

Và request $n$ chiếm một liquidity window trên trục:

The specific liquidity window occupied by request $n$ is defined by the interval $[R(n-1), R(n)]$.

Từ đây bạn có invariant rất mạnh: `S_n` tăng dần theo thời gian tạo request. FIFO trở thành thứ “đúng theo định nghĩa”, không phải “đúng vì code đã duyệt đúng list”.

### 3.3. Settlement & Withdrawal Conditions (O(1) đúng nghĩa)

Giờ settlement chỉ còn là so sánh `D_current` với snapshot.

A request $n$ can be settled **in full** if and only if the current cumulative disbursement meets its snapshot:

**Full Withdrawal Condition:**
$D_{current} \ge S_n$

**Partial Withdrawal (Pro-rata Settlement):**
If the disbursement has entered the request's window but hasn't cleared it ($S_{n-1} < D_{current} < S_n$), the claimable amount $\Delta$ is:
$\Delta = D_{current} - S_{n-1}$

Đọc theo ngôn ngữ builder: `D_current` đứng ngoài window → chưa claim; đi vào window → claim phần cover; vượt snapshot → claim full. Không có loop — chỉ là so sánh + trừ.

---

## 4) Vì sao model này hợp production (scale + time-to-output)

- **Throughput**: claim/settlement không phụ thuộc số lượng request ⇒ queue dài không làm gas nổ theo n.
- **Correctness**: FIFO đến từ snapshot tăng dần ⇒ ít “điểm sai” hơn pointer/index.
- **Security**: giảm nhánh state transition ⇒ giảm attack surface (đặc biệt quanh partial settlement + idempotent claim).

---

## 5) Checklist triển khai (đọc xong làm được)

Bạn có thể map tư duy này sang EVM hay Solana (Anchor) khá trực tiếp. Checklist tối thiểu:

- **State hot path**: `totalRequested` (≈ `R(n)`), `totalDisbursed` (≈ `D_current`)
- **Khi tạo request**: tăng `totalRequested`, lưu snapshot (≈ `S_n`), lưu `claimedSoFar` (idempotent)
- **Khi disburse**: tăng `totalDisbursed`
- **Khi claim**: so sánh với snapshot, tính theo window progress, trừ `claimedSoFar`

---

## 6) Invariants & tests (evidence thay vì cảm giác)

Tối thiểu, lock:

- **Monotonicity**
  - `totalRequested` chỉ tăng
  - `totalDisbursed` chỉ tăng
  - snapshot theo request tăng dần
- **Bounded claim**
  - claimable không bao giờ vượt amount request
  - total claimed của 1 request không vượt snapshot window của nó
- **Conservation**
  - tổng payout không vượt `totalDisbursed`

Test thực dụng: random sequence requests + disbursements + claim order, so với reference model off-chain (mô phỏng theo window).

---

## 7) Kết luận: đôi khi performance win lớn nhất là đổi cách nghĩ

Với tôi, đây là trade-off đáng làm khi deadline dí: thay vì thêm code để “tối ưu queue”, hãy **đổi mô hình** để queue biến mất.

Key message:

- **transform a "Queue Management" problem into a simple "Numeric Comparison"**
- dùng **Mathematical Accumulation Functions** để biến FIFO thành invariant
- nhận về **$O(1)$** hot path và bề mặt bug nhỏ hơn

Nếu hệ thống của bạn đang có queue (withdrawals, redemptions, batch settlements…), hãy thử hỏi: “mình đang trả giá vì bản chất bài toán, hay vì data structure mình chọn?”
