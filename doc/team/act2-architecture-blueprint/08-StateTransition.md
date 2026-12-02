# Bước 4 (3/3) — State Transition & Consistency

> **Nguồn:** WB-2 Activity 2, Bước 4 — View 3 (phần State). Tiếp nối `07-DataModel.md`.
> **Nguyên tắc:** state transition quan trọng chỉ rõ Requirement/AC/BR; nêu ràng buộc consistency/concurrency/idempotency. BR-13…BR-24 là `Proposed – cần xác nhận`.

## 1. Offer lifecycle

```mermaid
stateDiagram-v2
    [*] --> pending : offerService tạo offer cho bệnh nhân #1 (BR-16)
    pending --> accepted : bệnh nhân accept trong 30' + bookAppointment OK (BR-20)
    pending --> declined : bệnh nhân decline (BR-18)
    pending --> expired : quá expires_at (sweeper/lazy) (BR-17/19)
    pending --> superseded : slot bị đặt bởi luồng khác / gán thủ công (US-03 AC-06, US-09 AC-06)
    accepted --> [*]
    declined --> [*]
    expired --> [*]
    superseded --> [*]
```
`declined`/`expired`/`superseded` đều kích hoạt **advance** sang bệnh nhân kế tiếp (tạo offer `pending` mới cho ứng viên sau), trừ khi hết ứng viên → `QueueExhausted`.

## 2. Slot lifecycle (với `offered` — D3)

```mermaid
stateDiagram-v2
    available --> offered : offerService giữ chỗ (tạo offer pending)
    offered --> booked : accept/assign → bookAppointment (BR-08/20)
    offered --> available : decline/expire/hết ứng viên (BR-18/19)
    available --> booked : đặt lịch thường / staff chặn (BR-07/08 hiện có)
    booked --> available : huỷ lịch / staff mở lại (BR-08/11 hiện có) --> phát SlotAvailable
    offered --> booked : (lưu ý) chỉ qua giao dịch FOR UPDATE + one_active_appointment_per_slot
```
Slot `offered` **không** xuất hiện trong `GET /api/doctors/:id/slots` và `/api/slots/available` (chỉ trả `available`) → luồng đặt lịch thường không giật slot đang giữ chỗ (đóng RR-09).

## 3. Waiting-list entry lifecycle

```mermaid
stateDiagram-v2
    [*] --> active : bệnh nhân/staff đăng ký (BR-13/21)
    active --> offered : được chọn, đang có offer pending (BR-14)
    offered --> fulfilled : bệnh nhân accept → có appointment (BR-20)
    offered --> active : offer decline/expire → quay lại hàng chờ (BR-18/19)
    active --> withdrawn : bệnh nhân tự rút / staff xoá (BR-22/21)
    active --> expired : quá desired_date_to (RR-07 — Cần xác nhận)
    fulfilled --> [*]
    withdrawn --> [*]
    expired --> [*]
```
> Chuyển `active → expired` theo khoảng ngày mong muốn là **đề xuất xử lý RR-07**, đánh dấu **Cần xác nhận** (có tự dọn entry "chết" không, và có thông báo không).

## 4. Consistency / Concurrency / Idempotency

| Chủ đề | Cơ chế | Requirement |
| --- | --- | --- |
| **Một offer pending/slot** | Chỉ mục `one_pending_offer_per_slot` + FOR UPDATE slot trong `offerService.matchAndOffer` | BR-16 |
| **Một appointment active/slot** | Reuse `one_active_appointment_per_slot` + FOR UPDATE (ADR-004) ở accept/assign | BR-03/07, US-03 AC-06 |
| **Thứ tự khoá (chống deadlock)** | Luôn khoá **slot trước**, rồi offer; nếu khoá nhiều dòng, theo **id tăng dần** (tuân ADR-004 "khóa theo thứ tự ID tăng dần") | — |
| **Accept idempotent** | `acceptOffer` kiểm `offers.status='pending'` trong giao dịch; accept lần 2 → offer đã `accepted`/`superseded` → trả 409/410, **không** tạo appointment thứ hai | US-03 AC-06, BR-20 |
| **Expire idempotent** | `expirePending` dùng `update offers set status='expired' where id=$1 and status='pending' returning id`; không dòng trả về ⇒ đã xử lý nơi khác (sweeper vs lazy không tranh nhau) | BR-19 |
| **Matching không kéo dài giao dịch đặt/huỷ lịch** | `SlotAvailable` phát **sau commit**; matching chạy trong giao dịch riêng | ADR-004 (transaction chỉ chứa thao tác nguyên tử) |

## 5. Failure handling & recovery (RR-11)

- **Nguồn sự thật timeout = `offers.expires_at` trong DB**, không phải bộ đếm RAM → tiến trình chết/khởi động lại không mất mốc hết hạn.
- **Reconcile khi khởi động:** trong trình tự khởi động `server.js` (sau `migrate`/`seed`, trước/khi bật sweeper), chạy một lượt quét: mọi offer `pending` có `expires_at < now()` → `expired` + advance. Bù cho khoảng thời gian tiến trình không chạy (context 06 §5 — không có `restart:`).
- **In-flight khi crash giữa accept:** accept nằm trong một giao dịch `bookAppointment`; crash trước commit ⇒ rollback ⇒ offer vẫn `pending`, slot vẫn `offered` → lần đọc/sweep sau xử lý tiếp. Không tạo appointment mồ côi.
- **Đa instance (nếu có):** sweeper dùng `... for update skip locked` khi lấy offer để expire, tránh hai instance xử lý trùng một offer (phản biện ở `03` §2). Giả định mặc định: **một instance** (đúng hiện trạng).

## Human Checkpoint
- [ ] State Transition của offer/slot/waiting-list có rõ ràng và đầy đủ không?
- [ ] Ràng buộc concurrency (một pending offer/slot, một active appointment/slot) có nhất quán không?
- [ ] Cơ chế idempotency cho accept/expire có chống được double-processing không?
- [ ] Recovery khi restart có được xử lý (reconcile) không?
- [ ] Giả định "một instance" có đúng với kế hoạch triển khai không?
