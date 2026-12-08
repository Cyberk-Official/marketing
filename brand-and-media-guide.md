---
title: "Hướng dẫn Brand, Design System & Kho Media Cyberk"
type: guide
tags: [marketing, brand, design-system, media]
created-date: 2026-12-08
updated-date: 2026-12-08
author: neo
---

# Brand, Design System & Kho Media Cyberk

Mọi output có hình (website, landing page, slide, design, social post, thumbnail, proposal, báo cáo gửi khách) phải dùng đúng brand Cyberk và ảnh/video thật của công ty. Không dùng ảnh stock, không dùng ảnh AI tạo người thật, không vẽ lại logo.

## Nguồn chuẩn

| Cần gì | Vị trí |
|---|---|
| Design System (token màu sáng/tối, chữ, spacing, radius, 28 component shadcn + section landing page, quy tắc khoảng trống và khổ ấn phẩm, logo, signage, 69 ảnh đã chọn) | Cyberk Design System — https://claude.ai/artifact/TMB2xEjv4m3QSArTDiriGK (đọc `project/README.md` trước, component trong `window.Cyberk`, React 18) |
| Brand guideline gốc (logo, màu, font, signage) | `marketing/CYBERK_GUIDLINE.pdf` · Figma `CYBERK_GUIDLINE` |
| Kho ảnh & video thật (895 tệp: 484 ảnh, 411 video) | `/Volumes/Cyberk-Data/cyberk-new-media/` |
| Danh mục + nhãn từng tệp của kho | `/Volumes/Cyberk-Data/cyberk-new-media/data.md` (đọc trước khi chọn ảnh/video) |
| Quy trình quản lý media | `cyberk-new-media/Media-source-management-vi.md`, `handbook/08-media/media-produce/source-management-policy.md` |

## Nguyên tắc nhận diện & bố cục

- Màu sắc: đen trắng là chính (`#0A0A0A`, `#FFFFFF`, xám `#717070`; không dùng `#0A071B` của guideline PDF vì ngả tím). Đỏ `#D9212E` là điểm nhấn hiếm hoi — tối đa một điểm đỏ mỗi khung nhìn, không tô đỏ nút/tab/link.
- Hình khối & chữ: kẻ 1px thay vì đổ bóng; góc bo 8/12/16px; tiếng Việt dùng Manrope 600 cho tiêu đề và JetBrains Mono cho nhãn (Satoshi không có dấu tiếng Việt).
- Tối giản và khoảng trống: một điểm nhìn mỗi khung; để trống ít nhất 40% diện tích ấn phẩm marketing; tối đa 3 cỡ chữ, 2 độ đậm, 1 điểm đỏ, 1 ảnh chính, 1 logo; lề ngoài tối thiểu gấp đôi khoảng cách bên trong; căn trái một trục; không lấp chỗ trống bằng icon, hình khối, gradient, emoji.
- Khổ và lề từng loại ấn phẩm (post 1080, story, slide, banner, A4, email): xem mục "Ấn phẩm truyền thông" trong README của Design System.
- Bảng trong tài liệu dùng kiểu `plain` (kẻ dòng, không khung), trạng thái viết bằng chữ + chấm nhỏ (`Status`), không dùng badge màu đặc. Mascot chưa có, chưa được dùng.

## Quy tắc chọn ảnh & video

1. Ưu tiên 69 ảnh đã chọn trong nhóm asset Photography của Design System (đã nén 1600px, có bảng "Dùng cho"). Chỉ tìm thêm trong kho khi các ảnh đó không hợp.
2. Tìm trong `data.md`: chỉ lấy tệp `Chất lượng = Web` và `Công khai = Có`. Cần nhận diện thương hiệu thì thêm `Logo = Có`. Lọc tiếp theo Loại (Văn phòng, Họp, Sự kiện, Văn hóa, Chân dung...) và Hướng (Ngang cho web/slide, Dọc cho story/reels).
3. Không dùng tệp `Công khai = Cần hỏi` (trẻ em, cảnh y tế, ảnh cá nhân) khi chưa hỏi người trong ảnh hoặc Anderson.
4. Không dùng tệp `Chất lượng = Loại`. Video raw trong `sources/` hay bị xoay 90 độ, cần đọc mô tả trước.
5. Không sửa, xóa hay đổi tên file gốc trong kho. Copy ra thư mục làm việc, resize (cạnh dài tối đa 1600px cho web, JPG ~80%), đặt tên mô tả (`cyberk-office-team-logo-wall.jpg`), ghi lại đường dẫn gốc.
6. Mọi ảnh người và sự kiện đi qua `Photo` (một grade chung, mặc định giữ màu `natural`). Đen trắng `mono` và duotone đỏ `red` chỉ là điểm nhấn (đỏ tối đa 1 ảnh mỗi khung). Chữ đè lên ảnh dùng `tone="ink"` và logo trắng. Giới thiệu người dùng component `Team`, tên và vai trò lấy từ danh sách nhân sự.
7. Ấn phẩm nhiều ảnh trộn từ 2 loại trở lên (office, meeting, culture, training, seminar, portrait, detail) và 3 cỡ cảnh (toàn, trung, cận); không dùng một ảnh cho hai bài liên tiếp.
8. Khi giao output: liệt kê ảnh/video đã dùng kèm đường dẫn gốc trong kho. Nếu ổ Cyberk-Data chưa gắn thì dùng 69 ảnh trong Design System và báo Anderson.

## Gợi ý nhanh theo nhu cầu (trong `cyberk-new-media/`)

| Nhu cầu | Vị trí |
|---|---|
| Hero website, trang Về chúng tôi | Design System > Photography: `cyberk-office-team-logo-wall`, `cyberk-office-workspace-wide`, `cyberk-culture-company-group` |
| Tuyển dụng, văn hóa | `events/2025-09-26-anh-van-hoa-cong-ty/`, `events/2025-09-24-anh-ca-nhan/` (60 chân dung, 18 có logo), `event-sources/2026-11-19-mens-day/`, `event-sources/2026-10-20-womens-day/` và `event-sources/2026-12-07-trang-tri-giang-sinh/` (2 thư mục cuối chưa có nhãn trong `data.md`: hỏi trước khi đăng) |
| Sự kiện, seminar, cộng đồng | `event-sources/2026-09-18-asimov-seminar/` (44 ảnh có logo), `events/2026-08-11-training-project-management/` |
| Họp, quy trình làm việc | `event-sources/2026-08-28/meeting/`, `events/2026-08-24-new-media-monthly-overview/photos/`, `events/2026-08-17-leader-meeting/` |
| Video dọc đã đăng (reels, shorts) | `social/` — có logo: `2026-09-04_asimov_dennis_building-ai-products.mp4`, `2026-09-04_asimov_peter_behind-the-scene-of-ai-showcase.mp4`, `2026-08-22_remo_dennis_we-stole-this-from-notion.mp4`, `2026-08-24_skin-agent_mark_2nd-brain-2.mp4` |
| B-roll ngang cho web/video | `sources/2026-07-28/b-rolls-anh-huy/` (23 clip Web + Công khai) |
