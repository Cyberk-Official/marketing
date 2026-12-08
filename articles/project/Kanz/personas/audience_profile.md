# Hồ Sơ Độc Giả (Audience Persona) — Kanz

> Built via `workflows/persona-workflow.md` + `workflows/docs/personas/persona_template.md`.

## 0. Status

- **Trạng thái:** v1 (ready, iteratable)
- **Cập nhật gần nhất:** 2025-12-24

## 0. The Elevator Pitch (Mô tả nhanh - 30 giây)

- **Một câu mô tả Persona:** “Smart Contract Dev Hub” là dev smart contract (EVM/Solana) đang bị kẹp giữa 2 thứ: phải ra output cực nhanh để ship, và phải làm hệ thống đủ mạnh để scale 10x–100x khi người dùng vào dồn dập.

## 1. Định Danh & Kiểu Mẫu (Identity & Archetype)

- **Tên Persona:** Smart Contract Dev Hub
- **Role:** Smart Contract Developer (EVM/Solana) — tối thiểu Junior+ (~2 năm)
- **Chain focus:** EVM + Solana (50/50)
- **Bối cảnh team (đều gặp):** Startup nhỏ (1–3 dev) / Team vừa (4–10 dev) / Protocol lớn (10+ dev, nhiều process)
- **Archetype (kiểu người):** “Builder thực dụng bị deadline dí” — ám ảnh throughput/concurrency, nhưng cũng ám ảnh cycle time (time-to-output).

## 2. Bản Đồ Thấu Cảm (The Empathy Map)

> Viết ở ngôi thứ nhất (“Tôi…”).

### A. What do they SEE? (Họ thấy gì?)
- Tôi thấy roadmap dồn dập: “ship feature” nhanh hơn tốc độ mình validate rủi ro scale.
- Tôi thấy system bắt đầu “nghẹt”: gas spikes / tx fail / latency tăng khi user tăng 10x.
- Tôi thấy bottleneck nằm ở những thứ rất đời: hot-path storage/state, contention/concurrency, batch/queue, indexing lag.
- Tôi thấy mình tốn quá nhiều thời gian để ra output: setup, reproduce, đo đạc, benchmark, rồi vẫn không chắc tối ưu đúng chỗ.

### B. What do they HEAR? (Họ nghe gì?)
- “Tuần này phải lên mainnet / ra feature mới.”
- “Đừng optimize sớm, nhưng cũng đừng để production cháy.”
- “Tối ưu để scale, nhưng đừng phá security / correctness.”
- “Cho tôi ETA và evidence: benchmark, profile, test.”

### C. What do they THINK & FEEL? (Nội tâm thầm kín)
- **Pains:**
  - (Ưu tiên) Tôi sợ tx fail/latency tăng mạnh khi traffic spike và user vào dồn dập.
  - (Ưu tiên) Tôi sợ concurrency contention làm hệ thống “nghẹt” dù logic đúng.
  - (Ưu tiên) Tôi bị áp lực “ra output nhanh”: muốn có patch/PR trong ngày, không phải trong tuần.
  - Tôi sợ mình tối ưu sai chỗ vì thiếu measurement → mất thời gian mà output không cải thiện.
- **Gains:**
  - Tôi muốn có “công thức” để rút ngắn time-to-output: biết đo cái gì trước, sửa cái gì trước, và chứng minh bằng số.
  - Tôi muốn một playbook scale thực chiến: pattern cho throughput/concurrency/architecture để chịu tải 10x–100x.
  - Tôi muốn cảm giác kiểm soát: có checklist để ship nhanh mà vẫn không tự phá hệ thống.

### D. What do they SAY & DO? (Hành vi công khai)
- Ngoài mặt, tôi nói “cứ ship trước, optimize sau” để không bị đánh giá là chậm chạp.
- Nhưng thực tế, tôi luôn lén dựng checklist đo đạc (profile/benchmark) và tìm “bottleneck thật” trước khi đụng vào code.
- Tôi ưu tiên những thay đổi ra kết quả nhanh: patch nhỏ nhưng measurable (gas/latency/tx success rate).
- Tôi thích nội dung có code + công thức + expected outcome (trước/sau), hơn là lời khuyên chung chung.

## 3. Công Việc Cần Hoàn Thành (Jobs To Be Done)

- **Functional Job:** Khi deadline dí và traffic tăng, tôi muốn biết cách thiết kế/optimize contract + architecture để vừa ship nhanh vừa chịu tải 10x–100x, để production không cháy và mình có thể ra output liên tục.
- **Social Job:** Khi tôi share một bài/patch/playbook, tôi muốn team/lead thấy tôi là builder “battle-tested” biết trade-off đúng (scale + speed), để tăng trust và quyền tự quyết kỹ thuật.

## 4. Kẻ Thù & Rào Cản (Villains & Obstacles)

- **External Villain:** Deadline + thị trường blockchain “không chờ ai”, traffic spike, và “unknown unknowns” khi lên mainnet.
- **Internal Villain:** Tư duy copy‑paste + tối ưu theo cảm giác (không đo), dẫn đến mất thời gian và ra output chậm.

## 5. Ngôn Ngữ & Phong Cách (Language & Tone Preferences)

- **Jargon Level:** Mid-core (giữ technical đủ dùng được ngay): throughput, contention, hot path, gas, invariants, benchmarking, batching…; tránh “nhập môn”.
- **Tone:** Veteran-to-veteran, thẳng và thực dụng; đồng cảm với áp lực ship nhanh, nhưng sẵn sàng challenge những thói quen làm chậm time-to-output (đặc biệt là tối ưu không đo).

## 6. Brand Resonance (Sự Cộng Hưởng Thương Hiệu)

- **Best Match (Kanz archetype phù hợp nhất):** The Architect (clear playbook để scale) + The Creator (craft: “làm ra output nhanh”, có code/công thức).
- **Mismatch (cần tránh):** Giọng “guru” mơ hồ hoặc giáo điều; nội dung dài mà không ra actionables/benchmarks.
