# Bước 4 (2/3) — Interaction View (Critical Business Flow)

> **Nguồn:** WB-2 Activity 2, Bước 4 (Component and Responsibility Design) — View 2.
> **Critical flow (WB-2 chỉ định):** *Khi một appointment slot trở nên khả dụng, hệ thống lựa chọn bệnh nhân phù hợp, gửi offer và xử lý phản hồi.*
> **Nguyên tắc:** phân biệt Main Flow và Exception/Alternative Flow; ưu tiên API/Event hiện có trước khi đề xuất mới.

## 1. Sequence Diagram — Main Flow

```mermaid
sequenceDiagram
    actor P as Patient
    actor S as Medical Staff
    participant AS as appointmentService / slotService
    participant EV as EventEmitter (server.js)
    participant OS as offerService
    participant NS as notificationService
    participant DB as PostgreSQL

    Note over P,DB: Slot trở nên available (huỷ lịch hoặc staff mở lại slot)
    P->>AS: POST /api/appointments/:id/cancel (hoặc S: PUT /api/slots/:id)
    AS->>DB: begin → cập nhật slot → commit (BR-08)
    AS->>EV: phát SlotAvailable(slotId)  %% sau commit
    EV->>OS: SlotAvailable(slotId)
    OS->>DB: begin → FOR UPDATE slot (id tăng dần)
    OS->>DB: tìm waiting_list phù hợp (BR-14), loại xung đột lịch (BR-02)
    OS->>DB: xếp ưu tiên: khẩn cấp → FIFO (BR-15)
    OS->>DB: slot → offered (D3); tạo offers(pending, expires_at=now()+30') (BR-16/17)
    OS->>DB: commit
    OS->>NS: thông báo offer mới cho bệnh nhân #1 (BR-23)
    NS->>DB: insert notifications (kênh Cần xác nhận - Q8)
    P->>OS: GET /api/my-offers  %% lazy-expiry check khi đọc
    P->>OS: POST /api/offers/:id/accept (trong 30') (BR-17)
    OS->>AS: bookAppointment(slotId, patientId)  %% reuse giao dịch
    AS->>DB: begin → FOR UPDATE slot → slot=booked, appointment=booked → commit (BR-07/08/20)
    OS->>DB: offer → accepted; waiting_list entry → fulfilled
    OS->>NS: thông báo xác nhận đặt lịch
```

## 2. Interaction Table — Main Flow

| Step | Actor/Component | Action | API / Event | Input/Output chính | State tạo/đổi |
| ---: | --- | --- | --- | --- | --- |
| 1 | Patient / Staff | Huỷ lịch hoặc mở lại slot | `POST /api/appointments/:id/cancel` · `PUT /api/slots/:id` | in: id · out: bản ghi cập nhật | appointment → `cancelled`; slot → `available` (BR-08) |
| 2 | appointmentService / slotService | Sau commit, phát sự kiện | Event `SlotAvailable(slotId)` | in: slotId | — |
| 3 | offerService | Mở giao dịch, khoá slot | FOR UPDATE slot | in: slotId | khoá dòng slot |
| 4 | offerService | Tìm bệnh nhân phù hợp + loại xung đột | (SQL) | in: slot(doctor, date) · out: danh sách ứng viên | — (BR-14, BR-02) |
| 5 | offerService | Xếp ưu tiên | (logic) | khẩn cấp → FIFO | — (BR-15) |
| 6 | offerService | Giữ chỗ + tạo offer cho #1 | Event `OfferCreated` | out: offer.id, expires_at | slot → `offered` (D3); offer `pending` (BR-16/17) |
| 7 | notificationService | Gửi thông báo offer mới | (insert) | in: patientId, offerId | notifications row (BR-23) |
| 8 | Patient | Xem offer (lazy-expiry) | `GET /api/my-offers` | out: offer còn hiệu lực | offer quá hạn → `expired` nếu phát hiện |
| 9 | Patient | Chấp nhận | `POST /api/offers/:id/accept` | in: offerId | — |
| 10 | offerService → appointmentService | Đặt lịch (reuse) | `bookAppointment` | in: slotId, patientId | slot → `booked`, appointment → `booked` (BR-07/08/20) |
| 11 | offerService | Hoàn tất | Event `OfferAccepted` | out: appointment | offer → `accepted`; waiting_list → `fulfilled` |
| 12 | notificationService | Thông báo xác nhận | (insert) | — | notifications row |

## 3. Exception / Alternative Flows

| # | Tình huống | Luồng xử lý | API/Event | Requirement |
| ---: | --- | --- | --- | --- |
| E1 | **Không có bệnh nhân phù hợp** (sai chuyên khoa/bác sĩ hoặc tất cả xung đột) | Bước 4 trả rỗng → không tạo offer; slot giữ `available`; thông báo staff "chưa có đề xuất tự động" | `QueueExhausted` | US-07 AC-03, BR-23 |
| E2 | **Bệnh nhân từ chối (decline)** | `declineOffer` → offer `declined`; slot `offered → available` tạm thời; advance sang #2 (quay lại bước 3) | `OfferDeclined` → `SlotAvailable` nội bộ | US-04, BR-18 |
| E3 | **Timeout (không phản hồi trong 30')** | `expirySweeper`/lazy check → offer `expired` (BR-19); advance sang #2 | `OfferExpired` | US-07 AC-05, US-03 AC-05, BR-17/19 |
| E4 | **Hai bệnh nhân accept gần đồng thời** (chỉ xảy ra nếu BR-16 bị lách hoặc do gán thủ công song song) | FOR UPDATE slot + `one_active_appointment_per_slot`: một accept → 201, accept kia → **409** `Khung giờ đã được đặt`; offer thua cuộc → `superseded` | reuse ADR-004 | US-03 AC-06 |
| E5 | **Notification gửi thất bại nhưng offer vẫn đếm giờ** | `expires_at` trong DB là nguồn sự thật, không phụ thuộc thành công của notification; ghi notification `failed`, staff được cảnh báo; offer vẫn hiệu lực đến khi hết hạn | — | BR-17, BR-23 |
| E6 | **Accept sau khi offer đã hết hạn** | `acceptOffer` kiểm tra trạng thái: offer đã `expired`/`superseded` → trả **409/410** `Đề xuất đã hết hạn`; không tạo appointment; queue đã advance | — | US-03 AC-05, BR-19 |
| E7 | **Gán thủ công trong khi auto-offer đang chạy** | `assignManually` dùng cùng FOR UPDATE slot; nếu slot đã `offered`/`booked` cho người khác → 409; nếu staff thắng khoá → offer đang pending (nếu có) bị `superseded` | `POST /api/slots/:id/assign` | US-09 AC-06, BR-21 |
| E8 | **Accept nhưng bệnh nhân đã có lịch trùng giờ** | `bookAppointment` áp BR-02: từ chối tạo; thông báo lý do; offer `superseded`/advance | reuse BR-02 | US-03 AC-02 |

## Human Checkpoint
- [ ] Critical Interaction Flow có thực hiện đúng Requirement (US-07/03/04) không?
- [ ] Main Flow và Exception/Alternative Flow có phân biệt rõ không?
- [ ] Ba tình huống bắt buộc (E4, E5, E6) có được xử lý không?
- [ ] Có ưu tiên API/Event hiện có (reuse `bookAppointment`) trước khi đề xuất mới không?
