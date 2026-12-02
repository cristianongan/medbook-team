# Acceptance Criteria — Dynamic Appointment Rescheduling & Waiting List Management

> Nguồn: WB-2 "1.docx", Bước 4 (Xây dựng Acceptance Criteria). Định dạng Given – When – Then.
> Chỉ sử dụng các Business Rule đã liệt kê trong `BusinessRules.md` (bao gồm cả rule `Proposed`, được trích dẫn rõ). Nội dung chưa rõ được đánh dấu **Open Question**, không tự suy diễn.
> 3 User Story được chọn (quan trọng nhất cho MVP): **US-07** (lõi tự động đề xuất), **US-03** (bệnh nhân chấp nhận offer — hoàn tất mục tiêu nghiệp vụ), **US-09** (fallback thủ công của Medical Staff).

---

## User Story ID: US-07
"Là Medical Staff, tôi muốn hệ thống tự động đề xuất bệnh nhân phù hợp từ waiting list khi có slot trống, để không phải rà soát và gọi điện thủ công từng người."

| AC ID | Loại tình huống | Given | When | Then |
|---|---|---|---|---|
| AC-01 | Happy Path | Một slot đang "booked" vừa chuyển về "available" (do huỷ lịch/đổi lịch); có ít nhất một bệnh nhân trong waiting list phù hợp với bác sĩ/chuyên khoa và khoảng thời gian của slot (BR-14), không có xung đột lịch (BR-02, BR-07) | Hệ thống xử lý sự kiện slot chuyển "available" | Hệ thống xác định bệnh nhân có thứ tự ưu tiên cao nhất (BR-15) và gửi đề xuất (offer) slot đó cho đúng một bệnh nhân (BR-16) |
| AC-02 | Alternative Flow | Có nhiều bệnh nhân trong waiting list cùng mức độ ưu tiên (khẩn cấp) cho cùng slot | Hệ thống xếp hạng để chọn người nhận đề xuất | Hệ thống chọn bệnh nhân đăng ký vào waiting list sớm hơn (FIFO) trong nhóm cùng mức ưu tiên (BR-15) |
| AC-03 | Exception | Không có bệnh nhân nào trong waiting list phù hợp với slot vừa trống (sai chuyên khoa/bác sĩ, hoặc tất cả đều xung đột lịch) | Hệ thống xử lý sự kiện slot chuyển "available" | Hệ thống không gửi đề xuất nào; slot giữ nguyên trạng thái "available" để được đặt qua luồng tìm kiếm thông thường; Medical Staff được thông báo rằng slot chưa có đề xuất tự động (BR-23) |
| AC-04 | Trường hợp bệnh nhân từ chối | Hệ thống đã gửi đề xuất cho bệnh nhân có ưu tiên cao nhất (theo AC-01) | Bệnh nhân đó từ chối (decline) đề xuất trong thời gian quy định | Hệ thống gửi đề xuất cho bệnh nhân có thứ tự ưu tiên tiếp theo trong waiting list (BR-18) |
| AC-05 | Trường hợp không phản hồi kịp thời (timeout) | Hệ thống đã gửi đề xuất cho một bệnh nhân | Bệnh nhân không phản hồi trong vòng 30 phút kể từ khi nhận đề xuất (BR-17 — **con số cần Human xác nhận**) | Hệ thống coi đề xuất là hết hạn, ghi nhận như một lượt từ chối ngầm định, và chuyển đề xuất cho bệnh nhân kế tiếp (BR-19) |
| AC-06 | Slot không còn khả dụng (conflict) | Hệ thống vừa xác định được bệnh nhân phù hợp để gửi đề xuất | Trước khi đề xuất được gửi, slot bị thay đổi trạng thái bởi một luồng khác (ví dụ Medical Staff vừa gán thủ công slot đó cho bệnh nhân khác — US-09) | Hệ thống không gửi đề xuất trùng cho slot đã không còn "available"; huỷ tiến trình đề xuất cho slot đó và không coi đây là lỗi của bệnh nhân trong waiting list |
| AC-07 | Dữ liệu không hợp lệ | — | — | **Không áp dụng trực tiếp** cho luồng tự động này (không có input từ người dùng ở bước phát hiện/đề xuất); các trường hợp input không hợp lệ được xử lý ở US-01 (đăng ký waiting list) và US-09 (gán thủ công) — **Open Question** nếu cần AC riêng cho US-01 |

