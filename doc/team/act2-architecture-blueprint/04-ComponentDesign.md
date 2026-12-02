# Bước 4 (1/3) — Structural View (Component & Responsibility)

> **Nguồn:** WB-2 Activity 2, Bước 4 (Component and Responsibility Design) — View 1.
> **Input:** Architecture Decision = Option B (`03`), Requirement Context, Current System Context.
> **Nguyên tắc:** ưu tiên **Reuse → Extend → New**; chỉ tạo component mới khi cần; mọi component truy vết được về Requirement/BR. BR-13…BR-24 là `Proposed – cần xác nhận`.

## 1. Structural View

| Component | Reuse / Extend / New | Responsibility chính | Component liên quan | Requirement / BR |
| --- | --- | --- | --- | --- |
| `middleware/demoAuth` | **Reuse** | Đọc header `X-Demo-User-Id`, gắn `req.user` | mọi route mới | BR-12, BR-24 |
| `middleware/requireRole` | **Reuse** | Chặn theo vai trò (`patient`/`staff`) | routes waiting-list/offers | BR-12, BR-21, BR-24 |
| `appointmentService.bookAppointment` | **Reuse** | Giao dịch đặt lịch nguyên tử (FOR UPDATE slot + `one_active_appointment_per_slot`) — **dùng lại** cho accept offer & gán thủ công | `offerService`, `slotRepository`, `appointmentRepository` | BR-07, BR-08, BR-20 |
| `appointmentService.cancelAppointment` | **Extend** | Sau commit (slot → `available`) **phát sự kiện `SlotAvailable`** để kích hoạt matching | `offerService` | BR-08, BR-14 |
| `slotService.updateSlot` | **Extend** | Hỗ trợ trạng thái `offered`; khi staff mở lại slot (`booked → available`) phát `SlotAvailable` | `slotRepository`, `offerService` | BR-11, BR-14, D3 |
| `slotRepository` | **Extend** | `findForUpdate`/`updateStatus` hỗ trợ `offered`; thêm `findAvailableMatching(...)` cho matching | `offerService`, `waitingListService` | BR-14, D3 |
| `appointmentRepository` | **Reuse** | `create`, `findForUpdate`, `countActiveBySlot`; mẫu `update … where status=… returning id` | `offerService` | BR-08, BR-20 |
| `waitingListService` | **New** | Đăng ký / rút / liệt kê waiting-list entry; loại bệnh nhân xung đột lịch (BR-02) khi matching | `waitingListRepository`, `offerService` | US-01/05/08/10; BR-13/22 |
| `offerService` | **New** | Matching + ưu tiên (BR-14/15/16); tạo/accept/decline/expire offer; advance queue (BR-18/19); giữ/nhả slot `offered`; gán thủ công | `waitingListRepository`, `offerRepository`, `slotRepository`, `appointmentService`, `notificationService` | US-07/03/04/09 |
| `expirySweeper` (trong `server.js`) | **New** | `setInterval` định kỳ: quét offer `pending` quá `expires_at` → `expired` + advance; reconcile khi khởi động | `offerService` | BR-17/19, D2 |
| `notificationService` | **New (stub)** | Ghi/đọc thông báo offer (bảng `notifications`); **kênh gửi `Cần xác nhận` (Q8)** | `notificationRepository` | US-02; BR-23/24 |
| `waitingListRepository` | **New** | SQL bảng `waiting_list` (theo ADR-006) | `waitingListService` | US-01/05/08 |
| `offerRepository` | **New** | SQL bảng `offers`; `findPendingBySlotForUpdate`, `expirePending`, chuyển trạng thái idempotent | `offerService` | US-03/04/07 |
| `notificationRepository` | **New** | SQL bảng `notifications` | `notificationService` | US-02 |
| `routes/waitingList.routes.js` | **New** | HTTP mỏng (ADR-006): đăng ký/rút/liệt kê | `waitingListService` | US-01/05/08/10 |
| `routes/offers.routes.js` | **New** | HTTP mỏng: accept/decline/liệt kê offer; gán thủ công | `offerService` | US-02/03/04/09 |
| Frontend `js/views/patient.js` | **Extend** | UI đăng ký/rút waiting list, xem & accept/decline offer | `api.js`, `medbook:reload` | US-01/02/03/04/05 |
| Frontend `js/views/staff.js` | **Extend** | UI xem waiting list, gán thủ công slot | `api.js`, `medbook:reload` | US-07(view)/08/09 |

