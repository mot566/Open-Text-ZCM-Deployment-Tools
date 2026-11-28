<#
.SYNOPSIS
    Daily source backup and on-demand snapshots for the ZPM Dashboard project.

.DESCRIPTION
    Default mode (no parameters): copies the project sources into
    backup\<yyyy-MM-dd>\ preserving relative structure. At most one backup set
    per day - if today's folder exists it is skipped (use -Force to redo).
    This script must be run BEFORE editing any existing script (mandatory
    workflow, see CLAUDE.md).

    Snapshot mode (-Snapshot "describe-the-milestone"): stages the same sources
    and compresses them to snapshots\<desc>_<yyyyMMdd_HHmm>.zip, keeping the
    newest -SnapshotRetention archives (default 30).

    "Sources" = app\, tools\, Exports\ (incl. sql\), dashboard\, Docs\ and CLAUDE.md.
    Excluded: app\config.cfg (encrypted credentials), app\data.json (result
    cache), any lib\ build folder, and Drivers\ (external JDBC binaries), plus
    the backup\, snapshots\ and logs\ folders themselves.

.PARAMETER Snapshot
    Milestone description. When given, a labelled zip snapshot is created instead
    of the daily folder backup.

.PARAMETER SnapshotRetention
    Number of snapshot archives to keep (oldest are pruned). Default: 30.

.PARAMETER Force
    Recreate today's backup folder even if it already exists.

.PARAMETER ProjectRoot
    Project root. Default: the parent folder of this script's folder.

.EXAMPLE
    .\tools\Backup-Scripts.ps1
    Creates backup\2026-07-24\ once per day.

.EXAMPLE
    .\tools\Backup-Scripts.ps1 -Snapshot "jdbc-data-layer-and-folder-filter"
    Creates snapshots\jdbc-data-layer-and-folder-filter_20260724_1530.zip.

