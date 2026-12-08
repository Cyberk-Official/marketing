# Turn a Redemption Queue into a Numeric Comparison (O(1)) with Mathematical Accumulation

If you’ve ever shipped a stablecoin—or any on-chain **redemption / withdrawal** flow—you’ve met the same enemy: the **queue**. At low traffic it looks “fine.” Then you hit a mainnet spike: gas jumps, txs fail, latency climbs, and your team gets dragged into emergency patches without being confident you’re fixing the real bottleneck.

Here’s a pattern we used at Cyberk to optimize redemption for a stablecoin backed by **USDT/USDC**: **transform a “Queue Management” problem into a simple “Numeric Comparison”** by applying **Mathematical Accumulation Functions**. The result is **O(1) per request**, mathematically guaranteed FIFO, and a smaller attack surface than procedural queue logic.

![Turning a Redemption Queue into a Numeric Comparison](./image/redemtion-queue-into-numeric-comparison.png)

---

## 1) Why procedural queues become a throughput trap (even when the logic is “correct”)

The default model is procedural queue management: store each request in an array/linked list, then whenever collateral arrives (deposit/disbursement), an operator/contract iterates through requests to:

- transition status (`pending → partially settled → settled`)
- update per-request claimable balances
- maintain pointers/indices (“where we are in the queue”)

This is why real-world withdrawal queues tend to get big and messy:

- OpenZeppelin has `DoubleEndedQueue` (solid primitive, but you still own the state machine).
- Lido/Ondo-style `WithdrawalQueue` implementations frequently grow past **1,000 LOC** because edge cases are endless.

Three recurring problems in production:

- **Linear gas growth \(O(n)\)**: clearing the queue requires looping over requests. As the queue grows, your cost explodes.
- **State transitions are fragile**: partial fills, cancellations, rounding, re-entrancy constraints, reordering prevention—bugs hide in the non-happy-path.
- **Large attack surface**: more branches and more per-request state means more ways to get correctness wrong.

The key observation: procedural queues _simulate FIFO_ using a data structure you must “walk.” But **FIFO can be a mathematical consequence**—you don’t have to implement it as a list you iterate.

---

## 2) Reframe the problem: from “manage a queue” to “compare two numbers”

The aha moment is to stop asking _“which requests are paid?”_ and instead ask:

- **How far has total collateral been disbursed?**
- **Where does this request sit on the cumulative redemption line?**

Once you model redemption as **cumulative sums**, the “queue” becomes a **number line**.

### Define the variables

Let requests be created in order \(i = 1,2,\dots\), and disbursements happen over time \(j = 1,2,\dots\).

- \(r_i\): the amount in the \(i\)-th request
- \(d_j\): the collateral amount disbursed in the \(j\)-th deposit/disbursement

Two accumulation functions:

- **Cumulative Redemption**:
  \[
  R(n) = \sum\_{i=1}^{n} r_i
  \]

- **Cumulative Disbursement**:
  \[
  D(m) = \sum\_{j=1}^{m} d_j
  \]

### Snapshot each request

When the contract creates request \(n\), it records a snapshot of cumulative requested redemption at that moment:

\[
S_n = R(n)
\]

This means request \(n\) occupies a deterministic “liquidity window” on the number line:

\[
[R(n-1), R(n)]
\]

FIFO becomes _certain_ because \(S_n\) is strictly increasing with \(n\). Earlier requests are always “in front” on the line.

---

## 3) Settlement becomes a numeric comparison (true O(1))

At any time, the contract only needs one scalar: \(D\_{current}\) — the total collateral disbursed so far.

For request \(n\):

### Full withdrawal condition

Request \(n\) is fully settled if and only if:

\[
D\_{current} \ge S_n
\]

No loops. No “process up to request \(n\).” Just a comparison.

### Partial withdrawal (pro-rata settlement)

If disbursement has entered request \(n\)’s window but hasn’t cleared it:

\[
S*{n-1} < D*{current} < S_n
\]

Then the amount covered inside the window is:

\[
\Delta = D*{current} - S*{n-1}
\]

In builder terms:

- each request only needs **window start** \(S\_{n-1}\) and **window end** \(S_n\)
- if disbursement progresses into the window → you can claim the progressed portion
- if disbursement crosses the window end → you can claim the full request

Your hot path reduces to **a clamp + subtraction** over a couple of `uint256`s.

---

## 4) Why this scales 10x–100x without sacrificing correctness

When I evaluate “will this survive production traffic?”, I look at throughput, contention, and attack surface.

- **Throughput (gas/time)**: claims are O(1). A queue of 10 and a queue of 10,000,000 don’t change the asymptotic cost.
- **Contention**: deposits/disbursements don’t have to touch many requests. You update an accumulator (e.g., `totalDisbursed`) instead of per-request status across the queue.
- **Attack surface**: you replace a long procedural state machine with a handful of crisp mathematical conditions. Here, “Math is the Auditor” is not marketing—it’s a reduction in branching logic.

And FIFO becomes a property you don’t “enforce” with pointers—it’s embedded in the monotonic ordering of \(S_n\).

---

## 5) Implementation checklist (so you can ship fast, not debate theory)

This pattern maps cleanly to both EVM and Solana programs (different plumbing, same model).

### State (hot path)

- `totalRequested` = current \(R(n)\)
- `totalDisbursed` = current \(D\_{current}\)

Per request, store:

- `owner`
- `amount` (the request size \(r_n\))
- `snapshot` (the window end \(S_n\))
- `claimed` (already claimed amount, for idempotency)

### `createRequest(amount)`

- `totalRequested += amount`
- `snapshot = totalRequested` (store \(S_n\))
- store `claimed = 0`

You must be able to derive \(S\_{n-1}\) (window start). Options:

- store `prevSnapshot` per request, or
- store a snapshot array so \(S\_{n-1}\) is accessible by index

### `disburse(amount)`

- `totalDisbursed += amount`

### `claim(requestId)`

- load `S_n` (snapshot)
- load `S_{n-1}` (window start)
- compute `covered = clamp(totalDisbursed, S_{n-1}, S_n)`
- `claimable = covered - S_{n-1}`
- `payable = claimable - claimedSoFar` (idempotent, prevents double-claim)

This is exactly where the model pays off: no loops, no scanning, no queue pointer juggling.

---

## 6) Invariants & test ideas (don’t merge without evidence)

If you want this to be audit-ready, lock invariants early. Minimal set:

- **Monotonicity**
  - `totalRequested` only increases
  - `totalDisbursed` only increases
  - snapshots \(S_n\) strictly increase with \(n\)
- **Bounded claim**
  - for every request \(n\): \(0 \le \text{claimable} \le r_n\)
  - cumulative claimed for request \(n\) never exceeds `amount`
- **Conservation**
  - total claimed across users \(\le totalDisbursed\)

High-signal tests:

- generate random sequences of `createRequest`, `disburse`, and random claim order
- compare against a reference FIFO model off-chain that simulates windows on a number line

This gives you hard evidence (not vibes) that correctness holds under adversarial ordering.

---

## 7) Closing: a queue doesn’t have to be a “queue”

When deadlines are brutal and traffic is rising, bottlenecks aren’t just about compute—they’re about _how you model the problem_.

In this case the leverage is simple: **transform a “Queue Management” problem into a simple “Numeric Comparison”** using **Mathematical Accumulation Functions**. Once FIFO is a number line, you don’t “clear a queue.” You measure **how far liquidity has flowed**, and each request becomes a deterministic window on that flow.

If you’re building a redemption/withdrawal path today, ask yourself: are you paying for the nature of the problem—or for the data structure you chose to represent it?
