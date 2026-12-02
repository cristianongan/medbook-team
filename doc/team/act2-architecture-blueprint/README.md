# Architecture Blueprint — Dynamic Appointment Rescheduling & Waiting List Management

> **Day 2 – Activity 2: AI-Driven Architecture and System Design** (WB-2).
> **Đầu vào:** Prioritized Requirement Package (Activity 1, `../act1-requirement-package/`) + Current System Context (`../../medbook-speckit/medbook/context/boi-canh-chung/`, `../../medbook-speckit/medbook/doc/adr/`).
> **Đầu ra:** Architecture Blueprint (gói tài liệu này) — thiết kế mở rộng MedBook, ưu tiên **Reuse → Extend → New**, truy vết requirement → design. Mọi BR-13…BR-24 là `Proposed – cần xác nhận`.

## Chỉ mục

| File | Bước WB-2 | Nội dung |
| --- | --- | --- |
| [`00-DesignContext.md`](./00-DesignContext.md) | Context Engineering | Task-specific Context + quyết định đã chốt (D1/D2/D3) |
| [`01-ImpactAnalysis.md`](./01-ImpactAnalysis.md) | Bước 1 | Impact Analysis matrix (Reuse/Extend/New) |
| [`02-ArchitectureAlternatives.md`](./02-ArchitectureAlternatives.md) | Bước 2 | 03 phương án kiến trúc A/B/C |
| [`03-ArchitectureDecision.md`](./03-ArchitectureDecision.md) | Bước 3 | Đánh giá + phản biện + Trade-off Matrix + Decision (**Option B**) |
| [`04-ComponentDesign.md`](./04-ComponentDesign.md) | Bước 4 — Structural View | Component & responsibility |
| [`05-InteractionFlow.md`](./05-InteractionFlow.md) | Bước 4 — Interaction View | Luồng critical + ngoại lệ |
| [`06-ApiEventCatalogue.md`](./06-ApiEventCatalogue.md) | Bước 4 | API mới + Internal Events |
| [`07-DataModel.md`](./07-DataModel.md) | Bước 4 — Data & State View | Entity Reuse/Extend/New |
| [`08-StateTransition.md`](./08-StateTransition.md) | Bước 4 — Data & State View | State machine + consistency |
| [`09-SecurityReliabilityReview.md`](./09-SecurityReliabilityReview.md) | Bước 5.1 | Top Risk Review (3 tình huống bắt buộc) |
| [`10-RequirementTraceability.md`](./10-RequirementTraceability.md) | Bước 5.2 | Requirement Traceability Matrix |

## Tóm tắt quyết định kiến trúc

**Chọn Option B** — mở rộng monolith phân lớp hiện có (Route → Service → Repository), **DB là nguồn sự thật của offer** + **một `setInterval` sweeper** hết hạn offer (có lazy check) + thêm trạng thái slot **`offered`** để giữ chỗ. Tái dùng tối đa giao dịch chống đặt trùng (`FOR UPDATE` + `one_active_appointment_per_slot`) cho accept/gán thủ công; thêm 3 bảng (`waiting_list`, `offers`, `notifications`), 3 service, 2 route, 1 sweeper. Không thêm hạ tầng ngoài (`express`+`pg`), không thêm vai trò đăng nhập.

**Trade-off chấp nhận:** một timer in-process; một trạng thái slot mới; offer tuần tự (BR-16) có thể chậm trong cao điểm (RR-04).

## Bàn giao cho Activity tiếp theo (AI-ready specification)

Gói này **chính là Design Context** mà WB-2 yêu cầu làm đầu vào cho hoạt động kế tiếp, gồm đầy đủ:

- **Architecture Decision** → `03`
- **Component Design** → `04`
- **Interaction Flow** → `05`
- **API & Event Catalogue** → `06`
- **Data Model** → `07`
- **State Transition** → `08`
- **Security & Reliability Review** → `09`
- **Requirement Traceability Review** → `10`

**Thông tin cần bổ sung trước khi AI Developer hiện thực hoá** (Open Questions chặn): giá trị timeout (Q4), kênh thông báo (Q8), chiến lược gửi offer tuần tự vs song song (Q13/RR-04), kiểm soát gắn nhãn khẩn cấp (RR-12), granularity khoảng thời gian mong muốn (RR-03), chính sách hết hạn entry (RR-07), và bổ sung Acceptance Criteria cho US-01/02/04/08 (RR-13). Các quyết định về thành phần hiện có, kiến trúc được chọn và ràng buộc đã đủ để bắt đầu thiết kế AI-ready specification.
