---
description: WB-3 Bước 3 — Code đúng MỘT task trong Coding Plan (vd /code-task T1)
argument-hint: <Task ID, ví dụ T1>
---
Bạn là Senior Full-Stack Software Engineer. Thực hiện **Bước 3 – AI-Assisted Coding** cho **đúng một task: $ARGUMENTS**
trong `Workbook/Day03/activity1-development/coding-plan.md`. Chỉ làm đúng phạm vi task này.

**Pha 1 — trước khi viết code** (in ra rồi DỪNG, chờ Developer trả lời "ok" mới sang pha 2):
Coding Task Brief dạng bảng: Coding task · Component/Service · Business rules sẽ code · API liên quan ·
Files/Classes cần tạo/sửa · Acceptance Criteria · Coding constraints · Các giả định AI đặt ra.

**Pha 2 — viết code**:
- Theo `doc/specs/06-component-file-mapping-convention.md` §6.4 và kiến trúc Route → Service → Repository.
- Không sửa thành phần ngoài Coding Plan, không tự thêm Business Rule, không đổi API contract hiện có,
  không sửa `package.json`/`docker-compose.yml`. Tái sử dụng code hiện có khi phù hợp.
- Xử lý đủ validation, loading, success, error states. Chỉ comment cho quyết định không hiển nhiên.
- Chạy `npm run lint` và `npm test` (cần `docker compose up -d db`). Báo kết quả thật.

**Sau khi code xong**: cập nhật `Workbook/Day03/activity1-development/coding-log.md` (task, file đã tạo/sửa + tóm tắt,
BR đã hiện thực, phần chưa hiện thực, deviations so với Coding Plan, rủi ro/assumptions, unit test cần tạo ở bước sau).
In checklist Human Review của Bước 3.
