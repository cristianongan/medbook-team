# Business Rules — Dynamic Appointment Rescheduling & Waiting List Management

> Nguồn: WB-2 "1.docx", Bước 2 (Requirement Clarification). AI đóng vai trò Senior Business Analyst.
> Nguyên tắc: không tự ý tạo Business Rule mới mà không đánh dấu nguồn gốc; mọi quyết định mới đều là **đề xuất của AI**, Status = `Proposed` (không ghi `Answered`), chờ Human xác nhận.

## 1. Business Rules hiện có (không được vi phạm)

| ID | Nội dung | Nguồn gốc |
|---|---|---|
| BR-01 | Một lịch khám chỉ thuộc 1 bác sĩ. | Hiện có |
| BR-02 | Một bệnh nhân không được đặt hai lịch trùng giờ. | Hiện có |
| BR-03 | Một slot tối đa một bệnh nhân. | Hiện có |
| BR-04 | Lịch đã xác nhận phải thông báo cho bác sĩ. | Hiện có |
| BR-05 | Nhân viên có thể đổi lịch. | Hiện có |
| BR-06 | Bệnh nhân chỉ có thể huỷ lịch (không tự xác nhận). | Hiện có |
| BR-07 | Chỉ đặt được slot đang "available"; slot đã đặt bị từ chối (lỗi 409). | Hiện có |
| BR-08 | Đặt lịch thành công: appointment="booked", slot="booked". Huỷ lịch: appointment="cancelled", slot trở lại "available". | Hiện có |
| BR-09 | Bệnh nhân chỉ được huỷ lịch của chính mình; nhân viên được huỷ lịch của bất kỳ bệnh nhân nào. | Hiện có |
| BR-10 | Chỉ nhân viên mới xác nhận lịch (booked→confirmed); không thao tác trên lịch "cancelled" (trạng thái cuối). | Hiện có |
| BR-11 | Không mở lại (available) slot đang còn lịch hẹn hoạt động; muốn giải phóng slot phải huỷ lịch. | Hiện có |
| BR-12 | Hệ thống chỉ có 2 vai trò: patient, staff; bác sĩ là dữ liệu, không đăng nhập. | Hiện có |

## 2. Requirement Clarification Log

Vì hoạt động đang chạy không tương tác (không có BA/stakeholder trả lời trực tiếp), AI đề xuất câu trả lời hợp lý cho từng câu hỏi. Mọi câu trả lời đều ghi **Status = Proposed** và cần Human xác nhận trước khi dùng để xây dựng User Stories/Acceptance Criteria chính thức.

