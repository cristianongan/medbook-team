---
description: WB-3 Bước 6 — Development Quality Gate (AI đánh giá, Human quyết định)
---
Thực hiện **Bước 6 – Development Quality Gate** của WB-3.

Chạy `npm run lint` và `npm test`, đọc toàn bộ file trong `Workbook/Day03/activity1-development/` và `git diff baseline --stat` (tag `baseline` = code gốc trước khi làm feature).
Đánh giá theo checklist trong `development-quality-gate.md`: requirement/AC đã hiện thực, BR tuân thủ, test pass, lint sạch,
ràng buộc C1–C8 (`doc/specs/01` §1.5), issue review còn mở, rủi ro còn lại.
Đưa ra **khuyến nghị PASS / CONDITIONAL PASS / FAIL** kèm lý do, nhưng để trống quyết định cuối cho Human.
Ghi vào `Workbook/Day03/activity1-development/development-quality-gate.md`.
