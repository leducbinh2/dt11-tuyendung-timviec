<#
.SYNOPSIS
    Phuc hoi CSDL PostgreSQL DT11Jobs tu tep .dump bang pg_restore.
    Phu trach: Le Viet Anh (Issue #12 - M4).
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$TepSaoLuu,
    [string]$Container = "dt11postgres"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $TepSaoLuu)) {
    throw "Khong tim thay tep sao luu: $TepSaoLuu"
}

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

$tmpName = "dt11_restore_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".dump"
Write-Host "[1/3] Dang chep tep sao luu vao container '$Container'..."
docker cp (Resolve-Path $TepSaoLuu) "${Container}:/tmp/$tmpName"

Write-Host "[2/3] Dang chay pg_restore --clean --if-exists vao '$pgDb'..."
docker exec $Container pg_restore -U $pgUser -d $pgDb --clean --if-exists --no-owner "/tmp/$tmpName"
$exitCode = $LASTEXITCODE
docker exec $Container rm -f "/tmp/$tmpName"

if ($exitCode -ne 0) {
    Write-Warning "pg_restore ket thuc voi ma $exitCode (kiem tra lai chi tiet log phia tren)."
}

Write-Host "[3/3] Kiem tra so luong ban ghi sau phuc hoi:"
docker exec $Container psql -U $pgUser -d $pgDb -c "SELECT 'nguoidung' AS bang, COUNT(*) FROM nguoidung UNION ALL SELECT 'vieclam', COUNT(*) FROM vieclam UNION ALL SELECT 'donungtuyen', COUNT(*) FROM donungtuyen;"
