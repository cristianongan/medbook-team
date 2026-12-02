# Bước 4 (3/3) — Data & State View (Entity)

> **Nguồn:** WB-2 Activity 2, Bước 4 — View 3 (phần Entity). Đóng finding **RR-01** (thiếu mô hình dữ liệu).
> **Nguyên tắc:** chỉ Reuse/Extend/New khi cần; **không tạo entity mới nếu không cần thiết**; quyết định thiết kế quan trọng chỉ rõ Requirement/AC/BR. BR-13…BR-24 là `Proposed – cần xác nhận`.
> Phần State Transition của view này ở `08-StateTransition.md`.

## 1. Entity Summary

| Entity | Reuse / Extend / New | Purpose | Requirement / Rule |
| --- | --- | --- | --- |
| `patients`, `doctors`, `specializations`, `users` | **Reuse** | Hồ sơ/định danh hiện có; không đổi | BR-12 |
| `appointments` | **Reuse** | Lịch hẹn; đường ghi duy nhất cho accept/assign; giữ `one_active_appointment_per_slot` | BR-07/08/20 |
| `slots` | **Extend** | Thêm trạng thái `offered` để giữ chỗ khi có offer đang chờ (D3) | BR-14, RR-09 |
| `waiting_list` | **New** | Lưu đăng ký chờ của bệnh nhân theo bác sĩ/chuyên khoa + khoảng thời gian | US-01, BR-13 |
| `offers` | **New** | Lưu đề xuất (offer) slot cho một bệnh nhân, kèm hết hạn + trạng thái | US-07/03/04, BR-16/17 |
| `notifications` | **New (stub)** | Lưu thông báo offer; kênh gửi `Cần xác nhận` (Q8) | US-02, BR-23 |

## 2. Entity mới / mở rộng (đặc tả cấp cột)

### 2.1. `slots` — **Extend**
Mở rộng CHECK trạng thái:
```sql
-- Hiện có: status varchar(20) CHECK (status in ('available','booked'))
-- Mở rộng (D3):
alter table slots drop constraint slots_status_check;
alter table slots add constraint slots_status_check
  check (status in ('available','booked','offered'));
```
Chuyển trạng thái liên quan: `available → offered` (tạo offer), `offered → booked` (accept/assign), `offered → available` (decline/expire/hết ứng viên). Chi tiết ở `08`.

### 2.2. `waiting_list` — **New**
| Cột | Kiểu | Null | Ghi chú |
| --- | --- | :---: | --- |
| `id` | serial | ✗ | PK |
| `patient_id` | integer | ✗ | FK → `patients` |
| `doctor_id` | integer | ✓ | FK → `doctors`; NULL nếu đăng ký theo chuyên khoa |
| `specialization_id` | integer | ✓ | FK → `specializations`; **ràng buộc: ít nhất một trong `doctor_id`/`specialization_id` khác NULL** (CHECK) |
| `desired_date_from` | date | ✗ | Đầu khoảng ngày mong muốn (RR-03 — mô hình hoá dạng date range; granularity giờ-trong-ngày **Cần xác nhận**) |
| `desired_date_to` | date | ✗ | Cuối khoảng ngày mong muốn (CHECK `>= desired_date_from`) |
| `urgency` | varchar(20) | ✓ | CHECK in (`normal`,`urgent`); NULL = `normal`. **Ai gắn & audit: Cần xác nhận (RR-12)** |
| `status` | varchar(20) | ✗ | default `'active'`; CHECK in (`active`,`offered`,`fulfilled`,`withdrawn`,`expired`) |
| `created_at` | timestamptz | ✗ | `now()` — mốc FIFO (BR-15) |

**Chỉ mục:** `(doctor_id, specialization_id, status)` phục vụ matching (BR-14); `(status, created_at)` phục vụ xếp FIFO (BR-15). *(Đồng thời vá nhận xét "thiếu chỉ mục" ở context 04 §3.)*

### 2.3. `offers` — **New**
| Cột | Kiểu | Null | Ghi chú |
| --- | --- | :---: | --- |
| `id` | serial | ✗ | PK |
| `waiting_list_id` | integer | ✗ | FK → `waiting_list` |
| `slot_id` | integer | ✗ | FK → `slots` |
| `patient_id` | integer | ✗ | FK → `patients` (denormalized tiện truy vấn `my-offers`) |
| `status` | varchar(20) | ✗ | default `'pending'`; CHECK in (`pending`,`accepted`,`declined`,`expired`,`superseded`) |
| `expires_at` | timestamptz | ✗ | `created_at + interval '30 min'` (BR-17 — **giá trị Cần xác nhận**); **nguồn sự thật của timeout** |
| `created_at` | timestamptz | ✗ | `now()` |
| `responded_at` | timestamptz | ✓ | Thời điểm accept/decline; NULL khi pending/expired |