## 2. Ghi chú thiết kế component

### 2.1. Ưu tiên Reuse → Extend → New (tự kiểm)
- **Không** tạo service đặt lịch mới: accept offer và gán thủ công đều **gọi lại** `appointmentService.bookAppointment` để một đường ghi appointment duy nhất đi qua giao dịch + chỉ mục duy nhất (ADR-004). Tránh nhân đôi logic chống đặt trùng.
- **Không** thêm vai trò đăng nhập (BR-12); Medical Staff đảm nhiệm quản trị (Q2).
- Thành phần thật sự mới chỉ gồm: 3 bảng, 3 service, 3 repository, 2 route, 1 sweeper — đều có requirement tương ứng (xem cột cuối + `10-RequirementTraceability.md`, không có **Unused Component**).

### 2.2. Ràng buộc phân lớp & "service không gọi service"
Hiện trạng có quan sát "service **không** gọi service khác" (context 06 §4). Thiết kế mới cần **một** điểm gọi liên-service: `appointmentService`/`slotService` phải kích hoạt matching của `offerService`, và `offerService.accept` cần `appointmentService.bookAppointment`. Để không phá vỡ ADR-006, **chọn cách wiring sau** (áp dụng khi hiện thực):

- **Hướng kích hoạt matching (slot-free → match):** dùng **event in-process** phát từ `server.js` — `appointmentService`/`slotService` phát một sự kiện `SlotAvailable` qua một `EventEmitter` mỏng do `server.js` sở hữu; `offerService` đăng ký lắng nghe. Nhờ đó `appointmentService` **không** import `offerService` trực tiếp (giữ đồ thị phụ thuộc một chiều). *(Đây là cách wiring bắt buộc khi hiện thực.)*
- **Hướng accept → booking (offerService → appointmentService):** đây là gọi **xuôi theo nghiệp vụ** (offer là lớp trên của appointment). Cho phép `offerService` gọi `appointmentService.bookAppointment` như một **ngoại lệ có chủ đích**, ghi rõ trong ADR mới (đề xuất `ADR-008: Waiting-list offer layer`), vì thay thế bằng event bất đồng bộ sẽ làm mất tính nguyên tử "accept ⇒ có appointment hoặc 409" mà US-03 AC-01/AC-06 yêu cầu.

> Quyết định wiring này là **bắt buộc**; không để implementer tự chọn. Lý do đã nêu để giữ bất biến nguyên tử của accept và đồ thị phụ thuộc một chiều của hướng kích hoạt.

### 2.3. Đồ thị phụ thuộc (mở rộng)

```
server.js ──(EventEmitter: SlotAvailable)──┐
  ├► routes/appointments ─► appointmentService ─► appointmentRepository, slotRepository
  │                                   └─(phát SlotAvailable sau commit)
  ├► routes/doctors(slots) ─► slotService ─► slotRepository
  │                                   └─(phát SlotAvailable khi mở lại slot)
  ├► routes/waitingList ─► waitingListService ─► waitingListRepository, slotRepository
  ├► routes/offers ─► offerService ─► offerRepository, slotRepository, appointmentService*, notificationService
  └► expirySweeper (setInterval) ─► offerService.expireAndAdvance
         offerService ◄─(lắng nghe SlotAvailable)
         * ngoại lệ có chủ đích: offerService → appointmentService (accept/assign), xem §2.2
```

## Human Checkpoint
- [ ] Component boundary và responsibility có hợp lý không?
- [ ] Có ưu tiên **Reuse → Extend → New** không?
- [ ] Có component/API/entity nào thêm nhưng chưa có lý do rõ ràng không? (đối chiếu `10`)
- [ ] Cách wiring liên-service (§2.2) có giữ được ADR-006 không?
- [ ] Có design element nào không truy vết được về Requirement/AC/BR không?
