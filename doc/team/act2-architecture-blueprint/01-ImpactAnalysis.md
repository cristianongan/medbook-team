# Bước 1 — Impact Analysis

> **Nguồn:** WB-2 Activity 2, Bước 1 (Impact Analysis). Vai trò: Software Architect.
> **Input:** Task-specific Context (`00-DesignContext.md`), Requirement Context (Activity 1), Current System Context.
> **Nguyên tắc:** chỉ xác định **requirement mới ảnh hưởng đến đâu** và thành phần nào Reuse/Extend/New. **Không đề xuất phương án kiến trúc ở bước này** (việc đó ở `02`). Không thiết kế lại toàn bộ hệ thống. Mọi BR-13…BR-24 là `Proposed – cần xác nhận`.

## Tóm tắt

Chức năng Waiting List là **lớp nghiệp vụ mới đặt trên lõi đặt lịch hiện có**. Phần lớn giá trị đến từ việc **tái sử dụng** cơ chế giao dịch chống đặt trùng (FOR UPDATE + `one_active_appointment_per_slot`) cho bước accept/gán, và **mở rộng** điểm phát sinh slot trống (huỷ lịch / mở lại slot) để kích hoạt matching. Các thành phần thật sự mới tập trung vào: lưu trữ waiting list & offer, logic matching/ưu tiên, cơ chế hết hạn offer, và một bề mặt thông báo tối thiểu. Hai khoảng trống kiến trúc lớn nhất do Requirement Review nêu (RR-01 thiếu mô hình dữ liệu, RR-02 thiếu API) được đóng ở các file `06`/`07`.

## Impact Analysis Matrix

| Requirement | Module/Component bị ảnh hưởng | Loại thay đổi | API/Data liên quan | Mức độ |
| --- | --- | --- | --- | --- |
| US-01 / BR-13 (Proposed) | `waitingListService` (mới), `waitingListRepository` (mới) | **New** | `POST /api/waiting-list`; bảng `waiting_list` (mới) | High |
| US-07 / AC-01 / BR-14,15,16 (Proposed) | `offerService` (mới) — matching + ưu tiên | **New** | Bảng `offers` (mới); đọc `waiting_list`, `slots` | High |
| US-07 / AC-01 / BR-14 (Proposed) | `appointmentService.cancelAppointment`, `slotService.updateSlot` | **Extend** | Sau commit phát sự kiện `SlotAvailable` → matching | High |
| US-07 / AC-05 / BR-17,19 (Proposed) | `expirySweeper` (mới, trong `server.js`) | **New** | Quét `offers where status='pending' and expires_at < now()` | Medium |
| US-03 / AC-01 / BR-20 (Proposed) | `offerService.acceptOffer` dùng lại `appointmentService.bookAppointment` | **Reuse / Extend** | `POST /api/offers/:id/accept`; `appointments`, `slots` | High |
| US-03 / AC-06 / BR-07 | Giao dịch FOR UPDATE + `one_active_appointment_per_slot` | **Reuse** | Chống accept trùng (409) | High |
| US-04 / BR-18 (Proposed) | `offerService.declineOffer` | **New** | `POST /api/offers/:id/decline` | Medium |
| US-05 / BR-22 (Proposed) | `waitingListService.withdraw` | **New** | `DELETE /api/waiting-list/:id` | Low |
| US-08 / BR-21 (Proposed) | `waitingListService.listForStaff`, `requireRole('staff')` | **New / Reuse** | `GET /api/waiting-list` | Low |
| US-09 / BR-21,05 (Proposed/Hiện có) | `offerService.assignManually` dùng lại `bookAppointment`; BR-05 | **New / Reuse** | `POST /api/slots/:id/assign` | Medium |
| US-02 / BR-23 (Proposed) | `notificationService` (mới, stub), `notificationRepository` | **New** | `GET /api/my-offers`; bảng `notifications` (mới). Kênh **Cần xác nhận** (Q8) | Medium |
| D3 / RR-09 | `slots.status` CHECK, `slotRepository` | **Extend** | Thêm giá trị `offered` vào CHECK; đóng khe hở race | High |
| BR-24 (Proposed) / RR-10 | `demoAuth`, `requireRole`, chính sách truy cập waiting list | **Reuse** | Chỉ bệnh nhân chủ sở hữu + staff đọc được | Medium |

