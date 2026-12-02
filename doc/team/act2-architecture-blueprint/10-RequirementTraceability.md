# Bước 5.2 — Requirement Traceability Review

> **Nguồn:** WB-2 Activity 2, Bước 5.2 (Requirement Traceability Review). Vai trò: Software Architecture Reviewer.
> **Input:** Requirement Context (Activity 1) + Design Context (`03`–`08`).
> **Mục tiêu:** kiểm thiết kế đã đáp ứng đầy đủ yêu cầu và truy vết được từ Requirement → Design; phát hiện requirement/BR/AC chưa hiện thực hoá và component dư thừa.

## 1. Requirement Traceability Matrix

| Requirement (US/AC/BR) | Component chịu trách nhiệm | Status | Notes |
| --- | --- | --- | --- |
| US-01 (đăng ký waiting list) | `waitingListService`, `waitingListRepository`, WL-API-01 | Có | BR-13 Proposed; granularity thời gian RR-03 Cần xác nhận |
| US-02 (nhận thông báo) | `notificationService`, `notificationRepository`, OF-API-01 | Một phần | Kênh gửi Q8 Cần xác nhận → chỉ in-app stub |
| US-03 (accept offer) | `offerService.accept` → `appointmentService.bookAppointment`, OF-API-02 | Có | AC-01..07 phủ ở `05`; reuse giao dịch (BR-20) |
| US-04 (decline offer) | `offerService.decline`, OF-API-03 | Có | BR-18 |
| US-05 (tự rút) | `waitingListService.withdraw`, WL-API-03 | Có | BR-22 |
| US-06 (xem trạng thái hàng chờ) | `waitingListService`, WL-API-02 | Một phần | Could; hiển thị trạng thái, không thứ hạng chính xác |
| US-07 (auto đề xuất) | `offerService.matchAndOffer`, `expirySweeper`, Event `SlotAvailable` | Có | AC-01..06 phủ; lõi chức năng |
| US-08 (staff xem waiting list) | `waitingListService.listForStaff`, WL-API-04 | Có | BR-21 |
| US-09 (gán thủ công) | `offerService.assignManually` → `bookAppointment`, OF-API-04 | Có | BR-21/05 |
| US-10 (staff thêm/xoá hộ) | WL-API-05/06 | Một phần | Should; API có, UI hoãn ngoài MVP |
| US-11 (cảnh báo offer thất bại nhiều lần) | `notificationService` (`staff_intervene`), Event `QueueExhausted` | Một phần | Could; ngưỡng "nhiều lần" Open Question |
| BR-13 | `waiting_list` entity, WL-API-01 | Có | Proposed |
| BR-14 | `offerService.matchAndOffer`, `slotRepository.findAvailableMatching` | Có | Proposed |
| BR-15 (khẩn cấp → FIFO) | `offerService` xếp ưu tiên; `waiting_list.urgency`+`created_at` | Có | Proposed; kiểm soát gắn nhãn RR-12 Cần xác nhận |
| BR-16 (1 offer/slot) | `one_pending_offer_per_slot` + FOR UPDATE | Có | Proposed |
| BR-17 (timeout 30') | `offers.expires_at`, `expirySweeper`, lazy check | Có | Proposed; **giá trị 30' Q4 Cần xác nhận** |
| BR-18 (decline → kế tiếp) | `offerService.decline`+`advance` | Có | Proposed |
| BR-19 (timeout → kế tiếp) | `expirySweeper`+`advance` | Có | Proposed |
| BR-20 (accept → appointment) | reuse `bookAppointment` | Có | Proposed + BR-07/08 hiện có |
| BR-21 (quyền staff) | `requireRole('staff')`, WL-API-04/05/06, OF-API-04 | Có | Proposed |
| BR-22 (tự rút) | `waitingListService.withdraw` | Có | Proposed |
| BR-23 (thông báo) | `notificationService` | Một phần | Proposed; kênh Q8 Cần xác nhận |
| BR-24 (bảo mật waiting list) | `demoAuth`/`requireRole` + kiểm sở hữu service | Có | Proposed; nội dung nhạy cảm RR-10 Cần xác nhận |

## 2. Tổng hợp phát hiện

### Missing Requirements
- Không có requirement in-scope nào thiếu component chịu trách nhiệm. US-06/US-10/US-11 được thiết kế một phần (ngoài MVP cốt lõi).

### Missing Acceptance Criteria
- **US-01, US-02, US-08** (Must Have) **chưa có Acceptance Criteria** trong Activity 1 (RR-13) — chỉ US-07/US-03/US-09 có AC. **Đề xuất:** bổ sung AC cho US-01/02/04/08 trước khi coding. (Không thuộc phạm vi Activity 2, chuyển ngược về BA.)

### Missing Business Rules
- Chưa có rule cho: waiting-list entry hết hạn theo desired range (RR-07); đồng bộ "từ chối ngoài hệ thống" (US-09 AC-04/RR-06); bệnh nhân bị staff huỷ lịch có tự vào waiting list không (RR-14); giới hạn số đăng ký/offer đồng thời một bệnh nhân (RR-08). Tất cả ghi nhận là Open Question.

### Unused Components
- **Không có.** Mọi component ở `04-ComponentDesign.md` đều ánh xạ tới ≥1 requirement trong ma trận trên.

### Open Questions
- Q4 (giá trị timeout), Q8 (kênh thông báo), Q13 (gửi tuần tự vs song song — RR-04), RR-03 (granularity thời gian), RR-07 (entry hết hạn), RR-12 (gắn nhãn khẩn cấp), ngưỡng US-11.

### Improvement Suggestions
- Bổ sung `ADR-008: Waiting-list offer layer` ghi lại quyết định Option B + ngoại lệ wiring `offerService → appointmentService`.
- Thêm `restart: unless-stopped` cho dịch vụ `app` khi triển khai (hỗ trợ sweeper).
- Thêm chỉ mục đã nêu ở `07` để chuẩn bị cho dữ liệu lớn (vá nhận xét "thiếu chỉ mục" context 04 §3).
- Thống nhất thuật ngữ "đề xuất (offer)" xuyên suốt (RR-16).

## Human Checkpoint
- [ ] Mọi Requirement in-scope đều có ≥1 component hỗ trợ.
- [ ] Mọi Acceptance Criteria (US-07/03/09) đều truy vết tới thiết kế; AC còn thiếu (US-01/02/04/08) đã được chuyển về BA.
- [ ] Không có Business Rule quan trọng bị bỏ sót ngoài các Open Question đã ghi.
- [ ] Không có component/API dư thừa.
- [ ] Các khoảng trống đã được xác nhận hoặc lên kế hoạch xử lý.
