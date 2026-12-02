# Bước 5.1 — Security and Reliability Review

> **Nguồn:** WB-2 Activity 2, Bước 5.1 (Security and Reliability Review). AI phát hiện rủi ro + đề xuất mitigation; **Human xác nhận mức độ, chấp nhận/từ chối, chọn biện pháp**.
> **Input:** Requirement Context (BR, AC, yêu cầu Security/Reliability) + Design Context (`03`–`08`).
> **Không thay đổi Business Rules;** thiếu thông tin ghi rõ Open Question.

Review theo bốn góc nhìn WB-2: (1) Security & Privacy; (2) Concurrency & Data Consistency; (3) Failure Handling & Recovery; (4) Business Risks.

## Top Risk Review

| Tình huống rủi ro | Thành phần/luồng | Tác động | Mitigation đề xuất | Human cần quyết định? |
| --- | --- | --- | --- | --- |
| **[Bắt buộc 1] Hai bệnh nhân accept cùng một slot gần như đồng thời** | `offerService.accept` → `bookAppointment` | Có thể tạo 2 appointment active/slot | FOR UPDATE slot (id tăng dần) + `one_active_appointment_per_slot` + `one_pending_offer_per_slot`: đúng một 201, cái còn lại 409 `Khung giờ đã được đặt`; offer thua → `superseded` (ADR-004 reuse) | Không — đã có cơ chế; chỉ cần xác nhận chấp nhận trải nghiệm 409 |
| **[Bắt buộc 2] Notification gửi thất bại nhưng offer vẫn đếm giờ** | `notificationService`, `offers.expires_at` | Bệnh nhân không biết có offer → hết hạn oan; hoặc double-send | `expires_at` trong DB là nguồn sự thật (không phụ thuộc notification); ghi `notifications.status='failed'` + retry; cảnh báo staff can thiệp (BR-23); cân nhắc nới timeout nếu gửi lỗi | **Có** — chọn kênh thông báo (Q8), chính sách retry, có nới hạn khi gửi lỗi không |
| **[Bắt buộc 3] Bệnh nhân accept sau khi offer đã hết hạn** | `offerService.accept`, `expirySweeper`/lazy | Đặt lịch vào slot đã nhường người khác | Kiểm trạng thái offer trong giao dịch: nếu `expired`/`superseded` → **410 `Đề xuất đã hết hạn`**, không tạo appointment; queue đã advance (BR-19) | Không — hành vi xác định; xác nhận mã 410 |
| **Rò rỉ thông tin nhạy cảm qua kênh thông báo** | `notificationService`, BR-24 | Nội dung lộ chuyên khoa (vd. sản/tâm thần) cho người không phải chủ tài khoản nếu gửi email/SMS ra ngoài | Thiết kế channel-agnostic; in-app mặc định; nếu ra ngoài hệ thống, giảm thiểu nội dung (không nêu chuyên khoa); áp BR-24 (chỉ chủ sở hữu + staff) | **Có** — kênh (Q8) + mức tối giản nội dung (RR-10) |
| **Truy cập trái phép dữ liệu waiting list/offer** | routes mới, `demoAuth`/`requireRole` | Bệnh nhân khác xem/đổi offer không thuộc về mình | Kiểm quyền sở hữu trong service (mẫu `cancelAppointment`, BR-09); `GET /api/my-offers`/`waiting-list/me` chỉ trả dữ liệu của chính mình; staff-only cho danh sách đầy đủ (BR-21/24) | Không — áp chính sách hiện có |
| **Thiên vị khi gắn nhãn "khẩn cấp"** | `waiting_list.urgency`, BR-15 | Nhân viên ưu ái người quen → sai thứ tự công bằng FIFO | Giới hạn ai được set `urgency` (vd. theo chỉ định bác sĩ, không tuỳ ý staff); ghi audit việc gắn nhãn | **Có** — ai gắn nhãn, tiêu chí, có audit không (RR-12) |
| **Offer tuần tự chậm lấp slot trong cao điểm** | `offerService` (BR-16/17) | 3–4 người liên tiếp decline/timeout → slot treo 1.5–2h, có thể chậm hơn thủ công | Chấp nhận ở MVP; theo dõi chỉ số; đường nâng cấp: gửi song song N người "ai accept trước" (Q13) hoặc rút ngắn timeout | **Có** — chấp nhận rủi ro RR-04 hay chuyển sang gửi song song |
| **Mất/kẹt offer in-flight khi tiến trình restart** | `expirySweeper`, không có `restart:` | Offer `pending` quá hạn không được advance tới khi có người khởi động lại | Reconcile khi khởi động (quét pending quá hạn); khuyến nghị thêm `restart: unless-stopped` ở triển khai (ngoài blueprint) | **Có** — bổ sung restart policy không |
| **Waiting-list "chết" tích tụ** | `waiting_list`, RR-07 | Entry quá `desired_date_to` vẫn `active` → nhiễu matching + sai FIFO | Tự chuyển `expired` khi quá hạn + (tuỳ chọn) thông báo | **Có** — có tự hết hạn entry không (RR-07) |
| **Idempotency accept/expire** | `offerService` | Double accept / double expire | `update … where status='pending' returning id`; không dòng ⇒ bỏ qua (xem `08` §4) | Không — đã thiết kế |

## Ghi chú theo góc nhìn

- **Security & Privacy:** tái dùng mô hình phân quyền hiện có (header + `requireRole` + kiểm sở hữu trong service). Điểm mới cần quyết định: kênh thông báo (Q8) và tối giản nội dung nhạy cảm (RR-10/BR-24). Lưu ý nền tảng: hệ hiện lưu mật khẩu demo không băm (ADR-002) — **không** mở rộng rủi ro này, nhưng cũng không khắc phục trong phạm vi chức năng.
- **Concurrency & Data Consistency:** hai chỉ mục duy nhất từng phần (`one_active_appointment_per_slot` reuse, `one_pending_offer_per_slot` mới) + FOR UPDATE + thứ tự khoá theo id là xương sống tính đúng đắn.
- **Failure Handling & Recovery:** DB-as-state + reconcile khởi động (xem `08` §5); khuyến nghị restart policy.
- **Business Risks:** RR-04 (tốc độ lấp slot) và RR-12 (công bằng gắn nhãn) là hai quyết định nghiệp vụ Human phải chốt.

> **Không Business Rule nào bị thay đổi trong review này.** Các điểm thiếu thông tin được nêu là Open Question (Q4, Q8, RR-04, RR-07, RR-12).