## Phân loại tổng hợp

### Reuse (giữ nguyên, dùng lại)
- Mẫu giao dịch `begin → FOR UPDATE slot → kiểm tra → ghi → commit → release` của `appointmentService.bookAppointment` — dùng lại cho **accept offer** và **gán thủ công**.
- Chỉ mục duy nhất từng phần `one_active_appointment_per_slot` — lớp bảo vệ cuối chống hai appointment hoạt động trên một slot.
- `middleware/demoAuth` + `requireRole` — xác thực và phân quyền (BR-12/BR-24).
- Mẫu câu lệnh có điều kiện `update … where status=… returning id` (`appointmentRepository.js:82–88`) — dùng cho chuyển trạng thái offer idempotent.
- Frontend: sự kiện `medbook:reload`, `escapeHtml`, `toast`.

### Extend (mở rộng thành phần hiện có)
- `appointmentService.cancelAppointment`: **sau** khi commit (slot → `available`), kích hoạt matching cho slot vừa trống (BR-14).
- `slotService.updateSlot`: khi staff mở lại slot (`booked → available`), cũng kích hoạt matching; hỗ trợ trạng thái `offered`.
- `slots.status` CHECK: `('available','booked')` → `('available','booked','offered')` (D3).
- `server.js` (trình tự khởi động F-6): khởi động `expirySweeper` và reconcile offer in-flight sau migrate/seed.

### New (thành phần mới)
- Bảng: `waiting_list`, `offers`, `notifications` (stub).
- Service: `waitingListService`, `offerService`, `notificationService`.
- Repository: `waitingListRepository`, `offerRepository`, `notificationRepository`.
- Route: `routes/waitingList.routes.js`, `routes/offers.routes.js`.
- Thành phần nền: `expirySweeper` (một `setInterval` trong `server.js`).

## Dependency, Constraint & Risk cần lưu ý

- **Bất biến DB:** mọi luồng tạo appointment (đặt thường, accept offer, gán thủ công) đều phải đi qua FOR UPDATE + `one_active_appointment_per_slot`; không được tạo đường ghi appointment vòng ngoài bất biến này.
- **Giới hạn vai trò:** không thêm role; Medical Staff đảm nhiệm quản trị waiting list (BR-12/Q2).
- **Giới hạn dependency:** ưu tiên giải pháp chỉ dùng `express`+`pg` (ADR-001); phương án cần thêm hạ tầng (queue, Redis) bị coi là nặng (xem `02` Option C).
- **Không có hạ tầng thông báo:** US-02/BR-23 phụ thuộc kênh thông báo chưa xác định (Q8) — thiết kế theo hướng **channel-agnostic** (bảng `notifications` in-app làm nền).
- **Không có tác vụ nền + không `restart:`:** `expirySweeper` phải chịu được việc tiến trình dừng/khởi động lại → DB là nguồn sự thật, reconcile khi khởi động (RR-11).
- **Risk RR-04:** cơ chế offer tuần tự (BR-16/17) có thể chậm lấp slot trong cao điểm — ghi nhận, xử lý trong `03`/`09`.
- **Open Questions chặn:** Q4 (30 phút), Q8 (kênh thông báo), RR-12 (gắn nhãn khẩn cấp) phải được Human xác nhận trước khi hiện thực.

## Human Checkpoint
- [ ] Task-specific Context có đúng và đủ cho Impact Analysis không?
- [ ] AI có bỏ sót Requirement, AC hoặc Business Rule quan trọng không?
- [ ] Các module/service/API/data bị ảnh hưởng có chính xác không?
- [ ] Phân loại Reuse / Extend / New có hợp lý không?
- [ ] Constraint hoặc risk quan trọng nào bị bỏ sót?
- [ ] Open Question nào cần làm rõ trước khi thiết kế kiến trúc (Q4, Q8, RR-12)?
