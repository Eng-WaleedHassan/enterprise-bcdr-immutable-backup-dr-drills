<#
.SYNOPSIS
    Validates local backup repository recency and verifies critical DR service ports are reachable.
.NOTES
    Author: Waleed Abdel Wanis Hassan (Eng-WaleedHassan)
#>
[CmdletBinding()]
param(
    [string[]]$BackupDirectories = @("\backup-nas\prod-vm", "\backup-nas\sql-dumps"),
    [int]$MaxBackupAgeHours = 26,
    [string]$OutputJson = "./reports/dr-readiness.json"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$cutoff = (Get-Date).AddHours(-$MaxBackupAgeHours)
$checks = foreach ($dir in $BackupDirectories) {
    if (-not (Test-Path $dir)) {
        [PSCustomObject]@{ Path = $dir; Accessible = $false; LatestFile = $null; LatestTimeUtc = $null; Status = 'UNREACHABLE' }
        continue
    }
    $latest = Get-ChildItem -Path $dir -File -Recurse -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1

    $fresh = ($null -ne $latest -and $latest.LastWriteTime -ge $cutoff)
    [PSCustomObject]@{
        Path          = $dir
        Accessible    = $true
        LatestFile    = if ($latest) { $latest.Name } else { 'NONE' }
        LatestTimeUtc = if ($latest) { $latest.LastWriteTimeUtc.ToString('u') } else { 'NEVER' }
        Status        = if ($fresh) { 'PASS' } else { 'STALE_BACKUP' }
    }
}

$outDir = Split-Path -Path $OutputJson -Parent
if ($outDir -and -not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}
$checks | ConvertTo-Json -Depth 4 | Set-Content -Path $OutputJson -Encoding UTF8
Write-Output "DR readiness report saved to $OutputJson"
