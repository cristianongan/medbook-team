# User Story Backlog — Dynamic Appointment Rescheduling & Waiting List Management

> Nguồn: WB-2 "1.docx", Bước 3 (Xây dựng User Stories). Dựa trên `BusinessProblem.md` + `BusinessRules.md` (bao gồm cả các Business Rule mới đang ở trạng thái `Proposed`).
> Mỗi User Story: 1 mục tiêu duy nhất, cấu trúc "Là.../Tôi muốn.../Để...", có thể phát triển & kiểm thử độc lập, không tự ý bổ sung Business Rule/giả định chưa xác nhận.

## Ghi chú về nhóm actor

Case study chỉ định nhóm theo actor: Patient, Doctor, Medical Staff, System Administrator. Theo BR-12, hệ thống **chỉ có 2 vai trò đăng nhập: patient, staff**; Doctor là dữ liệu (không đăng nhập) và System Administrator chưa tồn tại trong hệ thống hiện có.

- **Doctor**: không có User Story riêng vì Doctor không tương tác trực tiếp với hệ thống (không đăng nhập). Doctor chỉ xuất hiện như đối tượng được thông báo (đã có trong BR-04 hiện có), không cần User Story mới.
- **System Administrator**: không có User Story vì vai trò này chưa tồn tại trong hệ thống (BR-12, Q2 — Proposed: Medical Staff đảm nhiệm luôn vai trò quản trị waiting list). Đây là điểm **cần Human xác nhận** nếu chức năng mới thực sự cần một vai trò quản trị riêng.

Do đó backlog dưới đây chỉ gồm 2 nhóm actor: **Patient** và **Medical Staff**.

## A. Patient

| ID | Actor | User Story | Business Value | Assumption / Open Question |
|---|---|---|---|---|
| US-01 | Patient | Là Patient, tôi muốn đăng ký vào waiting list cho một bác sĩ/chuyên khoa khi không có slot phù hợp, để được tự động xem xét ngay khi có slot trống phù hợp. | Giảm thời gian bệnh nhân tự kiểm tra lại hệ thống; tăng khả năng được khám sớm hơn. | Dựa trên BR-13 (Proposed). Cách xác định "khoảng thời gian mong muốn" khi đăng ký — **Open Question**. |
| US-02 | Patient | Là Patient, tôi muốn nhận được thông báo khi có slot phù hợp với waiting list của tôi, để tôi có thể quyết định đặt lịch kịp thời. | Không bỏ lỡ cơ hội được khám sớm; cải thiện trải nghiệm bệnh nhân (đúng Business Goal). | Kênh thông báo cụ thể — **Open Question** (Q8, BR-23 Proposed). |
| US-03 | Patient | Là Patient, tôi muốn chấp nhận (accept) đề xuất slot trống, để đặt lịch khám ngay mà không cần thao tác đặt lịch lại từ đầu. | Rút ngắn quy trình đặt lịch; tận dụng slot trống nhanh chóng, tăng tỷ lệ sử dụng lịch khám. | Dựa trên BR-17, BR-20 (Proposed). |
| US-04 | Patient | Là Patient, tôi muốn từ chối (decline) đề xuất slot nếu không phù hợp, để slot được nhường cho bệnh nhân khác trong waiting list. | Giữ cho quy trình điều phối tiếp tục trôi chảy; tránh giữ chỗ không cần thiết. | Việc từ chối có ảnh hưởng tới thứ tự ưu tiên của bệnh nhân trong các lần offer sau hay không — **Open Question**. |
| US-05 | Patient | Là Patient, tôi muốn tự rút khỏi waiting list bất cứ lúc nào, để không tiếp tục nhận đề xuất khi tôi không còn nhu cầu. | Kiểm soát trải nghiệm cá nhân; giảm thông báo không mong muốn. | Dựa trên BR-22 (Proposed). |
| US-06 | Patient | Là Patient, tôi muốn xem trạng thái hiện tại của mình trong waiting list, để biết yêu cầu chờ khám của tôi đang được xử lý. | Minh bạch, giảm lo lắng/khiếu nại từ bệnh nhân. | **Assumption**: chỉ hiển thị trạng thái (đang chờ/đã có đề xuất/đã đặt lịch), không hiển thị thứ hạng cụ thể trong hàng chờ — con số thứ hạng chính xác chưa được xác nhận. |

## B. Medical Staff

| ID | Actor | User Story | Business Value | Assumption / Open Question |
|---|---|---|---|---|
| US-07 | Medical Staff | Là Medical Staff, tôi muốn hệ thống tự động đề xuất bệnh nhân phù hợp từ waiting list khi có slot trống, để không phải rà soát và gọi điện thủ công từng người. | Giá trị cốt lõi của chức năng — thay thế trực tiếp quy trình thủ công hiện tại, giảm tải công việc, giảm sai sót điều phối. | Dựa trên BR-14, BR-15, BR-16 (Proposed). |
| US-08 | Medical Staff | Là Medical Staff, tôi muốn xem toàn bộ danh sách chờ (waiting list) theo bác sĩ/chuyên khoa, để theo dõi tình trạng và can thiệp khi cần. | Minh bạch vận hành; nền tảng để xử lý ngoại lệ. | Không có assumption mới ngoài phạm vi BR-21 (Proposed). |
| US-09 | Medical Staff | Là Medical Staff, tôi muốn chủ động gán (assign) thủ công một slot trống cho một bệnh nhân cụ thể trong waiting list, để xử lý các trường hợp mà cơ chế tự động chưa đề xuất được hoặc cần ưu tiên đặc biệt. | Đảm bảo con người vẫn kiểm soát được các trường hợp ngoại lệ (nhất quán với BR-05 hiện có). | Dựa trên BR-21 (Proposed). |
| US-10 | Medical Staff | Là Medical Staff, tôi muốn thêm hoặc xoá một bệnh nhân khỏi waiting list theo yêu cầu (ví dụ nhận qua điện thoại), để hỗ trợ cả những bệnh nhân không tự thao tác trên hệ thống. | Bao phủ đầy đủ các kênh tương tác thực tế của bệnh viện. | Dựa trên BR-21 (Proposed). |
| US-11 | Medical Staff | Là Medical Staff, tôi muốn được cảnh báo khi một slot bị từ chối/hết hạn nhiều lần liên tiếp mà chưa tìm được bệnh nhân phù hợp, để can thiệp thủ công kịp thời. | Giảm rủi ro slot bị bỏ trống do vòng lặp tự động không thành công; bảo vệ Success Criteria. | **Open Question**: ngưỡng "nhiều lần" cụ thể chưa được xác định (liên quan Q11). |

## Human Checkpoint
- [ ] Actor đã rõ ràng.
- [ ] Nhu cầu không bị trộn với giải pháp kỹ thuật.
- [ ] Giá trị nghiệp vụ đã được thể hiện.
- [ ] Không chứa Business Rule chưa được xác nhận (các story phụ thuộc BR `Proposed` đã được đánh dấu rõ).
- [ ] Có thể phát triển và kiểm thử độc lập.
- [ ] Không trùng lặp với User Story khác.
- [ ] Phù hợp với phạm vi của phiên bản hiện tại.
- [ ] Phê duyệt User Story Backlog trước khi xây dựng Acceptance Criteria.
