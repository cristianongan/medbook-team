# Bước 2 — Architecture Exploration (03 phương án)

> **Nguồn:** WB-2 Activity 2, Bước 2 (Architecture Exploration). Vai trò: Software Architect.
> **Input:** Task-specific Context + Impact Analysis (`01`) + Current System Context.
> **Mục tiêu:** mở rộng không gian thiết kế — đề xuất **03 phương án khác nhau về cách tổ chức giải pháp**, không chỉ khác chi tiết hiện thực. **Không chọn phương án cuối ở bước này** (việc đó ở `03`). BR-13…BR-24 là `Proposed – cần xác nhận`.

Cả ba phương án đều phải: đáp ứng US-01/02/03/04/05/07/08/09; tái dùng giao dịch chống đặt trùng; chỉ thêm thành phần thực sự cần; giữ backward compatibility của API/DB hiện có.

## Architecture Alternatives

| | **Option A — Synchronous, lazy-expiry monolith** | **Option B — Monolith + in-process sweeper + `offered` (ĐỀ XUẤT)** | **Option C — Waiting-list service + external queue** |
| --- | --- | --- | --- |
| **Ý tưởng chính** | Thêm waiting list/offer vào monolith; matching chạy **đồng bộ ngay trong giao dịch** giải phóng slot; offer hết hạn **chỉ tính lười (lazy)** khi được đọc hoặc khi có sự kiện slot-free kế tiếp — **không có tiến trình nền nào**. | Monolith giữ nguyên phân lớp; DB là nguồn sự thật của offer; thêm **một `setInterval` sweeper** hết hạn offer + lazy check; thêm trạng thái slot **`offered`** để giữ chỗ khi có offer đang chờ. Matching kích hoạt bởi sự kiện in-process `SlotAvailable`. | Tách matching + hết hạn ra **service waiting-list độc lập**, dùng **message queue có delayed job** (vd. Redis/BullMQ) cho timeout và điều phối. |
| **Reuse** | `bookAppointment` (accept), `one_active_appointment_per_slot`, `demoAuth`/`requireRole`, phân lớp Route→Service→Repo. | Như A, cộng mẫu câu `update … where status=… returning id` cho chuyển trạng thái offer idempotent, sự kiện frontend `medbook:reload`. | Monolith hiện có cho CRUD cơ bản; nhưng logic matching chuyển sang service mới (ít reuse trực tiếp mã hiện có). |
| **Extend / New** | **New:** `waiting_list`, `offers`, `waitingListService`, `offerService`, routes. **Extend:** `cancelAppointment`/`updateSlot` gọi matching đồng bộ. **Không** thêm timer, **không** thêm trạng thái slot. | **New:** `waiting_list`, `offers`, `notifications`, `waitingListService`, `offerService`, `notificationService`, repos, routes, `expirySweeper`. **Extend:** `cancelAppointment`/`updateSlot` phát `SlotAvailable`; `slots.status` CHECK thêm `offered`; `server.js` khởi động sweeper. | **New:** service waiting-list riêng, hạ tầng queue + worker, schema riêng/chia sẻ, API gateway nội bộ. **Extend:** monolith phát event ra queue. |
| **Integration Approach** | Gọi hàm trực tiếp trong cùng giao dịch của `appointmentService`/`slotService`. Rủi ro: giao dịch đặt lịch phải gánh thêm thời gian matching. | Sau commit, `appointmentService`/`slotService` phát `SlotAvailable` (gọi hàm in-process) tới `offerService`; sweeper chạy độc lập với request. Tích hợp hoàn toàn trong 1 tiến trình Node. | Monolith publish message; worker tiêu thụ, gọi ngược API nội bộ để tạo appointment. Hai tiến trình, hai vòng đời triển khai. |
| **Requirement (US/AC/BR)** | US-01/03/04/05/07/08/09; BR-13/14/16/18/20/22. **Yếu ở BR-17/19** (timeout không đúng hạn). | Toàn bộ US trong phạm vi; BR-13→24, đặc biệt **đáp ứng BR-16/17/19** (một offer/slot + timeout gần thời gian thực). | Toàn bộ US; BR-13→24; mạnh nhất về throughput/độ trễ khi quy mô lớn. |
| **Trade-off** | Ít máy móc nhất, giữ đúng ràng buộc "không tác vụ nền"; nhưng offer timeout **không thời gian thực** — chỉ tiến khi có gì đó "chạm" hệ thống → rủi ro mục tiêu giảm thời gian điều phối (RR-11). Matching trong giao dịch đặt lịch làm giao dịch dài hơn. | Thêm đúng **một timer** và **một trạng thái slot**; đổi lại timeout đúng hạn + semantics giữ chỗ rõ ràng. Cần xử lý **crash-recovery cho offer in-flight** (giải bằng DB-as-state + reconcile khởi động). | Tối đa decoupling/scalability; nhưng **vi phạm giới hạn 2 dependency** (ADR-001), thêm hạ tầng + gánh nặng vận hành vượt xa phạm vi MVP (đồng quan điểm ADR-004: "hàng đợi tuần tự… quá nặng"). |
| **Risk / Assumption** | BR-17 timeout kém chính xác có thể khiến slot bị "treo" ở `offered`/pending lâu nếu không ai đọc. Giả định lưu lượng thấp (đúng ở MVP). | `setInterval` phải chịu được tiến trình không có `restart:` (context 06 §5) → reconcile khi khởi động. Giả định một instance (monolith đơn) — đúng với hiện trạng. | Giả định nhu cầu quy mô lớn chưa có bằng chứng ở case study. Over-engineered cho 6 bảng / 16 endpoint. Chi phí học + vận hành cao cho workshop. |

## Ghi chú tích hợp chi tiết (tham chiếu thành phần hiện có)

- **Option A:** `appointmentService.cancelAppointment` sau khi đổi slot → `available` sẽ gọi `offerService.matchAndOffer(slotId)` **trong cùng transaction** trước `commit`. Hết hạn offer suy ra tại `GET /api/my-offers` và tại thời điểm slot-free kế tiếp. Không đụng `server.js` khởi động.
- **Option B (đề xuất):** `cancelAppointment`/`updateSlot` **sau commit** phát `SlotAvailable` → `offerService` mở transaction riêng: FOR UPDATE slot (id tăng dần), đặt slot `offered`, tạo `offers(status='pending', expires_at=now()+BR17)`, ghi `notifications`. `expirySweeper` (`setInterval` trong `server.js`, sau `seed`) quét offer quá hạn → `expired` + advance. Accept dùng lại `bookAppointment` (slot `offered → booked`).
- **Option C:** monolith chỉ còn CRUD waiting list; `SlotAvailable` publish ra queue; worker riêng chạy matching + đặt delayed job cho timeout; worker gọi API nội bộ `POST /api/offers/:id/...`. Cần thêm Redis + thư viện queue vào dependency.

## Human Checkpoint
- [ ] Các phương án có **thực sự khác nhau về architectural approach** không? (A: không nền/lazy; B: in-process timer + trạng thái slot mới; C: service tách + queue)
- [ ] Mỗi phương án có giải quyết các Requirement quan trọng không? (đặc biệt BR-17/19 timeout)
- [ ] AI có bỏ sót khả năng **Reuse** thành phần hiện tại không?
- [ ] Có component/service mới nào được tạo ra nhưng chưa thực sự cần thiết không? (Option C)
- [ ] Có phương án nào gây thay đổi quá lớn so với Requirement không?
- [ ] Assumption/Open Question nào có thể làm thay đổi tính khả thi? (Q4, Q8, số instance triển khai)
