# Setup local để AI agent tự sinh code — MedBook Day 3

Workspace này đã dựng sẵn mọi thứ để **Claude Code** (agent chạy trong terminal) đọc tài liệu và sinh code cho tính năng
**Dynamic Appointment Rescheduling & Waiting List Management**, theo đúng các bước của `Workbook/Day03/WB-3.docx`.

## Trong workspace có gì

| Đường dẫn | Nội dung |
| --- | --- |
| `src/`, `public/`, `tests/` | Code MedBook gốc (nhánh `main` của repo khoá học). Lint sạch, 47/47 test pass |
| `doc/specs/` | **AI-Ready Specification Package (FROZEN)** của khoá học — input chính thức của Day 3 |
| `doc/team/` | Output Day 1–2 của nhóm: `act1-requirement-package/`, `act2-architecture-blueprint/` |
| `Workbook/Day03/` | WB-3.docx + các file `.md` **trống** để agent điền theo từng bước |
| `CLAUDE.md` | "Luật chơi" agent tự đọc mỗi lần mở repo: thứ tự ưu tiên tài liệu, ràng buộc, cách làm từng task |
| `.claude/commands/` | Lệnh tắt cho từng bước WB-3 (`/readiness`, `/dev-context`, …) |
| `.claude/settings.json` | Cho phép agent tự chạy `npm test`, `npm run lint`, `git diff`… mà không hỏi mỗi lần; chặn `git push` |
| `.specify/`, `.claude/skills/` | Spec Kit (speckit) đã khởi tạo cho Claude, kèm constitution đã điền sẵn |
| `setup.sh`, `setup.ps1` | Script kiểm tra công cụ + bật database + chạy test |

> **Về tài liệu của nhóm:** blueprint của nhóm (Option B, slot `offered`, bảng `notifications`, timeout 30 phút) khác với
> spec chính thức (không có bảng thông báo, timeout 15 phút, 3 bảng `waiting_list_entries` / `appointment_offers` /
> `offer_events`). WB-3 quy định spec trong `doc/specs/` là bản có hiệu lực, nên `CLAUDE.md` bảo agent **code theo
> `doc/specs/`** và chỉ dùng `doc/team/` để tham khảo, truy vết, ghi lại điểm khác biệt.
> Nếu nhóm muốn code theo thiết kế của nhóm, sửa mục 1 trong `CLAUDE.md`.

---

## Bước 1 — Cài công cụ (mỗi máy làm một lần)

1. **Git** — https://git-scm.com/downloads
2. **Docker Desktop** — https://www.docker.com/products/docker-desktop/ (mở lên cho chạy nền)
3. **Node.js 22 trở lên** — https://nodejs.org (Claude Code yêu cầu Node ≥ 22)
4. **Claude Code**:
   ```bash
   npm install -g @anthropic-ai/claude-code
   claude --version
   ```
   Lần đầu gõ `claude` sẽ được yêu cầu đăng nhập bằng tài khoản Claude. Hướng dẫn chính thức:
   https://docs.claude.com/en/docs/claude-code/overview
5. *(Tuỳ chọn)* **speckit CLI** — chỉ cần nếu muốn cập nhật Spec Kit; workspace đã khởi tạo sẵn:
   ```bash
   pip install uv
   uv tool install specify-cli --from git+https://github.com/github/spec-kit.git
   ```

## Bước 2 — Mở workspace và kiểm tra

Giải nén `medbook-team.zip` vào một thư mục **không** nằm trong iCloud/OneDrive, rồi:

```bash
cd medbook-team
./setup.sh          # macOS / Linux
# hoặc trên Windows (PowerShell):
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

Script sẽ báo công cụ nào còn thiếu, bật PostgreSQL bằng Docker (cổng 55432), `npm install`, rồi chạy lint + test.
Kết quả đúng: **`# pass 47`, `# fail 0`**. Đây là mốc "code gốc còn xanh" để so sánh sau khi agent sửa code.

Muốn chạy app để xem giao diện: `docker compose up --build` → http://localhost:4300
(tài khoản `an@medbook.local` / `mai.staff@medbook.local`, mật khẩu `demo123`).

## Bước 3 — Cho agent làm việc theo WB-3

```bash
claude
```

