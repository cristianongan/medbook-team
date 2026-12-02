# Business Problem Canvas — Dynamic Appointment Rescheduling & Waiting List Management

> Nguồn: WB-2 "1.docx", Day 2 – Activity 1 – AI-Driven Requirement Discovery, Bước 1 (Build Business Context).
> Vai trò AI: Business Analyst. Bước này **không** sinh User Story hay đề xuất giải pháp kỹ thuật — chỉ tổng hợp bài toán nghiệp vụ.
> Nguyên tắc: chỉ dùng thông tin có trong case study được giao; nội dung chưa đủ căn cứ được đánh dấu **"Cần xác nhận"**.

## 1. Tóm tắt quy trình hiện tại liên quan

**Quy trình đặt lịch (hiện có):**
Bệnh nhân tìm bác sĩ → Chọn ngày khám → Đặt lịch → Hệ thống kiểm tra → Xác nhận → Thông báo.

**Quy trình huỷ lịch (hiện có – sẽ bị thay thế một phần bởi chức năng mới):**
Bệnh nhân huỷ lịch → Slot trống → Nhân viên gọi điện → Tìm bệnh nhân khác → Đổi lịch → Thông báo.
Đây là quy trình **thủ công**: nhân viên phải tự rà soát danh sách chờ, so sánh từng bệnh nhân, liên hệ từng người, xử lý phản hồi và cập nhật lịch.

**Actors hiện có:** Patient, Medical Staff (2 vai trò đăng nhập duy nhất). Doctor là dữ liệu (specialization, lịch làm việc), **không đăng nhập** vào hệ thống (BR-12).

## 2. Business Problem Canvas

### Business Problem
Trong giai đoạn cao điểm, lịch khám thường xuyên thay đổi (bệnh nhân huỷ lịch, bác sĩ đổi lịch làm việc, bệnh viện điều chỉnh kế hoạch) → tạo ra nhiều slot trống trong khi vẫn còn bệnh nhân đang chờ được khám. Quy trình xử lý slot trống hiện tại hoàn toàn thủ công: nhân viên phải rà soát danh sách chờ, so sánh từng bệnh nhân, liên hệ từng người, xử lý phản hồi, rồi mới cập nhật lịch.

### Pain Points
Theo actor (một số pain point không được case study tách riêng theo actor → đánh dấu rõ):

| Actor | Pain Point | Căn cứ |
|---|---|---|
| Patient | Slot khám bị bỏ trống dù bệnh nhân đang chờ khám; phải chờ lâu hơn cần thiết | Case study |
| Medical Staff | Phải thủ công rà soát danh sách chờ, liên hệ từng bệnh nhân; khối lượng công việc tăng; dễ sai sót khi điều phối | Case study |
| Doctor | Ảnh hưởng gián tiếp do khung giờ khám bị bỏ trống, giảm hiệu suất sử dụng thời gian khám | **Cần xác nhận** — case study không mô tả pain point riêng của bác sĩ |
| Bệnh viện (tổ chức) | Chất lượng dịch vụ không ổn định do điều phối thủ công, thiếu nhất quán | Case study |

### Business Goal
Xây dựng chức năng "Dynamic Appointment Rescheduling & Waiting List Management" để:
- Tự động xác định bệnh nhân phù hợp
- Đề xuất khung giờ khám phù hợp
- Giảm thời gian điều phối
- Tăng tỷ lệ sử dụng lịch khám
- Cải thiện trải nghiệm bệnh nhân

### Stakeholders
- **Patient** — người chờ khám, chịu ảnh hưởng trực tiếp từ slot trống/chờ đợi.
- **Medical Staff** — người vận hành quy trình điều phối hiện tại, sẽ là người dùng chính của chức năng mới.
- **Doctor** — dữ liệu lịch làm việc, chịu ảnh hưởng gián tiếp, phải được thông báo khi lịch được xác nhận (BR-04).
- **Bệnh viện / Business Owner** — đơn vị đặt ra Business Goal, chịu trách nhiệm phê duyệt phạm vi và tiêu chí thành công.
- **IT/Development Team** — triển khai chức năng trên hệ thống MedBook hiện có.
- **System Administrator** — **Cần xác nhận**: case study hiện chỉ mô tả 2 vai trò đăng nhập (patient, staff – BR-12); chưa rõ có cần vai trò quản trị riêng cho việc cấu hình waiting list hay không.

