---
description: WB-3 Bước 5 — AI review code + test (chưa sửa code)
---
Thực hiện **Bước 5 – Code Review** của WB-3. **Chưa sửa code.**

Review phần code và test của tính năng (dùng `git diff baseline` để xác định phạm vi thay đổi; tag `baseline` là điểm xuất phát trước khi có code mới) dựa trên development-context.md,
coding-plan.md, `doc/specs/02`, `03`, `06` (đặc biệt bảng "Năm điểm AI hay làm sai ở bước ⑥").
Tiêu chí: Functional correctness · Business Rule compliance · UI–API–Backend consistency · Maintainability · Reliability · Security · Unit Test quality.

Mỗi issue: ID (CR-01…) · vấn đề · file:dòng · mức độ Critical/Major/Minor · tác động · đề xuất.
Ghi bảng `| Issue | Mức độ | Component | Đề xuất của AI | Human Decision |` vào
`Workbook/Day03/activity1-development/code-review.md`, để trống cột Human Decision cho nhóm điền.
