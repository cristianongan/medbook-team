# Bước 3 — Architecture Evaluation and Decision

> **Nguồn:** WB-2 Activity 2, Bước 3 (Architecture Evaluation and Decision). Vai trò: Software Architect + Reviewer độc lập.
> **Input:** Impact Analysis (`01`), Architecture Alternatives (`02`), Requirement Context.
> **Lưu ý:** AI chỉ cung cấp phân tích và khuyến nghị; **quyết định cuối thuộc về Software Architect**. Phương án được chốt ở gói này = **Option B** (xem `00-DesignContext.md` D1).

## 1. Đánh giá từng phương án

### Option A — Synchronous, lazy-expiry monolith
- **Điểm mạnh:** đơn giản nhất, giữ đúng ràng buộc "không tác vụ nền"; ít rủi ro vận hành; dễ test (mọi thứ trong request).
- **Hạn chế:** BR-17/BR-19 (timeout) **không thời gian thực** — một offer hết hạn chỉ được phát hiện khi có người đọc `GET /api/my-offers` hoặc khi slot-free kế tiếp xảy ra. Trong cao điểm, một slot có thể "kẹt" ở pending lâu, đi ngược Business Goal "giảm thời gian điều phối" (RR-11). Matching chạy trong giao dịch huỷ lịch làm kéo dài transaction (tăng thời gian giữ khoá slot — đối nghịch tinh thần ADR-004 "transaction chỉ chứa thao tác nguyên tử").
- **Trade-off quan trọng:** đổi tính đúng-hạn của timeout lấy sự tối giản.
- **Risk/Assumption:** giả định lưu lượng thấp; nếu sai, slot treo lâu.

### Option B — Monolith + in-process sweeper + `offered` (ĐỀ XUẤT)
- **Điểm mạnh:** đáp ứng đầy đủ BR-16/17/19 (một offer/slot, timeout gần thời gian thực); trạng thái slot `offered` đóng khe hở race RR-09 (ngăn luồng đặt lịch thường "giật" slot đang được offer); tái dùng tối đa giao dịch + chỉ mục duy nhất; nằm gọn trong một tiến trình Node, giữ giới hạn 2 dependency.
- **Hạn chế:** thêm **một timer in-process** và **một trạng thái slot** — bề mặt mới cần test; cần xử lý offer in-flight khi tiến trình dừng (không có `restart:` policy).
- **Trade-off quan trọng:** chấp nhận một chút máy móc nền (1 sweeper) để có timeout đúng hạn + semantics giữ chỗ rõ ràng.
- **Giải pháp cho hạn chế:** DB là nguồn sự thật (offer có `expires_at` tuyệt đối); khi khởi động, `expirySweeper` reconcile mọi offer `pending` quá hạn (xem `08-StateTransition.md`). Matching chạy **sau commit** nên không kéo dài giao dịch đặt/huỷ lịch.

### Option C — Waiting-list service + external queue
- **Điểm mạnh:** decoupling + scalability tốt nhất; timeout bằng delayed job rất chính xác; chịu tải cao.
- **Hạn chế:** vi phạm ADR-001 (chỉ `express`+`pg`); thêm Redis/queue + worker = hai vòng đời triển khai, nhiều điểm hỏng hơn; vượt xa quy mô 6 bảng/16 endpoint; chi phí học & vận hành cao cho một MVP workshop.
- **Trade-off quan trọng:** đổi scalability (chưa có nhu cầu chứng minh) lấy độ phức tạp vận hành lớn.
- **Risk/Assumption:** giả định quy mô lớn — **không** có căn cứ trong case study.

## 2. Phản biện (Software Architecture Reviewer độc lập)

- **Giả định chưa chắc của Option B:** "một `setInterval` là đủ" chỉ đúng khi chạy **một instance**. Nếu sau này scale ngang nhiều instance, mỗi instance có sweeper riêng → có thể hết hạn trùng một offer. **Câu hỏi cho Architect:** triển khai có bao giờ chạy >1 instance không? Nếu có, cần khoá phân tán (vd. `SELECT … FOR UPDATE SKIP LOCKED` khi sweep) — đã tính trong `08`.
- **Rủi ro bỏ sót:** `docker-compose` không đặt `restart:` cho `app` (context 06 §5); nếu tiến trình chết giữa lúc nhiều offer đang chờ, timeout chỉ tiếp tục sau khi có người khởi động lại. Reconcile-on-startup giảm thiểu, **nhưng không thay** chính sách restart — nên khuyến nghị thêm `restart: unless-stopped` ở khâu triển khai (ngoài phạm vi blueprint, ghi nhận).
- **Khi nào Option A phù hợp hơn:** nếu bệnh viện **từ chối mọi tiến trình nền** như một ràng buộc cứng, Option A là lựa chọn an toàn hơn (xem contingency A1 trong plan) — vẫn giữ nguyên bảng/`offered`/API của B, chỉ bỏ sweeper, hết hạn thuần lazy.
- **Khi nào Option C phù hợp hơn:** nếu sắp mở rộng ra nhiều bệnh viện/đa instance với throughput cao và đã có sẵn Redis trong hạ tầng.
- **Câu hỏi Architect nên trả lời trước khi chốt:** (1) số instance triển khai? (2) giá trị timeout thực tế (Q4)? (3) kênh thông báo (Q8)? (4) ai gắn nhãn khẩn cấp & audit thế nào (RR-12)? (5) có chấp nhận rủi ro offer tuần tự chậm trong cao điểm (RR-04) hay cần gửi song song (Q13)?

