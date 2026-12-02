# MedBook Constitution

## Core Principles

### I. Spec FROZEN là nguồn sự thật
`doc/specs/` (AI-Ready Specification Package, phiên bản 1.0 FROZEN) là đầu vào duy nhất để implement.
`doc/specs/02-frozen-business-rules.md` không được thay đổi, nới lỏng, bổ sung hay diễn giải lại.
Mọi mục trong `doc/specs/08-open-questions.md` nằm ngoài phạm vi. `doc/team/` chỉ để tham khảo; khi mâu thuẫn, `doc/specs/` thắng.

### II. Không phá hệ thống đang chạy
Không sửa `package.json` (không thêm dependency) và `docker-compose.yml`. Không đổi request/response/mã lỗi của
16 endpoint hiện có. Không sửa cấu trúc 6 bảng hiện có; chỉ thêm bảng mới bằng migration idempotent (ADR-005).
Toàn bộ test hiện có phải luôn xanh.

### III. Kiến trúc phân lớp
Route → Service → Repository (ADR-006). Repository chỉ chứa SQL thuần với `pg` (ADR-001), Service chứa luật nghiệp vụ
và transaction, Route mỏng. Kiểm quyền sở hữu ở tầng service. Chống đặt trùng bằng `SELECT … FOR UPDATE` + ràng buộc DB (ADR-004).

### IV. Test tích hợp thật (NON-NEGOTIABLE)
`node:test` + `node:assert/strict`, HTTP thật + PostgreSQL thật, không mock DB, mỗi ca tự reset dữ liệu, tên ca bằng
tiếng Việt mô tả hành vi nghiệp vụ. Không `sleep` để chờ timeout: lùi `sent_at`/`expires_at` rồi gọi `sweepOnce()`.

### V. Human-in-the-loop
AI làm từng task một theo Coding Plan đã duyệt; nêu file sẽ sửa, BR/AC liên quan và assumptions trước khi code;
báo kết quả lint/test thật. Developer phê duyệt trước khi sang task tiếp theo.

## Ràng buộc kỹ thuật

Node.js 20, Express 4, PostgreSQL 16, Vanilla JS không build step (ADR-007), text giao diện tiếng Việt đầy đủ.
Không có Notification Service, không có API đổi lịch, bác sĩ không đăng nhập. Nội dung đề xuất không chứa lý do khám,
chẩn đoán hay mức ưu tiên. Quy ước chi tiết: `doc/specs/06-component-file-mapping-convention.md` §6.4.

## Quality Gates

`npm run lint` sạch, không warning. `npm test` pass toàn bộ. Mỗi thay đổi truy vết được về BR/AC trong `doc/specs/`.
Output từng bước ghi vào `Workbook/Day03/` theo WB-3.

## Governance

Constitution này tóm tắt `CLAUDE.md` và `doc/specs/`; khi có mâu thuẫn, `doc/specs/` có hiệu lực.
Thay đổi nguyên tắc cần cả nhóm đồng ý.

**Version**: 1.0.0 | **Ratified**: 2026-12-02 | **Last Amended**: 2026-12-02
