# Scale Fast Playbook: Ship nhanh mà vẫn chịu tải 10x–100x (EVM + Solana)

> Persona: Kanz — Smart Contract Developer (12y).  
> Voice: “Tôi” (mentor/peer).  
> North Star: Scale là default; hiểu bottleneck trước, rồi tối ưu theo throughput của cả hệ thống.

---

## 0) Bài toán thật (2 ràng buộc ngang nhau)

Trong blockchain, **không có luxury của “làm chậm cho chắc”**.

- **Bạn phải ship nhanh** vì thị trường không chờ ai.
- **Bạn phải scale được** vì một đợt traffic spike có thể đến trong 1 giờ, không báo trước.

Mục tiêu của bài này: đưa cho bạn một **loop** để vừa ra output nhanh, vừa không tự phá hệ thống khi user tăng 10x–100x.

---

## 1) Tư duy lõi: “Output = Evidence”

Tôi không định nghĩa output là “đã viết xong code”.

**Output là một thay đổi có bằng chứng**:

- benchmark trước/sau
- gas diff trước/sau
- tx success rate trước/sau
- latency trước/sau
- invariant test/fuzz pass

Nếu không có evidence, đó chỉ là “hy vọng”.

---

## 2) The Loop (mỗi vòng 60–180 phút)

Bạn không cần “refactor vĩ đại”. Bạn cần vòng lặp ngắn, lặp nhiều lần.

### Step 1 — Define the metric (5 phút)

Chọn 1 metric duy nhất cho vòng này:

- **EVM**: gas/tx, calldata size, SLOAD/SSTORE count, revert rate, block inclusion time
- **Solana**: compute units (CU), account contention rate, tx failure reason, confirmation time

### Step 2 — Find the bottleneck (15–45 phút)

Luôn bắt đầu từ **hot path** (đường chạy nóng nhất):

- functions được gọi nhiều nhất
- flows chạy trong giờ cao điểm
- loops theo độ lớn state

### Step 3 — Propose a 1-line hypothesis (2 phút)

Ví dụ:

- “Unbounded loop trên storage đang là cost driver.”
- “Contended account đang serialize cả hệ thống.”
- “Phần validate chạy on-chain quá nặng; cần shift sang off-chain + proof.”

### Step 4 — Apply the smallest patch (30–90 phút)

Chỉ làm patch nhỏ nhưng measurable.
Không “dọn nhà toàn bộ”.

### Step 5 — Prove it (15–45 phút)

Chạy đúng tool đã chọn (gas report / CU report / load test / invariant test) và lưu kết quả.

---

## 3) 10 nguyên tắc để vừa scale vừa ship nhanh

### (1) Không đo, không tối ưu

Tối ưu theo cảm giác là cách nhanh nhất để **đốt cycle time**.

### (2) Bất kỳ loop nào trên state đều là ticking bomb

- EVM: loops over arrays/mappings là “nợ scale”.
- Solana: state growth + account layout sai làm bạn trả giá bằng CU + contention.

### (3) Concurrency là “feature” chứ không phải “implementation detail”

Nếu design state khiến mọi tx phải chạm vào cùng một điểm (1 storage slot / 1 account), bạn đang tự serialize hệ thống.

### (4) Batch khi có thể, nhưng đừng batch mù

Batch có thể giảm overhead, nhưng có thể tạo:

- worst-case latency
- bigger failure blast radius
- lớn hơn -> dễ vượt limit (gas/CU)

### (5) Ưu tiên throughput của hệ thống, không phải micro-opt 1 dòng

Micro-opt có thể đúng, nhưng thường không “move the needle”.

### (6) “Fast” không có nghĩa là bỏ guardrails

Tôi ship nhanh bằng guardrails:

- review
- invariant tests / fuzz
- threat model tối thiểu

### (7) Shift work off-chain (có điều kiện)

On-chain nên làm những thứ:

- cần consensus
- cần enforce

Những thứ còn lại: off-chain + proof/commitment nếu cần.

### (8) Đừng để indexing là afterthought

Indexing lag = bạn mất visibility = bạn ship chậm hơn.

### (9) “10x user” thường bắt đầu bằng “1 feature”

Scale không phải lúc nào cũng là “market”.
Có thể là bạn vừa thêm 1 feature làm tăng write amplification.

### (10) Mọi thứ đều là trade-off — hãy nói ra

Nếu bạn chọn throughput/UX, bạn có thể phải hy sinh decentralization một chút.
Vấn đề là **nói rõ trade-off** và giữ baseline correctness.

---

## 4) Checklist: chẩn đoán nhanh bottleneck (EVM)

### Symptom: gas tăng theo thời gian / theo số user

Thường là:

- state growth (storage reads/writes tăng)
- loop over state
- data structures sai

**Quick checks:**

- function nào gas cao nhất?
- gas tăng theo N (số phần tử) hay tăng “ngẫu nhiên”?
- storage writes có thể chuyển thành event + off-chain index không?

### Symptom: tx hay revert

Thường là:

- require conditions khó thỏa khi load cao
- race conditions (front-running)
- state assumptions sai

**Quick checks:**

- revert reason distribution
- invariants bị phá ở đâu?

---

## 5) Checklist: chẩn đoán nhanh bottleneck (Solana)

### Symptom: tx fail / latency tăng khi traffic spike

Thường là:

- account contention
- CU exceeded
- CPI depth / compute heavy validation

**Quick checks:**

- failure reason distribution (logs)
- account nào bị chạm nhiều nhất?
- instruction nào CU cao nhất?

### Symptom: concurrency không scale

Thường là:

- design state “centralized” (1 account hot)

**Quick fix direction:**

- shard state
- per-user/per-position accounts
- avoid “global write” trong hot path

---

## 6) Kết: bạn cần 1 loop, không cần 1 “big refactor”

Nếu bạn đang bị kẹp giữa **ship nhanh** và **scale**, đừng chọn một trong hai.

Chọn một loop:

1. metric
2. bottleneck
3. hypothesis
4. smallest patch
5. evidence

Lặp lại. Output sẽ tự tăng.
