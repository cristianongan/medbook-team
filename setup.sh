#!/usr/bin/env bash
# Kiểm tra công cụ, bật PostgreSQL, cài thư viện, chạy test baseline.
set -e
cd "$(dirname "$0")"
ok=1
for t in git docker node npm claude; do
  if command -v "$t" >/dev/null 2>&1; then echo "[OK]   $t"; else echo "[THIẾU] $t"; ok=0; fi
done
if command -v node >/dev/null 2>&1; then
  major=$(node -p 'process.versions.node.split(".")[0]')
  [ "$major" -ge 22 ] || { echo "[THIẾU] Claude Code cần Node.js >= 22 (đang có $(node -v))"; ok=0; }
fi
[ $ok -eq 1 ] || { echo "Cài các công cụ còn thiếu theo SETUP-AGENT.md rồi chạy lại."; exit 1; }

docker info >/dev/null 2>&1 || { echo "Docker chưa chạy — mở Docker Desktop rồi chạy lại."; exit 1; }
echo "==> Bật PostgreSQL (cổng 55432)"
docker compose up -d db
echo "==> Chờ database sẵn sàng"
for i in $(seq 1 30); do
  docker compose exec -T db pg_isready -U medbook >/dev/null 2>&1 && break
  sleep 1
done
echo "==> npm install"
npm install --no-audit --no-fund
echo "==> Lint + test baseline"
npm run lint
npm test
echo
echo "Xong. Mở agent bằng lệnh:  claude"
echo "Rồi gõ lệnh đầu tiên:      /readiness"