### Expected Value
Tự động hoá việc phát hiện slot trống và ghép nối với bệnh nhân đang chờ, thay thế quy trình gọi điện thủ công; giảm tải cho nhân viên, giảm thời gian chờ của bệnh nhân, tăng tỷ lệ lấp đầy slot, và ổn định chất lượng điều phối.

### In Scope
- Phát hiện slot trống phát sinh từ huỷ lịch / đổi lịch làm việc bác sĩ / điều chỉnh kế hoạch bệnh viện.
- Quản lý danh sách bệnh nhân đang chờ (waiting list) theo bác sĩ/chuyên khoa.
- Tự động xác định và đề xuất (offer) bệnh nhân phù hợp khi có slot trống.
- Nhận và xử lý phản hồi của bệnh nhân (chấp nhận/từ chối) đối với đề xuất.
- Xử lý trường hợp bệnh nhân không phản hồi kịp thời.
- Cho phép Medical Staff can thiệp thủ công (xem danh sách chờ, gán slot thủ công, thêm/xoá bệnh nhân khỏi danh sách chờ).
- Thông báo liên quan cho bệnh nhân và nhân viên.

### Out of Scope
- Thay đổi quy trình đặt lịch khám ban đầu (booking flow) hiện có.
- Thêm vai trò đăng nhập mới (vd. System Administrator) — trừ khi được Human xác nhận là cần thiết.
- Thanh toán, bảo hiểm, hoặc các tích hợp nghiệp vụ khác ngoài phạm vi lịch khám.
- Các thuật toán dự đoán/machine learning để dự báo khả năng huỷ lịch.
- Giao diện cấu hình nâng cao cho quy tắc ưu tiên/thời gian chờ (có thể là phần việc của phiên bản sau).

*(Phạm vi trên là tổng hợp dựa trên Business Goal và quy trình hiện có; ranh giới chi tiết **cần được Human xác nhận** ở Bước 2 – Requirement Clarification.)*

### Constraints
- Phải tuân thủ toàn bộ 12 Business Rule hiện có của hệ thống MedBook (xem `BusinessRules.md`).
- Hệ thống hiện chỉ có 2 vai trò đăng nhập: patient, staff (BR-12) — chức năng mới phải hoạt động trong giới hạn này trừ khi có quyết định khác.
- Phải tương thích với schema DB hiện có (patients, users, specializations, doctors, slots, appointments) và ràng buộc `one_active_appointment_per_slot`.
- Phải tương thích/mở rộng API REST hiện có (`/api/...`) mà không phá vỡ hợp đồng hiện tại.
- Một slot tối đa một bệnh nhân, chỉ đặt được slot "available" (BR-03, BR-07).

### Success Criteria
**Cần xác nhận** — case study không nêu con số cụ thể. Đề xuất ban đầu của AI (xem thêm Requirement Clarification Log, mục Q11):
- Tỷ lệ slot trống được lấp lại trong một khoảng thời gian quy định sau khi huỷ/đổi lịch.
- Thời gian trung bình điều phối (từ lúc slot trống xuất hiện đến lúc được đặt lại) giảm so với quy trình thủ công hiện tại.
- Tỷ lệ bệnh nhân trong waiting list được xếp lịch thành công.

## 3. Giả định và thông tin còn thiếu (tóm tắt)
Chi tiết đầy đủ được trình bày trong `BusinessRules.md` (Requirement Clarification Log). Các nhóm thông tin còn thiếu chính:
- Quy tắc lựa chọn/ưu tiên bệnh nhân trong waiting list.
- Quyền và trách nhiệm cụ thể của từng actor đối với waiting list.
- Cơ chế và thời gian chờ phản hồi của bệnh nhân.
- Cách xử lý khi nhiều bệnh nhân cùng mức ưu tiên hoặc nhiều khung giờ cùng khả dụng.
- Xung đột lịch, ngoại lệ vận hành, kênh thông báo.
- Yêu cầu về quyền riêng tư/bảo mật dữ liệu waiting list.
- Tiêu chí đo lường thành công cụ thể (số liệu).

## Human Checkpoint (chưa thực hiện — để Human xác nhận)
- [ ] Business Context đã phản ánh đúng bài toán chưa?
- [ ] Có thông tin nghiệp vụ quan trọng nào AI bỏ sót không?
- [ ] Có giả định nào cần xác nhận với stakeholder?
- [ ] Business Problem Canvas đã đủ để chuyển sang Requirement Clarification chưa?