**Ràng buộc sống còn (mirror `one_active_appointment_per_slot`):**
```sql
create unique index one_pending_offer_per_slot
  on offers(slot_id) where status = 'pending';
```
Đảm bảo **tại một thời điểm mỗi slot chỉ có đúng một offer `pending`** (BR-16) — lớp bảo vệ DB song song với FOR UPDATE trong `offerService`.
**Chỉ mục phụ:** `(status, expires_at)` cho `expirySweeper`; `(patient_id, status)` cho `GET /api/my-offers`.

### 2.4. `notifications` — **New (stub)**
| Cột | Kiểu | Null | Ghi chú |
| --- | --- | :---: | --- |
| `id` | serial | ✗ | PK |
| `recipient_user_id` | integer | ✗ | FK → `users` |
| `offer_id` | integer | ✓ | FK → `offers`; NULL với thông báo không gắn offer |
| `kind` | varchar(30) | ✗ | CHECK in (`offer_new`,`offer_expired`,`offer_accepted`,`staff_intervene`) |
| `message` | text | ✗ | Nội dung hiển thị (in-app) |
| `status` | varchar(20) | ✗ | default `'unsent'`; in (`unsent`,`sent`,`failed`,`read`) — hỗ trợ E5 (notification fail) |
| `read_at` | timestamptz | ✓ | |
| `created_at` | timestamptz | ✗ | `now()` |

> **Kênh gửi để trống có chủ đích (Q8/BR-23 Cần xác nhận):** bảng là kho in-app, thiết kế **channel-agnostic**; nếu sau này gắn email/SMS, **không** đưa chuyên khoa nhạy cảm vào nội dung ra-ngoài-hệ-thống (giảm thiểu RR-10 / BR-24).

## 3. ER Diagram (phần mở rộng)

```mermaid
erDiagram
    PATIENTS ||--o{ WAITING_LIST : "đăng ký chờ"
    DOCTORS ||--o{ WAITING_LIST : "theo bác sĩ (tuỳ chọn)"
    SPECIALIZATIONS ||--o{ WAITING_LIST : "theo chuyên khoa (tuỳ chọn)"
    WAITING_LIST ||--o{ OFFERS : "sinh ra offer"
    SLOTS ||--o{ OFFERS : "offer cho slot (tối đa 1 pending)"
    PATIENTS ||--o{ OFFERS : "nhận offer"
    USERS ||--o{ NOTIFICATIONS : "người nhận"
    OFFERS ||--o{ NOTIFICATIONS : "về offer (tuỳ chọn)"
    SLOTS ||--o{ APPOINTMENTS : "được đặt (reuse, tối đa 1 active)"
```

## 4. Quyết định thiết kế dữ liệu & truy vết

- `offered` thêm vào `slots` thay vì tạo bảng "held" riêng → tối thiểu thực thể mới (BR-14, D3, RR-09).
- `one_pending_offer_per_slot` phản chiếu `one_active_appointment_per_slot` → cùng triết lý "ràng buộc quan trọng đặt ở DB" (ADR-004) cho BR-16.
- `expires_at` tuyệt đối trong DB (không phải bộ đếm trong RAM) → timeout sống sót qua restart (RR-11, D2); xem reconcile ở `08`.
- **Không** thêm cột y tế vào `patients` (giữ nguyên hiện trạng); mức khẩn cấp nằm ở `waiting_list.urgency`, nguồn gắn nhãn **Cần xác nhận** (RR-12).

## Human Checkpoint
- [ ] Data ownership rõ ràng (entity nào thuộc service nào)?
- [ ] Có ưu tiên Reuse → Extend → New không? (chỉ Extend `slots`, thêm 3 bảng)
- [ ] Có entity/cột nào thêm nhưng chưa có lý do rõ ràng không?
- [ ] Ràng buộc consistency/concurrency (`one_pending_offer_per_slot`) có đủ không?
- [ ] Điểm nào AI tự giả định cần xác nhận? (Q4 timeout, Q8 kênh, RR-03 granularity, RR-12 urgency)
