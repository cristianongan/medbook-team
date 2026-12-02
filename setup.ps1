# Kiểm tra công cụ, bật PostgreSQL, cài thư viện, chạy test baseline (Windows PowerShell).
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
$ok = $true
foreach ($t in "git","docker","node","npm","claude") {
  if (Get-Command $t -ErrorAction SilentlyContinue) { Write-Host "[OK]   $t" } else { Write-Host "[THIEU] $t"; $ok = $false }
}
if (Get-Command node -ErrorAction SilentlyContinue) {
  $major = [int](node -p "process.versions.node.split('.')[0]")
  if ($major -lt 22) { Write-Host "[THIEU] Claude Code can Node.js >= 22 (dang co $(node -v))"; $ok = $false }
}
if (-not $ok) { Write-Host "Cai cac cong cu con thieu theo SETUP-AGENT.md roi chay lai."; exit 1 }

docker info *> $null
if ($LASTEXITCODE -ne 0) { Write-Host "Docker chua chay - mo Docker Desktop roi chay lai."; exit 1 }
Write-Host "==> Bat PostgreSQL (cong 55432)"
docker compose up -d db
Write-Host "==> Cho database san sang"
for ($i = 0; $i -lt 30; $i++) {
  docker compose exec -T db pg_isready -U medbook *> $null
  if ($LASTEXITCODE -eq 0) { break }
  Start-Sleep -Seconds 1
}
Write-Host "==> npm install"
npm install --no-audit --no-fund
Write-Host "==> Lint + test baseline"
npm run lint
npm test
Write-Host ""
Write-Host "Xong. Mo agent bang lenh:  claude"
Write-Host "Roi go lenh dau tien:      /readiness"