| ID | Thông tin còn thiếu | Câu hỏi cần làm rõ | Stakeholder | Đề xuất của AI (cần Human xác nhận) | Status |
|---|---|---|---|---|---|
| Q1 | Quy tắc lựa chọn bệnh nhân | Khi có slot trống, bệnh nhân nào trong waiting list được ưu tiên đề xuất trước? | Medical Staff / Business Owner | Ưu tiên theo (1) mức độ khẩn cấp nếu được gắn nhãn, (2) thời điểm đăng ký vào waiting list sớm hơn (FIFO) khi cùng mức ưu tiên. | Proposed |
| Q2 | Quyền và trách nhiệm actor | Có cần thêm vai trò System Administrator để cấu hình waiting list (thời gian chờ, quy tắc ưu tiên) hay Medical Staff đảm nhiệm luôn? | Business Owner / IT | Giữ nguyên 2 vai trò hiện có (patient, staff — BR-12); Medical Staff đảm nhiệm cấu hình và vận hành waiting list, không thêm vai trò mới trừ khi có yêu cầu khác. | Proposed |
| Q3 | Cơ chế phản hồi của bệnh nhân | Bệnh nhân phản hồi đề xuất (accept/decline) bằng cách nào? | Patient / Product Owner | Bệnh nhân phản hồi qua tài khoản patient hiện có trên hệ thống (tương tự cơ chế huỷ lịch hiện tại), không qua kênh ngoài hệ thống (SMS link, v.v.). | Proposed |
| Q4 | Thời gian chờ phản hồi | Bệnh nhân có bao nhiêu thời gian để phản hồi một đề xuất trước khi hệ thống coi là hết hạn? | Business Owner | 30 phút kể từ khi gửi đề xuất (con số minh hoạ — **cần xác nhận với bệnh viện**, có thể khác theo chính sách vận hành thực tế). | Proposed |
| Q5 | Nhiều bệnh nhân cùng mức ưu tiên | Khi nhiều bệnh nhân có cùng mức ưu tiên (ví dụ cùng mức khẩn cấp), ai được chọn trước? | Medical Staff | Sắp xếp theo thời gian đăng ký vào waiting list sớm hơn (FIFO) trong cùng nhóm ưu tiên. | Proposed |
| Q6 | Nhiều khung giờ cùng khả dụng | Khi có nhiều slot trống cùng phù hợp với một bệnh nhân, hệ thống đề xuất khung giờ nào? | Patient / Medical Staff | Đề xuất khung giờ sớm nhất phù hợp với mong muốn đã đăng ký của bệnh nhân (bác sĩ/chuyên khoa, khoảng ngày); nếu vẫn còn nhiều lựa chọn tương đương, Medical Staff quyết định thủ công. | Proposed |
| Q7 | Xung đột lịch | Nếu một bệnh nhân trong waiting list đã có lịch khác trùng giờ với slot sắp được đề xuất thì xử lý thế nào? | Medical Staff / IT | Áp dụng BR-02 hiện có: hệ thống kiểm tra trùng giờ trước khi gửi đề xuất và loại bệnh nhân có xung đột khỏi danh sách được đề xuất cho slot đó. | Proposed |
| Q8 | Kênh thông báo | Thông báo đề xuất/hết hạn/xác nhận gửi qua kênh nào (in-app, email, SMS)? | IT / Product Owner | Sử dụng lại kênh thông báo hiện có của hệ thống cho cả 3 trường hợp (đề xuất mới, offer hết hạn, xác nhận đặt lịch). **Open Question**: case study không mô tả cụ thể kênh thông báo hiện tại là gì. | Proposed |
| Q9 | Ngoại lệ vận hành | Khi bác sĩ huỷ nhiều slot cùng lúc (vd. nghỉ cả buổi), hệ thống xử lý hàng loạt như thế nào? Bệnh nhân có thể tự rút khỏi waiting list không? | Medical Staff | Bệnh nhân có thể tự rút khỏi waiting list bất cứ lúc nào; khi nhiều slot trống phát sinh cùng lúc, hệ thống xử lý tuần tự từng slot theo quy tắc ưu tiên ở Q1/Q5. | Proposed |
| Q10 | Quyền riêng tư & bảo mật | Ai được phép xem/truy cập dữ liệu waiting list của một bệnh nhân? | Security / Compliance | Áp dụng chính sách bảo mật hiện có cho dữ liệu patient/appointment: chỉ chính bệnh nhân đó và Medical Staff được truy cập. **Open Question**: case study chưa mô tả chi tiết chính sách bảo mật/privacy hiện hành. | Proposed |
| Q11 | Tiêu chí đánh giá thành công | Thành công của chức năng được đo lường cụ thể bằng chỉ số nào? | Business Owner | (a) % slot được lấp lại trong khoảng thời gian quy định sau khi huỷ/đổi lịch; (b) thời gian trung bình điều phối giảm so với quy trình thủ công; (c) tỷ lệ bệnh nhân trong waiting list được xếp lịch thành công. | Proposed |
| Q12 | Cách đăng ký vào waiting list | Bệnh nhân chủ động đăng ký vào waiting list khi nào? | Patient / Medical Staff | Bệnh nhân đăng ký khi tìm bác sĩ nhưng không có slot phù hợp, hoặc ngay sau khi tự huỷ lịch của chính mình. | Proposed |
| Q13 | Số lượng offer gửi đồng thời | Khi có 1 slot trống, hệ thống gửi đề xuất cho 1 bệnh nhân tại một thời điểm hay nhiều bệnh nhân cùng lúc (ai xác nhận trước được)? | Medical Staff / Product Owner | Gửi tuần tự cho 1 bệnh nhân có ưu tiên cao nhất tại một thời điểm (giữ công bằng theo thứ tự ưu tiên); nếu từ chối/hết hạn mới chuyển sang người kế tiếp. **Open Question**: đây là quyết định nghiệp vụ quan trọng ảnh hưởng tới tốc độ lấp đầy slot và độ công bằng, cần Human cân nhắc so với phương án gửi đồng thời nhiều người. | Proposed |

