# Bước 4 — API & Event Catalogue

> **Nguồn:** WB-2 Activity 2, Bước 4 (bổ trợ Interaction View). Đóng finding **RR-02** (thiếu đặc tả API).
> **Quy ước (theo Current System Context `05-api.md`):** header `X-Demo-User-Id`; thành công `{ "data": … }`, lỗi `{ "error": "<thông báo VN>" }`; tạo mới `201`, còn lại `200`; bảng mã lỗi dùng lại palette hiện có (400/401/403/404/409) + bổ sung **410** cho offer hết hạn.
> BR-13…BR-24 là `Proposed – cần xác nhận`.

## 1. API mới

| ID | Method | Path | Ai gọi | Request body | Response | Lỗi (mã + thông báo) | Requirement |
| --- | --- | --- | --- | --- | --- | --- | --- |
| WL-API-01 | POST | `/api/waiting-list` | patient | `{ doctorId?, specializationId?, desiredDateFrom, desiredDateTo, urgency? }` (ít nhất một trong doctorId/specializationId) | `201 { data: entry }` | 400 `Thiếu <trường>`; 400 `Phải chọn bác sĩ hoặc chuyên khoa`; 409 `Đã có đăng ký chờ tương tự` | US-01, BR-13 |
| WL-API-02 | GET | `/api/waiting-list/me` | patient | — | `200 { data: [entry] }` (entry của chính mình + status) | 401 | US-06 |
| WL-API-03 | DELETE | `/api/waiting-list/:id` | patient | — | `200 { data: entry(withdrawn) }` | 403 `Không đủ quyền`; 404 `Không tìm thấy đăng ký chờ` | US-05, BR-22 |
| WL-API-04 | GET | `/api/waiting-list?doctorId=&specializationId=&status=` | staff | — | `200 { data: [entry] }` (toàn bộ, lọc tuỳ chọn) | 403 | US-08, BR-21 |
| WL-API-05 | POST | `/api/waiting-list` (biến thể staff, `patientId` trong body) | staff | `{ patientId, doctorId?, specializationId?, desiredDateFrom, desiredDateTo, urgency? }` | `201 { data: entry }` | 400; 403; 404 `Không tìm thấy bệnh nhân` | US-10, BR-21 |
| WL-API-06 | DELETE | `/api/waiting-list/:id` (staff) | staff | — | `200 { data: entry(withdrawn) }` | 403; 404 | US-10, BR-21 |
| OF-API-01 | GET | `/api/my-offers` | patient | — | `200 { data: [offer] }` (pending của chính mình; **lazy-expiry áp dụng khi đọc**) | 401 | US-02/03, BR-17 |
| OF-API-02 | POST | `/api/offers/:id/accept` | patient | — | `201 { data: appointment }` | 403 `Không đủ quyền` (offer không thuộc về mình); 404 `Không tìm thấy đề xuất`; 409 `Khung giờ đã được đặt`; **410 `Đề xuất đã hết hạn`**; 409 (BR-02 trùng giờ) | US-03, BR-20 |
| OF-API-03 | POST | `/api/offers/:id/decline` | patient | — | `200 { data: offer(declined) }` | 403; 404; 410 `Đề xuất đã hết hạn` | US-04, BR-18 |
| OF-API-04 | POST | `/api/slots/:id/assign` | staff | `{ patientId }` | `201 { data: appointment }` | 400 `Thiếu patientId`; 403; 404 `Không tìm thấy khung giờ`/`Không tìm thấy bệnh nhân`; 409 `Khung giờ đã được đặt` | US-09, BR-21/05 |

**Ghi chú reuse:**
- OF-API-02 (accept) và OF-API-04 (assign) **đi qua cùng** `appointmentService.bookAppointment` → một đường ghi appointment duy nhất, cùng giao dịch FOR UPDATE + `one_active_appointment_per_slot` (ADR-004). Không nhân đôi logic đặt lịch.
- Phân quyền tái dùng `demoAuth` + `requireRole`; WL-API-03 kiểm quyền sở hữu trong service (mẫu giống `cancelAppointment`, BR-09).
- **410** là mã mới duy nhất; mọi mã khác thuộc palette hiện có để giữ nhất quán (context 05).

## 2. Internal Events (in-process, Option B — không phải message bus)

| Event | Producer | Consumer | Payload | Ý nghĩa |
| --- | --- | --- | --- | --- |
| `SlotAvailable` | `appointmentService.cancelAppointment`, `slotService.updateSlot` (sau commit) | `offerService` (qua EventEmitter của `server.js`) | `{ slotId }` | Slot vừa trống → chạy matching (BR-14) |
| `OfferCreated` | `offerService.matchAndOffer` | `notificationService` | `{ offerId, patientId, slotId, expiresAt }` | Đã tạo offer cho bệnh nhân #1 (BR-16/23) |
| `OfferExpired` | `expirySweeper` / lazy check | `offerService.advance`, `notificationService` | `{ offerId, slotId }` | Hết hạn → advance queue (BR-17/19) |
| `OfferDeclined` | `offerService.declineOffer` | `offerService.advance`, `notificationService` | `{ offerId, slotId }` | Từ chối → advance queue (BR-18) |
| `OfferAccepted` | `offerService.acceptOffer` | `notificationService` | `{ offerId, appointmentId }` | Đặt lịch thành công (BR-20) |
| `QueueExhausted` | `offerService.advance` | `notificationService` | `{ slotId }` | Hết ứng viên → slot về `available`, báo staff (US-07 AC-03, BR-23) |

> Các event là **lời gọi hàm in-process qua một `EventEmitter` nhẹ** do `server.js` sở hữu (giữ đồ thị phụ thuộc một chiều, §2.2 của `04-ComponentDesign.md`). Không có hàng đợi ngoài (đó là Option C đã bị loại).

## 3. Backward compatibility

- Không sửa hợp đồng của 16 endpoint hiện có; chỉ **thêm** endpoint mới và **mở rộng** giá trị `status` trả về của slot (thêm `offered`). Client cũ không gửi/nhận `offered` vẫn hoạt động cho luồng đặt lịch thường (slot `offered` không xuất hiện trong danh sách "available").
- `GET /api/doctors/:id/slots` và `/api/slots/available` **loại** slot `offered` khỏi kết quả (chỉ trả `available`) để bệnh nhân luồng thường không đặt trúng slot đang được giữ chỗ — đóng khe hở RR-09.
