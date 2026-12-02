---
description: WB-3 Bước 4 — Unit Test (vòng 1 plan, vòng 2 sinh test). Dùng /unit-test plan hoặc /unit-test generate
argument-hint: plan | generate
---
Thực hiện **Bước 4 – Unit Test** của WB-3, vòng: **$ARGUMENTS** (mặc định `plan` nếu trống).

Đầu vào: development-context.md, coding-plan.md, coding-log.md (trong `Workbook/Day03/activity1-development/`), source code vừa viết, `doc/specs/02`, `03`, `06` §6.4 "Test".

**Vòng `plan`** — chưa sinh mã test. Xác định component cần test, logic, BR liên quan, positive/negative/boundary/error cases,
dependency, expected results, phần chưa phù hợp để unit test. Mỗi scenario: component · precondition · hành vi · expected · BR/AC · mock/stub.
Ghi vào `unit-test-plan.md`. Dừng chờ Human duyệt.

**Vòng `generate`** — sinh test theo unit-test-plan.md đã duyệt:
- Framework hiện có: `node:test` + `node:assert/strict`, file `tests/*.test.js`, tên ca bằng tiếng Việt mô tả hành vi nghiệp vụ.
- Test tích hợp thật (HTTP + PostgreSQL thật), không mock DB; mỗi ca tự reset dữ liệu; không phụ thuộc thứ tự; không dữ liệu ngẫu nhiên.
- Timeout: lùi `sent_at`/`expires_at` rồi gọi `sweepOnce()`, không `sleep`. Đồng thời: `Promise.allSettled`.
- Không sửa production code nếu chưa giải thích lý do.
Chạy `npm test`, rồi ghi `unit-test-report.md` (số pass/fail thật, scenario đã/chưa bao phủ, assumptions, code khó test).