## 3. Business Rules mới được đề xuất cho Waiting List (dựa trên đề xuất ở Clarification Log)

Tất cả các rule dưới đây là **đề xuất mới — cần xác nhận**, chỉ được coi là chính thức sau khi Human phê duyệt.

| ID | Nội dung | Nguồn gốc | Căn cứ |
|---|---|---|---|
| BR-13 | Bệnh nhân đăng ký vào waiting list cho một bác sĩ/chuyên khoa và khoảng thời gian mong muốn. | Đề xuất mới – cần xác nhận | Q12 |
| BR-14 | Khi một slot chuyển về "available" (do huỷ/đổi lịch), hệ thống tự động tìm trong waiting list các bệnh nhân phù hợp (cùng bác sĩ/chuyên khoa, khoảng thời gian mong muốn, không xung đột lịch). | Đề xuất mới – cần xác nhận | Q1, Q7 |
| BR-15 | Thứ tự ưu tiên đề xuất: mức độ khẩn cấp (nếu có) trước, sau đó theo thời gian đăng ký vào waiting list (FIFO). | Đề xuất mới – cần xác nhận | Q1, Q5 |
| BR-16 | Tại một thời điểm, hệ thống chỉ gửi đề xuất (offer) slot cho một bệnh nhân có thứ tự ưu tiên cao nhất; không gửi đồng thời cho nhiều bệnh nhân. | Đề xuất mới – cần xác nhận | Q13 |
| BR-17 | Bệnh nhân có 30 phút kể từ khi nhận đề xuất để phản hồi (accept/decline); quá thời gian này offer tự động coi là hết hạn. | Đề xuất mới – cần xác nhận | Q4 |
| BR-18 | Nếu bệnh nhân từ chối (decline) đề xuất, hệ thống tự động gửi đề xuất cho bệnh nhân tiếp theo trong danh sách ưu tiên. | Đề xuất mới – cần xác nhận | Q1, Q13 |
| BR-19 | Nếu bệnh nhân không phản hồi trong thời gian quy định (timeout), hệ thống coi như từ chối và chuyển đề xuất cho bệnh nhân kế tiếp. | Đề xuất mới – cần xác nhận | Q4, Q13 |
| BR-20 | Nếu bệnh nhân chấp nhận (accept) đề xuất, hệ thống tạo appointment mới áp dụng BR-07/BR-08 hiện có (appointment="booked", slot="booked") và gỡ bệnh nhân khỏi waiting list cho slot đó. | Đề xuất mới – cần xác nhận | Q3, kết hợp BR-07/BR-08 hiện có |
| BR-21 | Medical Staff có quyền xem, thêm, xoá bệnh nhân khỏi waiting list theo yêu cầu (vd. qua điện thoại), và gán thủ công slot trống cho một bệnh nhân bất kỳ bất cứ lúc nào (nhất quán với BR-05). | Đề xuất mới – cần xác nhận | Q2, Q9 |
| BR-22 | Bệnh nhân có thể tự rút khỏi waiting list bất cứ lúc nào. | Đề xuất mới – cần xác nhận | Q9 |
| BR-23 | Hệ thống gửi thông báo cho bệnh nhân khi có đề xuất mới và khi đề xuất hết hạn; gửi thông báo cho Medical Staff khi cần can thiệp thủ công. | Đề xuất mới – cần xác nhận | Q8 |
| BR-24 | Dữ liệu waiting list chỉ được truy cập bởi chính bệnh nhân liên quan và Medical Staff, theo cùng chính sách bảo mật với dữ liệu patient/appointment hiện có. | Đề xuất mới – cần xác nhận | Q10 |

## Human Checkpoint
- [ ] Review và hoàn thiện Requirement Clarification Log.
- [ ] Bổ sung câu hỏi còn thiếu, loại bỏ câu hỏi không phù hợp.
- [ ] Xác định đúng stakeholder và thu thập Answer/Decision chính thức (thay thế các đề xuất `Proposed`).
- [ ] Phê duyệt các Business Rule mới (BR-13 → BR-24) trước khi dùng làm căn cứ cho User Stories/Acceptance Criteria.
