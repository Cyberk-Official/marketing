# Core Knowledge: Software Planning with Asimov Pipeline (cf-plan)

## Bối cảnh & Điểm đau
- AI viết code nhanh nhưng tạo ra hệ lụy: Ảo giác (hallucination), trượt ngữ cảnh, xu hướng tối ưu tài nguyên (token-saving bias).
- Hậu quả: Dễ sinh ra spaghetti code, thiếu edge-cases, code monolithic cực khó bảo trì, hệ thống gặp lượng truy cập lớn thì sập, doanh nghiệp dễ bị "dev lock-in" (phụ thuộc vào dev cũ hoặc một cá thể duy nhất).
- Vibe Coding: Chỉ phù hợp tool nhỏ, không phù hợp cho Enterprise/Production-ready vì độ tin cậy thấp.

## Triết lý Giải quyết (Cyberk Way)
- Context Engineering: Ép AI học toàn bộ ngữ cảnh, tài liệu, kiến trúc trước khi đề xuất. Không cho AI tự biên tự diễn (chống ảo giác).
- Spec-Driven Framework: Mọi thay đổi đều phải có bản đặc tả kỹ thuật (Specs) chi tiết. AI không được viết code nếu chưa có spec định hình (Micro-tasking).

## 3 Định luật Asimov cho AI Agent
1. **Tuân thủ Kiến trúc (Architectural Obedience)**: Mọi thay đổi nếu ảnh hưởng đến core/architect phải dừng lại để con người duyệt.
2. **Tuân thủ Kỹ sư (Developer Submission)**: AI phải làm đúng những gì được báo, không tự ý thêm bớt tính năng ngoài spec để tiết kiệm bộ nhớ.
3. **Tự chủ Vận hành (Autonomous Execution)**: Được tự xử lý logic, refactor trong khuôn khổ 2 định luật trên.

## Tổng quan Pipeline
Giao đoạn lập kế hoạch gồm:
1. Product Design (Giao diện)
2. Context Build (Kiến trúc & Tech Stack)
3. Product Plan (Spec & Tính năng)

## Agent `cf-plan` & Sức mạnh 7 Bước (7 Stages)
`cf-plan` là Planner, KHÔNG viết code production.
Chạy qua 7 bước:
1. **Context Review & Complexity Triage**: Phân loại độ phức tạp (Trivial, Small, Standard) và các cờ leo thang (Escalation flags như `new-dependency`, `security-privacy`). Mức độ ảnh hưởng càng lớn, càng không được skip các bước sau.
2. **Discovery**: Đọc repo, codebase, tài liệu liên quan (lúc này mới lục lọi codebase - `repo_map`). Không skip "Tier 1" search docs.
3. **Proposal**: Chốt phạm vi thay đổi (Scope, Risk, Appetite).
4. **Specs (Delta Format)**: Viết các Specs (ADDED, MODIFIED...). Mỗi Requirement phải có Scenario test được. 
5. **Design & Risk Assessment**: Viết file `design.md`. Cập nhật Risk Map, Mermaid diagram nếu Medium risk trở lên.
6. **Tasks**: Chia task theo thứ tự execution, không viết task độc lập thiếu testing.
7. **Validation (Oracle Review)**: Nhờ `cf-oracle` review lỗi logic. Kỹ sư là người Triage cuối cùng (Accept/Reject finding của Oracle) và bấm Approve.

Vòng lặp khép kín: Agent lên plan, Oracle vạch lỗi, Kỹ sư duyệt. Phải vượt user-gate trước khi ném cho `cf-build`.