Trong Claude Code, gõ lần lượt (sau mỗi bước, **đọc file output và review** trước khi sang bước tiếp):

| Lệnh | Bước WB-3 | Agent làm gì | Output |
| --- | --- | --- | --- |
| `/readiness` | 0 | Đánh giá đã đủ ngữ cảnh để code chưa (không sửa file) | trả lời trong chat |
| `/dev-context` | 1 | Lập Development Context (không code) | `development-context.md` |
| `/coding-plan` | 2 | Chia vertical slice thành task T1, T2… (không code) | `coding-plan.md` |
| `/code-task T1` | 3 | In Coding Task Brief → **chờ bạn gõ "ok"** → code đúng task đó → chạy lint/test | source code + `coding-log.md` |
| `/unit-test plan` | 4 vòng 1 | Lập Unit Test Plan | `unit-test-plan.md` |
| `/unit-test generate` | 4 vòng 2 | Sinh test, chạy test | `tests/*.test.js` + `unit-test-report.md` |
| `/code-review` | 5 | Review code, chưa sửa | `code-review.md` (nhóm điền cột Human Decision) |
| `/refactor CR-01 CR-03` | 5 | Chỉ sửa các issue nhóm đã chấp nhận | code + `code-review.md` |
| `/quality-gate` | 6 | Khuyến nghị PASS/FAIL, Human quyết định | `development-quality-gate.md` |

File output nằm trong `Workbook/Day03/activity1-development/`.

**Chọn task nào?** WB-3 chỉ yêu cầu mỗi nhóm code **một task quan trọng**. Spec gợi ý bước ④ (truy vấn chọn ứng viên)
hoặc ⑥ (accept/decline — concurrency). Nhưng ④ và ⑥ phụ thuộc ① migration, nên thực tế Coding Plan thường gồm
T1 = migration + repository, T2 = logic chính. Có thể gợi ý ngay khi lập plan: `/coding-plan tập trung vào bước ⑥ accept/decline`.

**Cách dùng speckit thay thế** (nếu nhóm thích quy trình của Spec Kit): `/speckit-specify` → `/speckit-plan` →
`/speckit-tasks` → `/speckit-implement`. Khi `/speckit-specify` hỏi mô tả tính năng, bảo nó dựa trên `doc/specs/`.
Lưu ý quy trình speckit không tự điền các file trong `Workbook/Day03/`, nên vẫn nên dùng các lệnh `/…` ở trên cho phần nộp bài.

## Bước 4 — Chia sẻ cho cả nhóm qua GitHub

Workspace đã là một git repo, có sẵn tag `baseline` (code gốc + setup, chưa có code tính năng).

```bash
# Một người tạo repo trống trên GitHub (Private), rồi:
git remote set-url origin https://github.com/<tên-nhóm>/medbook-team.git
git push -u origin team-day03 --tags

# Các thành viên khác:
git clone https://github.com/<tên-nhóm>/medbook-team.git
cd medbook-team && git checkout team-day03
./setup.sh   # hoặc setup.ps1
```

Mỗi người nên làm trên nhánh riêng (`git checkout -b <tên>/T1`) rồi tạo Pull Request để nhóm review — khớp với tinh thần
"Human review trước khi chấp nhận code AI" của WB-3.

## Lưu ý

- Repo khoá học có nhánh `day03` chứa **lời giải mẫu** (code + các file workbook đã điền). Workspace này cố ý dựng từ
  `main` và chỉ lấy `doc/specs/` + WB-3, để agent tự sinh code. Có thể dùng nhánh `day03` để đối chiếu **sau khi** làm xong.
- Spec ghi "14 test tích hợp trong `tests/api.test.js`", nhưng code thật có **47 test trong `tests/regression-core.test.js`**.
  `CLAUDE.md` đã dặn agent lấy số thật; đây cũng là một điểm tốt để nêu ở `/readiness`.
- Test dùng chung một database và tự reset dữ liệu, nên **không chạy song song** (`--test-concurrency=1` đã có sẵn).
- Lỗi cổng 55432 hoặc 4300 bị chiếm: tắt PostgreSQL/ứng dụng đang dùng cổng đó (không sửa `docker-compose.yml`, vì spec cấm).
- Reset sạch dữ liệu: `docker compose down -v` rồi `docker compose up -d db`.
