# Prioritized Backlog (MoSCoW) — Dynamic Appointment Rescheduling & Waiting List Management

> Nguồn: WB-2 "1.docx", Bước 6 (Prioritization). AI đề xuất mức độ ưu tiên dựa trên Business Value, mức cần thiết cho luồng chính, phụ thuộc giữa các story, rủi ro nếu không triển khai, khả năng tận dụng API/DB hiện có, và độ phức tạp ước tính.
> **Đây chỉ là đề xuất của AI — AI không đưa ra quyết định cuối cùng.** Cột "Human quyết định" để trống/TBD, chờ nhóm/Business Owner phê duyệt.

| User Story | AI đề xuất | Human quyết định | Lý do |
|---|---|---|---|
| US-01 — Patient đăng ký vào waiting list | **Must** | TBD | Là điều kiện tiên quyết để waiting list tồn tại; không có đăng ký thì không có dữ liệu để hệ thống đề xuất (phụ thuộc trực tiếp bởi US-07). Độ phức tạp thấp–trung bình, có thể tận dụng bảng dữ liệu patient/slot hiện có (cần thêm bảng mới cho waiting list — chưa xác nhận). |
| US-02 — Patient nhận thông báo đề xuất | **Must** | TBD | Nếu không có thông báo, bệnh nhân không biết để phản hồi → toàn bộ giá trị "giảm thời gian điều phối" không đạt được. Phụ thuộc trực tiếp vào US-07. Rủi ro cao nếu thiếu: chức năng mất tác dụng thực tế dù logic backend đúng. |
| US-03 — Patient chấp nhận (accept) đề xuất | **Must** | TBD | Đây là bước hoàn tất mục tiêu nghiệp vụ chính (biến slot trống thành lịch khám đã đặt); trực tiếp đáp ứng Business Goal "tăng tỷ lệ sử dụng lịch khám". Có thể tận dụng logic đặt lịch (BR-07, BR-08) đã có sẵn trong API hiện tại, giảm độ phức tạp triển khai. |
| US-04 — Patient từ chối (decline) đề xuất | **Must** | TBD | Không có cơ chế từ chối tường minh thì hệ thống sẽ phải phụ thuộc hoàn toàn vào timeout, làm chậm toàn bộ chuỗi đề xuất (BR-18 phụ thuộc vào story này). Cần thiết cho luồng chính, độ phức tạp thấp. |
| US-05 — Patient tự rút khỏi waiting list | **Should** | TBD | Quan trọng cho trải nghiệm người dùng và giảm nhiễu (giảm đề xuất không cần thiết), nhưng hệ thống vẫn vận hành được ở mức tối thiểu nếu thiếu (Medical Staff có thể xoá thủ công qua US-10 tạm thời). Rủi ro nếu thiếu: trung bình, không chặn luồng chính. |
| US-06 — Patient xem trạng thái trong waiting list | **Could** | TBD | Mang tính minh bạch, cải thiện trải nghiệm nhưng không ảnh hưởng tới việc slot có được lấp lại hay không (không nằm trên luồng chính). Độ phức tạp thêm nếu cần hiển thị thứ hạng chính xác (cần đồng bộ realtime) — nên cân nhắc sau MVP. |
| US-07 — Hệ thống tự động đề xuất bệnh nhân phù hợp | **Must** | TBD | **Lõi giá trị cốt lõi** của toàn bộ chức năng ("Dynamic"); nếu thiếu, chức năng chỉ còn là một danh sách chờ tĩnh — không khác gì quy trình thủ công hiện tại mà Business Problem đang muốn thay thế. Rủi ro nếu không triển khai: Business Goal không đạt được. Độ phức tạp cao nhất trong backlog (cần thiết kế logic ưu tiên, xử lý đồng thời/conflict). |
| US-08 — Medical Staff xem toàn bộ waiting list | **Must** | TBD | Cần thiết để vận hành, giám sát và là nền tảng bắt buộc cho US-09/US-10/US-11 (không thể gán/xoá/cảnh báo nếu không xem được danh sách). Độ phức tạp thấp, chủ yếu là truy vấn dữ liệu. |
| US-09 — Medical Staff gán thủ công slot cho bệnh nhân | **Should** | TBD | Là fallback quan trọng khi cơ chế tự động (US-07) không tìm được bệnh nhân phù hợp hoặc có trường hợp đặc biệt, nhưng không phải luồng chính nếu automation hoạt động tốt; có thể tận dụng gần như nguyên vẹn logic "nhân viên đổi lịch" (BR-05) đã có. |
| US-10 — Medical Staff thêm/xoá bệnh nhân khỏi waiting list thủ công | **Should** | TBD | Phản ánh thực tế vận hành bệnh viện Việt Nam (nhiều bệnh nhân liên hệ qua điện thoại), quan trọng cho tính đầy đủ nhưng không chặn việc chứng minh giá trị cốt lõi (US-07/US-03) của MVP. |
| US-11 — Medical Staff được cảnh báo khi offer bị từ chối/hết hạn nhiều lần | **Could** | TBD | Cải thiện khả năng vận hành và giảm rủi ro slot bị bỏ trống kéo dài, nhưng là một lớp giám sát bổ sung trên nền US-07 đã hoạt động; có thể bổ sung sau khi quan sát dữ liệu thực tế vận hành MVP. Phụ thuộc vào ngưỡng cụ thể (Open Question) chưa được xác nhận nên khó ước tính độ phức tạp chính xác ở giai đoạn này. |
| (Tính năng mở rộng — xem Out of Scope trong BusinessProblem.md) | **Won't Have (Current Release)** | TBD | Các nội dung ngoài phạm vi (vai trò System Administrator mới, thanh toán/bảo hiểm, dự đoán huỷ lịch bằng ML, giao diện cấu hình nâng cao quy tắc ưu tiên) được đề xuất **không làm trong phiên bản hiện tại**: không cần thiết để đạt Business Goal cốt lõi, độ phức tạp/rủi ro cao hơn giá trị mang lại ở giai đoạn MVP. |

## Nhận xét tổng hợp (để Human xem xét)
- Nhóm **Must Have** (US-01, US-02, US-03, US-04, US-07, US-08) tạo thành luồng end-to-end tối thiểu: đăng ký chờ → hệ thống tự động đề xuất → bệnh nhân phản hồi (accept/decline) → đặt lịch thành công, cộng với khả năng giám sát của Medical Staff. Đây là đề xuất phạm vi cho MVP.
- Nhóm **Should Have** (US-05, US-09, US-10) là các cơ chế hỗ trợ/fallback quan trọng cho vận hành thực tế nhưng có thể triển khai ngay sau MVP nếu áp lực thời gian.
- Nhóm **Could Have** (US-06, US-11) mang tính cải thiện trải nghiệm/giám sát, có thể dời sang phiên bản sau.
- Chưa có User Story nào trong backlog hiện có bị đề xuất "Won't Have" — mục Won't Have hiện chỉ áp dụng cho các hạng mục đã liệt kê trong "Out of Scope" của `BusinessProblem.md`.

## Human Checkpoint
- [ ] Human phải xem xét và quyết định mức ưu tiên cuối cùng cho từng User Story (điền cột "Human quyết định").
- [ ] Có User Story nào AI đánh giá cao nhưng nhóm cho rằng chưa nên triển khai không?
- [ ] Có User Story nào AI đánh giá thấp nhưng nhóm cho rằng cần ưu tiên ngay không?