---

## User Story ID: US-03
"Là Patient, tôi muốn chấp nhận (accept) đề xuất slot trống, để đặt lịch khám ngay mà không cần thao tác đặt lịch lại từ đầu."

| AC ID | Loại tình huống | Given | When | Then |
|---|---|---|---|---|
| AC-01 | Happy Path | Bệnh nhân đang có một đề xuất (offer) còn hiệu lực (chưa hết hạn) cho một slot | Bệnh nhân chấp nhận (accept) đề xuất trong thời gian quy định (BR-17) | Hệ thống tạo appointment mới với appointment="booked", slot="booked" (BR-08, BR-20); bệnh nhân được gỡ khỏi waiting list cho slot đó |
| AC-02 | Alternative Flow | Bệnh nhân chấp nhận đề xuất, nhưng tại thời điểm đó bệnh nhân đã có một lịch khám khác trùng giờ với slot được đề xuất | Hệ thống kiểm tra ràng buộc trước khi xác nhận | Hệ thống từ chối tạo appointment theo BR-02 (không cho đặt 2 lịch trùng giờ); thông báo cho bệnh nhân lý do không thể nhận đề xuất; đề xuất được chuyển cho bệnh nhân kế tiếp theo BR-18 |
| AC-03 | Exception | Bệnh nhân gửi yêu cầu accept nhưng xảy ra lỗi hệ thống khi tạo appointment (vd. lỗi ghi dữ liệu) | Hệ thống xử lý yêu cầu accept | Hệ thống không thay đổi trạng thái slot/offer, trả về lỗi rõ ràng cho bệnh nhân, và đề xuất vẫn còn hiệu lực cho đến khi hết hạn hoặc được xử lý lại — **Open Question**: cơ chế retry cụ thể chưa được xác định |
| AC-04 | Trường hợp bệnh nhân từ chối | Bệnh nhân đang có một đề xuất còn hiệu lực | Bệnh nhân chọn từ chối (decline) thay vì accept | Hệ thống không tạo appointment; đề xuất chuyển cho bệnh nhân kế tiếp theo BR-18; bệnh nhân vừa từ chối — việc có tiếp tục ở lại waiting list cho các slot khác hay không là **Open Question** (liên quan US-04) |
| AC-05 | Trường hợp không phản hồi kịp thời (timeout) | Bệnh nhân đang có một đề xuất còn hiệu lực | Bệnh nhân không accept cũng không decline trong 30 phút (BR-17) | Hệ thống tự động coi đề xuất hết hạn (BR-19); không tạo appointment; đề xuất chuyển cho bệnh nhân kế tiếp |
| AC-06 | Slot không còn khả dụng (conflict) | Bệnh nhân đang có một đề xuất còn hiệu lực cho một slot | Trước khi bệnh nhân kịp accept, slot đó đã bị đặt bởi một luồng khác (ví dụ Medical Staff gán thủ công — US-09, hoặc một bệnh nhân khác đặt trực tiếp qua luồng tìm kiếm thông thường) | Hệ thống từ chối yêu cầu accept với lỗi tương đương 409 (BR-07); thông báo rõ cho bệnh nhân rằng slot không còn khả dụng; không tạo appointment trùng (đảm bảo ràng buộc `one_active_appointment_per_slot`) |
| AC-07 | Dữ liệu không hợp lệ | Bệnh nhân gửi yêu cầu accept cho một offer ID đã hết hạn từ trước, không tồn tại, hoặc không thuộc về bệnh nhân đó | Hệ thống nhận yêu cầu accept | Hệ thống từ chối yêu cầu, không tạo appointment, trả về lỗi phù hợp (dữ liệu không hợp lệ/không có quyền) |

---

## User Story ID: US-09
"Là Medical Staff, tôi muốn chủ động gán (assign) thủ công một slot trống cho một bệnh nhân cụ thể trong waiting list, để xử lý các trường hợp mà cơ chế tự động chưa đề xuất được hoặc cần ưu tiên đặc biệt."

