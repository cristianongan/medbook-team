---
description: WB-3 Bước 5 — Sửa đúng các issue review mà Human đã chấp nhận (vd /refactor CR-01 CR-03)
argument-hint: <danh sách Issue ID đã chấp nhận>
---
Chỉ sửa các issue sau đã được Human chấp nhận: **$ARGUMENTS** (tra chi tiết trong `Workbook/Day03/activity1-development/code-review.md`).

- Chỉ thay đổi đúng phạm vi các issue này; không sửa issue bị từ chối.
- Không đổi Business Rules, Acceptance Criteria, API contract; không mở rộng phạm vi ngoài Coding Plan.
- Giữ nguyên hành vi đang đúng. Chạy lại `npm run lint` và `npm test`.
Cập nhật mục "Refactoring" và "Sau refactoring" trong code-review.md (issue → thay đổi → kết quả test).
