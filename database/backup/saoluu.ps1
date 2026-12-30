<#
.SYNOPSIS
    Sao luu CSDL PostgreSQL DT11Jobs bang pg_dump dinh dang custom (.dump).
    Phu trach: Le Viet Anh (Issue #12 - M4).
#>
param(
    [string]$Container = "dt11postgres",
    [string]$ThuMucLuu = "$PSScriptRoot\banluu"
)

$ErrorActionPreference = "Stop"

# Doc bien moi truong tu tep .env o thu muc goc du an
$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..\..")
$envFile = Join-Path $repoRoot ".env"
$pgUser = "postgres"
$pgDb = "tuyendungdt11"

if (Test-Path $envFile) {
    Get-Content $envFile | ForEach-Object {
        if ($_ -match '^\s*POSTGRES_USER\s*=\s*(.+)$') { $pgUser = $Matches[1].Trim() }
        if ($_ -match '^\s*POSTGRES_DB\s*=\s*(.+)$') { $pgDb = $Matches[1].Trim() }
    }
}

if (-not (Test-Path $ThuMucLuu)) {
    New-Item -ItemType Directory -Path $ThuMucLuu -Force | Out-Null
}

$thoiGian = Get-Date -Format "yyyyMMdd_HHmmss"
$tepDich = Join-Path $ThuMucLuu ("dt11_${pgDb}_${thoiGian}.dump")

Write-Host "[1/2] Dang sao luu CSDL '$pgDb' tu container '$Container'..."
docker exec $Container pg_dump -U $pgUser -d $pgDb -Fc -f "/tmp/dt11_backup_${thoiGian}.dump"
if ($LASTEXITCODE -ne 0) { throw "Loi khi chay pg_dump trong container $Container" }

docker cp "${Container}:/tmp/dt11_backup_${thoiGian}.dump" $tepDich
docker exec $Container rm -f "/tmp/dt11_backup_${thoiGian}.dump"

$sizeKb = [Math]::Round((Get-Item $tepDich).Length / 1KB, 2)
Write-Host "[2/2] Sao luu thanh cong: $tepDich ($sizeKb KB)"