| AC ID | Loại tình huống | Given | When | Then |
|---|---|---|---|---|
| AC-01 | Happy Path | Medical Staff đang xem một slot ở trạng thái "available" và danh sách bệnh nhân trong waiting list phù hợp | Medical Staff chọn một bệnh nhân trong waiting list và xác nhận gán slot cho bệnh nhân đó | Hệ thống tạo appointment mới (appointment="booked", slot="booked" — BR-08), nhất quán với quyền "nhân viên có thể đổi lịch" (BR-05); bệnh nhân được gỡ khỏi waiting list cho slot đó |
| AC-02 | Alternative Flow | Medical Staff muốn gán slot cho một bệnh nhân không có trong waiting list (ví dụ theo yêu cầu đặc biệt) | Medical Staff thực hiện gán thủ công ngoài danh sách đề xuất tự động | Hệ thống vẫn cho phép thao tác này vì đây là quyền hạn của nhân viên (BR-05, BR-21); hệ thống vẫn kiểm tra đầy đủ các ràng buộc hiện có (BR-02, BR-03, BR-07) trước khi xác nhận |
| AC-03 | Exception | Medical Staff chọn một slot để gán, nhưng giữa lúc thao tác, bác sĩ đã huỷ toàn bộ slot đó (slot bị xoá/vô hiệu hoá) | Medical Staff bấm xác nhận gán | Hệ thống từ chối thao tác, thông báo slot không còn tồn tại/không hợp lệ, không tạo appointment |
| AC-04 | Trường hợp bệnh nhân từ chối | Medical Staff đã liên hệ (ngoài hệ thống, ví dụ qua điện thoại) để xác nhận với bệnh nhân trước khi gán | Bệnh nhân từ chối qua điện thoại trước khi Medical Staff submit thao tác gán | Medical Staff không submit thao tác gán cho bệnh nhân đó; **Open Question**: hệ thống có cần một hành động rõ ràng để ghi nhận "từ chối ngoài hệ thống" hay không, hiện case study chưa mô tả |
| AC-05 | Trường hợp không phản hồi kịp thời (timeout) | — | — | **Không áp dụng trực tiếp**: đây là thao tác chủ động, đồng bộ của Medical Staff, không có khái niệm "chờ phản hồi" ở bước này — **Open Question** nếu nghiệp vụ yêu cầu giữ chỗ tạm thời (hold) trong lúc nhân viên xác nhận với bệnh nhân qua điện thoại |
| AC-06 | Slot không còn khả dụng (conflict) | Medical Staff đang thao tác gán một slot cho bệnh nhân A | Trong lúc đó, slot bị hệ thống tự động gửi offer và được một bệnh nhân khác (bệnh nhân B) accept trước (US-03/US-07) | Hệ thống từ chối thao tác gán của Medical Staff với lỗi tương đương 409 (BR-07), vì slot đã chuyển "booked"; Medical Staff được thông báo lý do để chọn slot khác cho bệnh nhân A |
| AC-07 | Dữ liệu không hợp lệ | Medical Staff submit thao tác gán với slot ID hoặc patient ID không tồn tại, hoặc thiếu trường bắt buộc | Hệ thống nhận yêu cầu gán thủ công | Hệ thống từ chối thao tác, trả về lỗi dữ liệu không hợp lệ, không tạo appointment |

## Human Checkpoint
- [ ] Rà soát và hoàn thiện Acceptance Criteria do AI đề xuất.
- [ ] Kiểm tra mỗi Acceptance Criteria có thể kiểm thử và quan sát được.
- [ ] Loại bỏ các tiêu chí mơ hồ hoặc không đo lường được.
- [ ] Kiểm tra sự nhất quán với User Story, Business Rules và Business Goal.
- [ ] Đánh dấu các Acceptance Criteria còn phụ thuộc vào Open Question hoặc Assumption (đã đánh dấu inline ở trên).
- [ ] Phê duyệt Acceptance Criteria trước khi chuyển sang Architecture Design.
