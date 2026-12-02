# Design Context — Dynamic Appointment Rescheduling & Waiting List Management

> **Nguồn:** WB-2 "1.docx", Day 2 – **Activity 2: AI-Driven Architecture and System Design**.
> **Đầu vào:** Prioritized Requirement Package (Activity 1) tại `wb2/act1-requirement-package/` + Current System Context tại `medbook-speckit/medbook/context/boi-canh-chung/` và `medbook-speckit/medbook/doc/adr/`.
> **Vai trò AI:** Software Architect. **Đầu ra:** Architecture Blueprint (gói tài liệu dưới đây).
> **Nguyên tắc:** chỉ dùng thông tin có trong Requirement Context + Current System Context; ưu tiên **Reuse → Extend → New**; mọi quyết định thiết kế truy vết được về Requirement/AC/Business Rule; mọi tham chiếu BR-13…BR-24 đều là **`Proposed – cần xác nhận`**; thiếu thông tin đánh dấu **"Cần xác nhận"**.

File này là điểm vào (entry point) của Activity 2 và thực hiện bước **Context Engineering** mà WB-2 yêu cầu: lựa chọn **Task-specific Context** — chỉ những lát cắt thông tin liên quan trực tiếp tới chức năng — thay vì đưa toàn bộ Requirement Context vào mọi tác vụ.

---

## 1. Chỉ mục gói Architecture Blueprint

| File | Bước WB-2 Activity 2 | Nội dung |
| --- | --- | --- |
| `00-DesignContext.md` | (Entry) | Task-specific Context + chỉ mục gói |
| `01-ImpactAnalysis.md` | Bước 1 | Impact Analysis matrix (requirement → component/API/data) |
| `02-ArchitectureAlternatives.md` | Bước 2 | 03 phương án kiến trúc (A, B, C) |
| `03-ArchitectureDecision.md` | Bước 3 | Đánh giá + phản biện + Trade-off Matrix + Architecture Decision |
| `04-ComponentDesign.md` | Bước 4 – Structural View | Thành phần, trách nhiệm |
| `05-InteractionFlow.md` | Bước 4 – Interaction View | Luồng tương tác chính + ngoại lệ |
| `06-ApiEventCatalogue.md` | Bước 4 – (API/Event) | API mới + Internal Events |
| `07-DataModel.md` | Bước 4 – Data & State View | Entity Reuse/Extend/New |
| `08-StateTransition.md` | Bước 4 – Data & State View | State machine + consistency/concurrency |
| `09-SecurityReliabilityReview.md` | Bước 5.1 | Security & Reliability Review (Top Risk Review) |
| `10-RequirementTraceability.md` | Bước 5.2 | Requirement Traceability Matrix |
| `README.md` | (Handoff) | Chỉ mục + bàn giao Design Context cho Activity kế tiếp |

## 2. Quyết định kiến trúc đã chốt (Locked Decisions)

Ba quyết định load-bearing đã được xác nhận; chúng định hình toàn bộ component / API / data model / state machine phía sau. Được ghi nhận như **trade-off đã chấp nhận**, không phải Open Question.

| ID | Quyết định | Hệ quả chính |
| --- | --- | --- |
| **D1** | Phương án kiến trúc được chọn = **Option B** (monolith in-process, DB-as-state + sweeper hết hạn trong tiến trình). Vẫn mô tả đủ 3 phương án A/B/C. | Giữ monolith phân lớp hiện có; không thêm service/queue ngoài. |
| **D2** | Cơ chế hết hạn offer (BR-17 "30 phút") = **một `setInterval` sweeper nhẹ trong tiến trình + lazy expiry check** mỗi khi đọc/accept offer. Không dùng cron/queue ngoài. | Timeout gần thời gian thực; thêm đúng 01 timer; cần reconcile khi khởi động lại. |
| **D3** | Thêm trạng thái slot trung gian **`offered`** (giữ chỗ khi có một offer đang chờ) bên cạnh `available`/`booked`. | Đóng khe hở race RR-09 giữa offer và luồng đặt lịch thông thường. |

## 3. Task-specific Context (lát cắt liên quan trực tiếp)

### 3.1. User Stories liên quan (trong phạm vi thiết kế MVP)

| US | Actor | Mức ưu tiên (MoSCoW) | Vai trò trong thiết kế |
| --- | --- | --- | --- |
| US-01 | Patient | Must | Đăng ký vào waiting list |
| US-02 | Patient | Must | Nhận thông báo đề xuất |
| US-03 | Patient | Must | Chấp nhận (accept) đề xuất |
| US-04 | Patient | Must | Từ chối (decline) đề xuất |
| US-05 | Patient | Should | Tự rút khỏi waiting list |
| US-07 | Medical Staff | Must | Hệ thống tự động đề xuất bệnh nhân (lõi) |
| US-08 | Medical Staff | Must | Xem toàn bộ waiting list |
| US-09 | Medical Staff | Should | Gán thủ công slot cho bệnh nhân |

> Hoãn ngoài MVP cốt lõi: **US-06** (Could – xem trạng thái hàng chờ), **US-10** (Should – staff thêm/xoá hộ), **US-11** (Could – cảnh báo offer thất bại nhiều lần). Vẫn được thiết kế để tương thích nhưng không bắt buộc hiện thực ở bản này.

### 3.2. Acceptance Criteria liên quan

