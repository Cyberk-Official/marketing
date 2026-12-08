# How We Re-Engineered the Redemption Queue with Math

At **Cyberk**, we believe that the most elegant solutions aren’t found in hundreds of lines of complex code, but in the purity of mathematics. Today, we want to share how we optimized the redemption process for our Stablecoin project (backed by $USDT/$USDC) by moving away from traditional procedural programming to a **Mathematical Accumulation Model**.

---

## 1. The Background: Traditional "Procedural" Queues

Most dApps today manage redemption requests using classic data structures like Arrays or Linked Lists. In this model, every request is an object stored on-chain, and they are processed one by one.

### Case Studies of Complexity:

- **OpenZeppelin Standard:** Using [DoubleEndedQueue](https://github.com/OpenZeppelin/openzeppelin-contracts/blob/master/contracts/utils/structs/DoubleEndedQueue.sol), which requires manual management of pointers and array storage.
- **Lido/Ondo Finance:** Their implementations (e.g., [WithdrawalQueue.sol](https://github.com/lidofinance/core/blob/master/contracts/0.8.9/WithdrawalQueue.sol)) often exceed **1,000 lines of code**. These contracts must handle complex logic to iterate through requests, update individual statuses, and manage pointers.

### The Cost of Tradition:

- **Linear Gas Growth ($O(n)$):** To clear the queue, an `operator` must loop through individual requests. If a request is at position $100$ in the sequence, the system must process 99 preceding requests before reaching it. This is an immense bottleneck on Ethereum or Solana.
- **Security Risk:** More lines of code mean a larger attack surface. Procedural queues are prone to edge-case bugs during state transitions and complex pointer updates.

---

## 2. The Cyberk Solution: Mathematical Accumulation

At Cyberk, we transform a "Queue Management" problem into a simple "Numeric Comparison." By applying **Accumulation Functions**, we achieve **$O(1)$ complexity**—meaning the system cost remains constant whether there are 10 or 10,000,000 requests.

### Defining the Variables:

Let $t$ represent the sequence of transactions.

- **$r_i$**: The amount of tokens in the **$i$-th Request**.
- **$d_j$**: The amount of collateral disbursed by the Admin in the **$j$-th Deposit**.
- **$R(n)$**: The **Cumulative Redemption Function** for the first $n$ requests.
> $R(n) = \sum_{i=1}^{n} r_i$
- **$D(m)$**: The **Cumulative Disbursement Function** after $m$ deposits.
> $D(m) = \sum_{j=1}^{m} d_j$

### Request Snapshotting:

When a new request $n$ is created, the contract takes a "Snapshot" of the total accumulated requests at that moment. This snapshot $S_n$ defines the exact threshold of disbursed capital required for this specific request to be settled:

> Request Snapshot: $S_n = R(n)$
> 

The specific liquidity window occupied by request $n$ is defined by the interval $[R(n-1), R(n)]$.

### Settlement & Withdrawal Conditions:

A request $n$ can be settled **in full** if and only if the current cumulative disbursement meets its snapshot:

**Full Withdrawal Condition:**
$D_{current} \ge S_n$

**Partial Withdrawal (Pro-rata Settlement):**
If the disbursement has entered the request's window but hasn't cleared it ($S_{n-1} < D_{current} < S_n$), the claimable amount $\Delta$ is:
$\Delta = D_{current} - S_{n-1}$

---

## 3. Why This Model is Superior

- **Instant Efficiency ($O(1)$):** There is no need to loop through thousands of requests. The contract only compares two numbers: `Total_Disbursed` vs `Request_Snapshot`.
- **Absolute Fairness (True FIFO):** First-In, First-Out is a mathematical certainty. Since $S_n$ is strictly increasing based on the request sequence, they are settled in the exact order they were created.
- **Maximum Gas Efficiency:** Replacing dynamic arrays and pointers with a single `uint256` accumulation variable saves up to **80% in gas costs** compared to traditional models.
- **Minimalist Security:** We eliminated the complex "Queue Logic" where most bugs hide. In our system, **Math is the Auditor.**

**Cyberk: Engineering Financial Stability through Mathematical Rigor.**