## 3. Trade-off Matrix

Thang điểm 1–5 (cao = tốt). Trọng số phản ánh bối cảnh MedBook (hệ nhỏ, đội học, ưu tiên đúng-đắn & tái dùng, hạ tầng tối giản). Chỉ giữ tiêu chí có ý nghĩa với bài toán (bỏ các tiêu chí WB-2 không trọng yếu ở đây).

| Tiêu chí | Trọng số | A | B | C |
| --- | ---: | :---: | :---: | :---: |
| Phù hợp kiến trúc hiện tại (monolith, express+pg) | 0.15 | 5 | 5 | 2 |
| Reuse & backward compatibility | 0.12 | 4 | 5 | 3 |
| Reliability & Data Consistency (timeout, race, recovery) | 0.18 | 2 | 5 | 5 |
| Security & Privacy | 0.08 | 4 | 4 | 4 |
| Độ đơn giản triển khai | 0.12 | 5 | 4 | 1 |
| Khả năng mở rộng (scalability) | 0.07 | 2 | 3 | 5 |
| Chi phí vận hành | 0.10 | 5 | 4 | 1 |
| Khả năng rollback | 0.06 | 4 | 4 | 3 |
| Phù hợp đội ngũ & giới hạn dependency | 0.06 | 5 | 5 | 2 |
| Thời gian triển khai | 0.06 | 5 | 4 | 1 |
| **Tổng điểm (có trọng số)** | **1.00** | **3.99** | **4.44** | **2.81** |

**Cách tính (minh bạch):**
- A = 5·0.15 + 4·0.12 + 2·0.18 + 4·0.08 + 5·0.12 + 2·0.07 + 5·0.10 + 4·0.06 + 5·0.06 + 5·0.06 = 0.75+0.48+0.36+0.32+0.60+0.14+0.50+0.24+0.30+0.30 = **3.99**.
- B = 5·0.15 + 5·0.12 + 5·0.18 + 4·0.08 + 4·0.12 + 3·0.07 + 4·0.10 + 4·0.06 + 5·0.06 + 4·0.06 = 0.75+0.60+0.90+0.32+0.48+0.21+0.40+0.24+0.30+0.24 = **4.44**.
- C = 2·0.15 + 3·0.12 + 5·0.18 + 4·0.08 + 1·0.12 + 5·0.07 + 1·0.10 + 3·0.06 + 2·0.06 + 1·0.06 = 0.30+0.36+0.90+0.32+0.12+0.35+0.10+0.18+0.12+0.06 = **2.81**.

> Ghi chú: điểm tổng nhạy với trọng số; dù dao động nhỏ, **Option B luôn đạt cao nhất** nhờ vượt trội ở tiêu chí trọng số lớn nhất (Reliability & Data Consistency, 0.18) trong khi vẫn giữ mức cao ở Phù hợp kiến trúc & Reuse. A mạnh về đơn giản nhưng mất điểm ở đúng tiêu chí quan trọng nhất; C đúng về consistency nhưng bị phạt nặng ở đơn giản/vận hành/dependency.

## 4. Architecture Decision

| Nội dung | Quyết định |
| --- | --- |
| **Phương án AI đề xuất cao nhất** | **Option B** (tổng điểm cao nhất) |
| **Phương án nhóm lựa chọn** | **Option B** — Monolith + in-process sweeper + trạng thái slot `offered` |
| **Lý do lựa chọn** | Đáp ứng đầy đủ BR-16/17/19 (một offer/slot + timeout đúng hạn) trong khi giữ nguyên monolith phân lớp, tái dùng tối đa giao dịch chống đặt trùng, và không thêm hạ tầng ngoài (`express`+`pg`). Vượt trội ở tiêu chí trọng số lớn nhất (Reliability & Data Consistency). |
| **Trade-off chấp nhận** | (1) Thêm **một `setInterval` sweeper** in-process. (2) Thêm **một trạng thái slot `offered`** (mở rộng CHECK). (3) Cơ chế **offer tuần tự** (BR-16) có thể chậm lấp slot trong cao điểm (RR-04) — chấp nhận ở MVP, có đường nâng cấp sang gửi song song (Q13) nếu dữ liệu vận hành yêu cầu. |
| **Rủi ro còn lại** | Kênh thông báo chưa xác định (Q8/BR-23); giá trị timeout 30 phút chưa chốt (Q4/BR-17); kiểm soát gắn nhãn khẩn cấp (RR-12); không có `restart:` policy ở triển khai (khuyến nghị bổ sung ngoài blueprint). |

## Human Checkpoint — Architecture Decision
- [ ] Rà soát kết quả đánh giá của AI (bảng điểm, cách tính).
- [ ] Thảo luận trade-off giữa các phương án (đặc biệt A vs B về tác vụ nền; B vs C về scalability).
- [ ] Xem xét yếu tố thực tế: nguồn lực, thời gian, ngân sách, số instance triển khai.
- [ ] Quyết định phương án kiến trúc cuối (đề xuất: Option B).
- [ ] Ghi nhận rủi ro được chấp nhận (RR-04) và giả định cần theo dõi (một instance, Q4, Q8, RR-12).