- **US-07**: AC-01 (happy), AC-02 (cùng ưu tiên → FIFO), AC-03 (không có bệnh nhân phù hợp), AC-04 (decline → kế tiếp), AC-05 (timeout), AC-06 (slot không còn khả dụng), AC-07 (N/A).
- **US-03**: AC-01 (happy accept), AC-02 (trùng giờ → BR-02), AC-03 (lỗi tạo appointment), AC-04 (decline), AC-05 (timeout), AC-06 (conflict 409), AC-07 (offer không hợp lệ/không thuộc về mình).
- **US-09**: AC-01 (happy assign), AC-02 (gán ngoài danh sách), AC-03 (slot bị xoá), AC-04 (từ chối ngoài hệ thống), AC-05 (N/A – đồng bộ), AC-06 (conflict 409), AC-07 (dữ liệu không hợp lệ).

### 3.3. Business Rules liên quan

**Hiện có (không được vi phạm):** BR-02 (không đặt 2 lịch trùng giờ), BR-03 (một slot tối đa một bệnh nhân), BR-05 (nhân viên đổi lịch), BR-07 (chỉ đặt slot "available", trùng → 409), BR-08 (đặt: appointment/slot = "booked"; huỷ: appointment "cancelled", slot "available"), BR-09 (bệnh nhân chỉ huỷ của mình; staff huỷ bất kỳ), BR-11 (không mở lại slot đang có lịch hoạt động), BR-12 (2 vai trò: patient, staff).

**Đề xuất mới (`Proposed – cần xác nhận`):** BR-13 (đăng ký waiting list), BR-14 (tìm bệnh nhân phù hợp khi slot available), BR-15 (ưu tiên: khẩn cấp → FIFO), BR-16 (mỗi thời điểm 1 offer/slot), BR-17 (30 phút – **Cần xác nhận**), BR-18 (decline → kế tiếp), BR-19 (timeout → kế tiếp), BR-20 (accept → tạo appointment theo BR-07/08), BR-21 (quyền Medical Staff xem/thêm/xoá/gán), BR-22 (tự rút), BR-23 (thông báo – kênh **Cần xác nhận**), BR-24 (bảo mật waiting list).

### 3.4. Thành phần hệ thống hiện có liên quan (ứng viên Reuse)

| Thành phần | Nguồn | Giá trị tái sử dụng |
| --- | --- | --- |
| `appointmentService.bookAppointment` | `services/appointmentService.js:14–33` | Mẫu giao dịch `begin → FOR UPDATE slot → kiểm tra → ghi → commit`; tái dùng cho **accept offer** và **gán thủ công** |
| `appointmentService.cancelAppointment` | như trên | Điểm phát sinh slot "available" → cần **Extend** để kích hoạt matching |
| `slotService.updateSlot` / `slotRepository` | `services/slotService.js`, `repositories/slotRepository.js` | Đổi trạng thái slot; **Extend** để hỗ trợ `offered` và phát sự kiện khi mở lại slot |
| `appointmentRepository` | `repositories/appointmentRepository.js` | `create`, `findForUpdate`, `countActiveBySlot`, mẫu câu lệnh có điều kiện `update … where status=… returning id` |
| `middleware/demoAuth`, `middleware/requireRole` | `middleware/*` | Xác thực header + chặn theo vai trò (BR-12/BR-24) |
| Frontend `medbook:reload`, `escapeHtml`, `toast` | `public/js/main.js:139`, `api.js` | Làm mới danh sách sau thao tác; chống chèn HTML; thông báo UI |

### 3.5. Dữ liệu hiện có liên quan

`patients`, `doctors`, `specializations`, `slots` (status CHECK `in ('available','booked')`), `appointments` (CHECK `in ('booked','confirmed','cancelled')`). **Bất biến sống còn:** chỉ mục duy nhất từng phần `one_active_appointment_per_slot on appointments(slot_id) where status in ('booked','confirmed')`.

### 3.6. Ràng buộc kỹ thuật / tổ chức

- Chỉ **2 vai trò đăng nhập** (BR-12); không thêm role mới — Medical Staff đảm nhiệm quản trị waiting list (Q2).
- Chỉ **2 dependency runtime**: `express`, `pg` (không ORM – ADR-001). Phương án mới nên tôn trọng giới hạn này.
- **Không có hạ tầng thông báo** (in-app/email/SMS) ở hiện trạng; kênh thông báo là Open Question (Q8/BR-23).
- **Không có tác vụ nền** ở hiện trạng; `docker-compose` không đặt `restart:` cho `app` (context 06 §5, F-6).
- Phải tuân thủ hợp đồng API hiện có (context 05): success `{data}`, error `{error}`, header `X-Demo-User-Id`, bảng mã lỗi hiện dùng.
- Kiến trúc phân lớp Route → Service → Repository, "service không gọi service" (ADR-006, context 06 §4).

### 3.7. Open Questions / Assumptions mang theo từ Requirement Review

| Mã | Nội dung | Trạng thái |
| --- | --- | --- |
| Q4 | Giá trị timeout 30 phút (BR-17) | Cần xác nhận |
| Q8 | Kênh thông báo (in-app/email/SMS) (BR-23) | Cần xác nhận |
| RR-03 | Định dạng "khoảng thời gian mong muốn" (BR-13) | Cần xác nhận (mô hình hoá là date range, xem `07-DataModel.md`) |
| RR-07 | Waiting-list entry tự hết hạn khi quá hạn mong muốn | Cần xác nhận |
| RR-12 | Ai được gắn nhãn "khẩn cấp", kiểm soát/audit | Cần xác nhận (ảnh hưởng BR-15) |
| RR-04 | Trade-off tốc độ lấp slot của cơ chế offer tuần tự (BR-16/17) | Đã ghi nhận trong `03`/`09` |
| RR-09 | Thiếu trạng thái slot trung gian khi giữ chỗ | Đã xử lý bằng D3 (`offered`) |
| RR-11 | Thiếu NFR (độ trễ, crash recovery, throughput) | Đã xử lý trong `08`/`09` |