.NOTES
    Copyright: 2026, Oliver Koelsch & Oliver vorm Walde, OpenText
    Version:   1.01
    Changelog:
        1.01 - 2026-07-24 - Include tools\ in the backed-up sources.
        1.00 - 2026-07-24 - Initial version (daily backup, -Snapshot mode with
                            retention, per-day log). Follows the WinPE / Win11
                            builder Backup-Scripts.ps1 convention.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)][string]$Snapshot,
    [Parameter(Mandatory = $false)][ValidateRange(1, 1000)][int]$SnapshotRetention = 30,
    [Parameter(Mandatory = $false)][switch]$Force,
    [Parameter(Mandatory = $false)][string]$ProjectRoot
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not $ProjectRoot) { $ProjectRoot = Split-Path -Parent $PSScriptRoot }
$ProjectRoot = (Resolve-Path -LiteralPath $ProjectRoot).Path.TrimEnd('\')

# ---- logging -------------------------------------------------------------
$logDir  = Join-Path $ProjectRoot 'logs'
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$logFile = Join-Path $logDir ('{0}_BackupScripts.log' -f (Get-Date -Format 'yyyy-MM-dd'))
function Write-Log {
    param([string]$Message, [string]$Level = 'INFO')
    $line = '{0} [{1}] {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Level, $Message
    Add-Content -LiteralPath $logFile -Value $line -Encoding UTF8
    $map = @{ INFO = 'Gray'; OK = 'Green'; WARN = 'Yellow'; ERROR = 'Red'; SKIP = 'DarkGray' }
    Write-Host $line -ForegroundColor ($(if ($map.ContainsKey($Level)) { $map[$Level] } else { 'Gray' }))
}

# ---- source file set (structure-preserving, with exclusions) -------------
$srcFolders  = @('app', 'tools', 'Exports', 'dashboard', 'Docs') |
                    ForEach-Object { Join-Path $ProjectRoot $_ } |
                    Where-Object   { Test-Path -LiteralPath $_ }
$rootFiles   = @('CLAUDE.md', 'claude.md') |
                    ForEach-Object { Join-Path $ProjectRoot $_ } |
                    Where-Object   { Test-Path -LiteralPath $_ }
$excludeName = @('config.cfg', 'data.json')
$excludeSeg  = @('backup', 'snapshots', 'logs', 'lib')

$files = [System.Collections.Generic.List[System.IO.FileInfo]]::new()
foreach ($folder in $srcFolders) {
    Get-ChildItem -LiteralPath $folder -Recurse -File | ForEach-Object {
        $rel = $_.FullName.Substring($ProjectRoot.Length).TrimStart('\')
        $segs = $rel.Split('\')
        if ($excludeName -contains $_.Name) { return }
        if ($segs | Where-Object { $excludeSeg -contains $_ }) { return }
        $files.Add($_)
    }
}
foreach ($rf in $rootFiles) { $files.Add((Get-Item -LiteralPath $rf)) }

function Copy-Sources {
    param([string]$Target)
    foreach ($f in $files) {
        $rel  = $f.FullName.Substring($ProjectRoot.Length).TrimStart('\')
        $dest = Join-Path $Target $rel
        $ddir = Split-Path -Parent $dest
        if (-not (Test-Path -LiteralPath $ddir)) { New-Item -ItemType Directory -Path $ddir -Force | Out-Null }
        Copy-Item -LiteralPath $f.FullName -Destination $dest -Force
    }
}

# ---- snapshot mode -------------------------------------------------------
if ($Snapshot) {
    if ($files.Count -eq 0) { Write-Log 'Nothing to snapshot - no source files found.' 'WARN'; return }
    $snapDir = Join-Path $ProjectRoot 'snapshots'
    New-Item -ItemType Directory -Path $snapDir -Force | Out-Null
    $safe = ($Snapshot -replace '[^\w\-]', '-')
    $zip  = Join-Path $snapDir ('{0}_{1}.zip' -f $safe, (Get-Date -Format 'yyyyMMdd_HHmm'))

    $stage = Join-Path ([IO.Path]::GetTempPath()) ('zpm_snap_{0}' -f (Get-Date -Format 'yyyyMMddHHmmss'))
    New-Item -ItemType Directory -Path $stage -Force | Out-Null
    try {
        Copy-Sources -Target $stage
        if (Test-Path -LiteralPath $zip) { Remove-Item -LiteralPath $zip -Force }
        Add-Type -AssemblyName System.IO.Compression.FileSystem -ErrorAction SilentlyContinue
        [System.IO.Compression.ZipFile]::CreateFromDirectory($stage, $zip)
    } finally {
        if (Test-Path -LiteralPath $stage) { [System.IO.Directory]::Delete($stage, $true) }
    }
    Write-Log ('Snapshot created: {0} ({1} files)' -f $zip, $files.Count) 'OK'

    Get-ChildItem -LiteralPath $snapDir -Filter *.zip |
        Sort-Object LastWriteTime -Descending |
        Select-Object -Skip $SnapshotRetention |
        ForEach-Object { Write-Log ('Pruning old snapshot: {0}' -f $_.Name) 'INFO'; Remove-Item -LiteralPath $_.FullName -Force -ErrorAction SilentlyContinue }
    return
}

# ---- daily folder backup -------------------------------------------------
$backupDir = Join-Path $ProjectRoot ('backup\{0}' -f (Get-Date -Format 'yyyy-MM-dd'))
if ((Test-Path -LiteralPath $backupDir) -and -not $Force) {
    Write-Log ("Today's backup already exists - skipping ({0})" -f $backupDir) 'SKIP'
    return
}
if ($files.Count -eq 0) { Write-Log 'No source files found to back up.' 'WARN'; return }
New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
Copy-Sources -Target $backupDir
Write-Log ('Backup created: {0} ({1} files)' -f $backupDir, $files.Count) 'OK'
