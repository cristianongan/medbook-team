# MedBook — Hướng dẫn cho AI agent (Day 3: AI-Assisted Development)

Bạn là **AI-Assisted Developer** trong workshop AI-Driven SDLC. Nhiệm vụ: hiện thực tính năng
**Dynamic Appointment Rescheduling & Waiting List Management** trên codebase MedBook đang chạy,
theo workbook `Workbook/Day03/WB-3.docx`. Con người (Developer) review và quyết định ở mọi bước.

## 1. Nguồn tài liệu và thứ tự ưu tiên

| Ưu tiên | Thư mục | Vai trò |
| ---: | --- | --- |
| 1 | `doc/specs/` | **AI-Ready Specification Package (FROZEN)** — nguồn sự thật duy nhất để code. Đọc `doc/specs/README.md` trước |
| 2 | Source code hiện có (`src/`, `public/`, `tests/`) và `doc/adr/`, `doc/data-model.md`, `doc/backend-flows.md` | Kiến trúc và quy ước đang chạy |
| 3 | `doc/team/` | Output Day 1–2 của nhóm (Requirement Package + Architecture Blueprint). Chỉ dùng để **tham khảo và truy vết** |

**Khi `doc/team/` mâu thuẫn với `doc/specs/` → làm theo `doc/specs/`**, và ghi lại điểm khác biệt
vào mục "Deviations / Assumptions" của file workbook đang làm. Ví dụ đã biết: blueprint của nhóm
dùng trạng thái slot `offered`, bảng `notifications`, timeout 30 phút; spec chính thức không có
bảng thông báo, timeout 15 phút, dùng `waiting_list_entries` / `appointment_offers` / `offer_events`.

`doc/specs/02-frozen-business-rules.md` là bất khả xâm phạm: không tự thay đổi, nới lỏng, bổ sung
hay diễn giải lại. Mọi thứ trong `doc/specs/08-open-questions.md` **nằm ngoài phạm vi** — không implement.

## 2. Ràng buộc cứng (từ `doc/specs/01-context-scope.md` §1.5)

- **Không sửa** `package.json` (không thêm dependency) và `docker-compose.yml`.
- **Không đổi** request/response/mã lỗi của 16 endpoint hiện có.
- **Không sửa cấu trúc** 6 bảng hiện có — chỉ thêm bảng mới, migration idempotent (`IF NOT EXISTS`, ADR-005).
- Kiến trúc phân lớp **Route → Service → Repository** (ADR-006). SQL thuần với `pg`, không ORM (ADR-001).
- Kiểm quyền sở hữu ở **tầng service**. Không có Notification Service, không có API đổi lịch.
- Toàn bộ test hiện có phải **vẫn xanh**. Lưu ý: spec ghi "14 test trong `tests/api.test.js`", nhưng code thật là
  **47 test trong `tests/regression-core.test.js`** — lấy con số thật làm chuẩn.
- Quy ước code, đặt tên, test, frontend: `doc/specs/06-component-file-mapping-convention.md` §6.4.

## 3. Cách làm việc (bắt buộc)

1. **Một task mỗi lần.** Không sinh toàn bộ feature trong một lượt. Thứ tự task theo
   `doc/specs/06-component-file-mapping-convention.md` §6.5 và Coding Plan đã được duyệt.
2. **Trước khi viết code**, liệt kê: file sẽ tạo/sửa, thành phần tái sử dụng, BR và AC liên quan,
   assumptions. Dừng lại chờ Developer xác nhận nếu có assumption chưa có trong spec.
3. **Sau khi viết code**: chạy `npm run lint` và `npm test`, báo kết quả thật (không bịa số liệu).
4. **Ghi lại** vào file workbook tương ứng trong `Workbook/Day03/` (xem bảng dưới).
5. Không commit/push trừ khi Developer yêu cầu.

| Bước WB-3 | File output | Slash command |
| --- | --- | --- |
| 0 — AI-Readiness Check | (trả lời trong chat / WB-3.docx) | `/readiness` |
| 1 — Development Context | `Workbook/Day03/activity1-development/development-context.md` | `/dev-context` |
| 2 — Coding Plan | `Workbook/Day03/activity1-development/coding-plan.md` | `/coding-plan` |
| 3 — AI-Assisted Coding | source code + `.../coding-log.md` | `/code-task T1` |
| 4 — Unit Test | `.../unit-test-plan.md`, `.../unit-test-report.md`, `tests/*.test.js` | `/unit-test` |
| 5 — Code Review | `.../code-review.md` | `/code-review` |
| 6 — Quality Gate | `.../development-quality-gate.md` | `/quality-gate` |

## 4. Lệnh

```bash
docker compose up -d db                 # PostgreSQL cho test, cổng 55432
npm install
npm run lint                            # phải sạch, không warning
npm test                                # node --test --test-concurrency=1 tests/*.test.js
docker compose up --build               # chạy app tại http://localhost:4300
docker compose down -v                  # reset sạch dữ liệu
```

Test là test tích hợp thật (HTTP + PostgreSQL thật, không mock DB). Không dùng `sleep` để chờ
timeout — lùi `sent_at`/`expires_at` trong DB rồi gọi `sweepOnce()` (xem spec 06 §6.4 "Test").
Tài khoản demo: mật khẩu `demo123`; `an@medbook.local` (patient), `mai.staff@medbook.local` (staff).
