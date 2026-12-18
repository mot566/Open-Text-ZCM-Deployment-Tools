<#
.SYNOPSIS
    Builds the OpenText ZCM Deployment Tools setup (Inno Setup) from the
    dist\ folders of the individual git projects.

.DESCRIPTION
    1. Extracts the reference ZIP (OpenText_ZCM_Deployment.zip) - it serves as
       fallback for stale dist\ folders. Files no git project builds
       (DTConfigEditor templates, ZmanLauncher) are kept in src\.
       GitExports in the cfg are exported from their git ref to build\git-export.
    2. Stages every file listed in tools\Build-Dist.cfg.psd1 into
       build\staging\ using the folder layout the .iss expects. When a
       Fallback exists, the newer file wins (FileVersion, then LastWriteTime).
    3. Copies the root assets from src\ (iss, png, jpg, txt, ico).
       Text files are staged as UTF-8 with BOM so Inno Setup shows umlauts.
    4. Compares the versions in src\info.txt with the staged executables;
       -UpdateInfo rewrites src\info.txt with the detected versions.
    5. Compiles the setup with ISCC into releases\OT_ZCM_DeploymentTools.exe and
       zips it with CHANGELOG.md and README.md (as readme.txt) into
       releases\OT_ZCM_DeploymentTools_v<version>.zip.

.PARAMETER ConfigPath
    Path to the build configuration. Default: tools\Build-Dist.cfg.psd1.

.PARAMETER UpdateInfo
    Writes the detected program versions back into src\info.txt.

.PARAMETER NoCompile
    Stops after staging and the version check (no ISCC run).

.EXAMPLE
    .\tools\Build-Dist.ps1 -UpdateInfo

.NOTES
    Copyright by Oliver vorm Walde, Opentext 2026
    Version:   1.05
    Changelog:
        1.05 - 2026-12-18 - GitExports: dist\ folders can be taken from a git ref (e.g. origin/main)
                            instead of the working folder of the project.
        1.04 - 2026-12-11 - Version check accepts wildcards and reads the version from the file
                            name (-v1.2.3) when the file has no FileVersion (ZmanLauncher ZIP);
                            warns when a wildcard matches more than one file.
        1.03 - 2026-11-29 - Release ZIP also contains CHANGELOG.md and README.md (as readme.txt).
        1.02 - 2026-11-28 - Setup exe is named OT_ZCM_DeploymentTools.exe (no version);
                            the release ZIP keeps the version (OT_ZCM_DeploymentTools_v<ver>.zip).
        1.01 - 2026-11-28 - Identical Source/Fallback content (SHA256) keeps the git dist file
                            instead of warning about a newer timestamp.
        1.00 - 2026-11-28 - Initial version: staging from git dist\ folders,
                            ZIP fallback, info.txt version check/update,
                            ISCC compile, release ZIP.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)][string]$ConfigPath,
    [Parameter(Mandatory = $false)][switch]$UpdateInfo,
    [Parameter(Mandatory = $false)][switch]$NoCompile
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ExportDirs = @{}

$ProjectRoot = Split-Path -Parent $PSScriptRoot
if (-not $ConfigPath) { $ConfigPath = Join-Path $PSScriptRoot 'Build-Dist.cfg.psd1' }
$LogDir = Join-Path $ProjectRoot 'logs'
if (-not (Test-Path $LogDir)) { New-Item -ItemType Directory -Path $LogDir | Out-Null }
$LogFile = Join-Path $LogDir ('Build-Dist_{0:yyyy-MM-dd}.log' -f (Get-Date))

function Write-Log {
    param(
        [Parameter(Mandatory = $true)][string]$Message,
        [ValidateSet('INFO', 'OK', 'WARN', 'ERROR')][string]$Severity = 'INFO',
        [string]$Component = 'Build-Dist'
    )
    $line = '{0:yyyy-MM-dd HH:mm:ss} [{1}] [{2}] {3}' -f (Get-Date), $Severity, $Component, $Message
    $color = @{ INFO = 'Gray'; OK = 'Green'; WARN = 'Yellow'; ERROR = 'Red' }[$Severity]
    Write-Host $line -ForegroundColor $color
    Add-Content -Path $LogFile -Value $line -Encoding UTF8
}

function Resolve-Token {
    param([string]$Path)
    $p = $Path.Replace('{GitHub}', $cfg.GitHubRoot).Replace('{Zip}', $ZipDir).Replace('{Src}', $SrcDir)
    foreach ($k in $ExportDirs.Keys) { $p = $p.Replace($k, $ExportDirs[$k]) }
    [Environment]::ExpandEnvironmentVariables($p)
}

function Export-GitFolder {
    # Exports one folder of a git ref to <ProjectRoot>\<Target> and returns the path of that folder.
    param([hashtable]$Export)
    $target = Join-Path $ProjectRoot $Export.Target
    if (Test-Path $target) { Remove-Item $target -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $target | Out-Null
    # git writes progress to stderr; with 'Stop' PowerShell 5.1 would turn that into an exception
    $ErrorActionPreference = 'Continue'
    & git -C $Export.Repo fetch --quiet $Export.Remote
    if ($LASTEXITCODE -ne 0) { Write-Log "git fetch failed in $($Export.Repo) - using the last known $($Export.Ref)" -Severity WARN }
    $commit = & git -C $Export.Repo log -1 --date=short '--format=%h %ad' $Export.Ref
    if ($LASTEXITCODE -ne 0) { throw "git ref $($Export.Ref) not found in $($Export.Repo)" }
    $zip = "$target.zip"
    & git -C $Export.Repo -c core.autocrlf=false archive --format=zip -o $zip $Export.Ref $Export.Path
    if ($LASTEXITCODE -ne 0) { throw "git archive failed: $($Export.Repo) $($Export.Ref) $($Export.Path)" }
    $ErrorActionPreference = 'Stop'
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::ExtractToDirectory($zip, $target)
    Remove-Item $zip -Force
    Write-Log "Git export $($Export.Repo) $($Export.Ref) ($commit) -> $($Export.Target)" -Severity OK
    return (Join-Path $target $Export.Path)
}

function Get-FileVersionSafe {
    param([string]$Path)
    $v = (Get-Item $Path).VersionInfo.FileVersion
    if ($v -and $v -match '^\d+(\.\d+){1,3}') { return [version]$Matches[0] }
    return $null
}

function Select-NewerFile {
    param([string]$Primary, [string]$Secondary)
    $hasP = $Primary -and (Test-Path $Primary)
    $hasS = $Secondary -and (Test-Path $Secondary)
    if ($hasP -and -not $hasS) { return $Primary }
    if ($hasS -and -not $hasP) { return $Secondary }
    if (-not $hasP -and -not $hasS) { return $null }
    if ((Get-FileHash $Primary).Hash -eq (Get-FileHash $Secondary).Hash) { return $Primary }
    $vp = Get-FileVersionSafe $Primary; $vs = Get-FileVersionSafe $Secondary
    if ($vp -and $vs) { if ($vs -gt $vp) { return $Secondary } else { return $Primary } }
    if ((Get-Item $Secondary).LastWriteTime -gt (Get-Item $Primary).LastWriteTime) { return $Secondary }
    return $Primary
}

function Get-StagedVersion {
    # Version of a staged file: FileVersion, else "-v1.2.3" in the file name. Wildcards allowed.
    param([string]$Path, [string]$Label)
    $items = @(Get-Item -Path $Path -ErrorAction SilentlyContinue)
    if ($items.Count -eq 0) { Write-Log "info.txt: $Label - no staged file matches $Path" -Severity WARN; return $null }
    if ($items.Count -gt 1) { Write-Log "info.txt: $Label - $($items.Count) files match $Path ($(($items | ForEach-Object Name) -join ', '))" -Severity WARN }
    $item = $items | Sort-Object Name | Select-Object -Last 1
    $v = Get-FileVersionSafe $item.FullName
    if ($v) { return $v }
    if ($item.BaseName -match '-v(\d+(?:\.\d+){1,3})$') { return [version]$Matches[1] }
    Write-Log "info.txt: $Label - no version found in $($item.Name)" -Severity WARN
    return $null
}

function Format-VersionLike {
    # Formats $Version with the same number of parts as $Template (min. 2).
    param([version]$Version, [string]$Template)
    $parts = [Math]::Max(2, $Template.Split('.').Count)
    $all = @($Version.Major, $Version.Minor, [Math]::Max(0, $Version.Build), [Math]::Max(0, $Version.Revision))
    ($all[0..($parts - 1)]) -join '.'
}

try {
    $cfg      = Import-PowerShellDataFile -Path $ConfigPath
    $SrcDir   = Join-Path $ProjectRoot 'src'
    $Staging  = Join-Path $ProjectRoot $cfg.StagingDir
    $ZipDir   = Join-Path $ProjectRoot $cfg.ZipExtractDir
    $OutDir   = Join-Path $ProjectRoot $cfg.OutputDir
    Write-Log "Build of installer version $($cfg.InstallerVersion) started"

    # --- 1. Reference ZIP
    if (Test-Path $ZipDir) { Remove-Item $ZipDir -Recurse -Force }
    if (Test-Path $cfg.ReferenceZip) {
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [System.IO.Compression.ZipFile]::ExtractToDirectory($cfg.ReferenceZip, $ZipDir)
        Write-Log "Reference ZIP extracted: $($cfg.ReferenceZip)" -Severity OK
    }
    else { Write-Log "Reference ZIP not found: $($cfg.ReferenceZip)" -Severity WARN }

    # --- 1b. dist\ folders from a git ref
    if ($cfg.ContainsKey('GitExports')) {
        foreach ($g in $cfg.GitExports) { $ExportDirs[$g.Token] = Export-GitFolder $g }
    }

    # --- 2. Staging
    if (Test-Path $Staging) { Remove-Item $Staging -Recurse -Force }
    New-Item -ItemType Directory -Path $Staging | Out-Null
    $missing = 0
    foreach ($f in $cfg.Files) {
        $target = Join-Path $Staging $f.Target
        $src = Resolve-Token $f.Source
        if ($f.ContainsKey('Directory') -and $f.Directory) {
            if (-not (Test-Path $src)) { Write-Log "Missing folder: $src" -Severity ERROR; $missing++; continue }
            New-Item -ItemType Directory -Force -Path $target | Out-Null
            Copy-Item -Path (Join-Path $src '*') -Destination $target -Recurse -Force
            Write-Log "Folder  $($f.Target)  <-  $src"
            continue
        }
        $fallback = if ($f.ContainsKey('Fallback')) { Resolve-Token $f.Fallback } else { $null }
        $chosen = Select-NewerFile -Primary $src -Secondary $fallback
        if (-not $chosen) { Write-Log "Missing file: $src" -Severity ERROR; $missing++; continue }
        if ($fallback -and $chosen -eq $fallback -and (Test-Path $src)) {
            Write-Log "$($f.Target): git dist is older, using fallback $fallback" -Severity WARN
        }
        New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
        Copy-Item -Path $chosen -Destination $target -Force
        $v = Get-FileVersionSafe $target
        Write-Log ('File    {0}{1}  <-  {2}' -f $f.Target, $(if ($v) { " (v$v)" } else { '' }), $chosen)
    }
    if ($missing -gt 0) { throw "$missing source(s) missing - see log $LogFile" }

    # --- 3. Root assets (text files with UTF-8 BOM for Inno Setup)
    $utf8Bom = New-Object System.Text.UTF8Encoding($true)
    foreach ($a in $cfg.SrcAssets) {
        $p = Join-Path $SrcDir $a
        if (-not (Test-Path $p)) { throw "Missing asset: $p" }
        if ($a -like '*.txt') {
            $text = [System.IO.File]::ReadAllText($p, [System.Text.Encoding]::UTF8)
            [System.IO.File]::WriteAllText((Join-Path $Staging $a), $text, $utf8Bom)
        }
        else { Copy-Item $p $Staging -Force }
    }
    Write-Log "Root assets staged ($($cfg.SrcAssets.Count))" -Severity OK

    # --- 4. info.txt version check / update
    $infoPath = Join-Path $SrcDir 'info.txt'
    $info = [System.IO.File]::ReadAllText($infoPath, [System.Text.Encoding]::UTF8)
    $changed = $false
    foreach ($vc in $cfg.VersionCheck) {
        $exeVer = Get-StagedVersion -Path (Join-Path $Staging $vc.Exe) -Label $vc.Label
        if (-not $exeVer) { continue }
        $rx = '(?m)^(\d+\.\s+' + [regex]::Escape($vc.Label) + '\s+)(\d+(?:\.\d+)+)'
        $m = [regex]::Match($info, $rx)
        if (-not $m.Success) { Write-Log "info.txt: entry '$($vc.Label)' not found" -Severity WARN; continue }
        $want = Format-VersionLike -Version $exeVer -Template $m.Groups[2].Value
        if ($m.Groups[2].Value -eq $want) { Write-Log "info.txt: $($vc.Label) $want OK"; continue }
        Write-Log "info.txt: $($vc.Label) $($m.Groups[2].Value) -> $want" -Severity WARN
        $info = $info.Substring(0, $m.Groups[2].Index) + $want + $info.Substring($m.Groups[2].Index + $m.Groups[2].Length)
        $changed = $true
    }
    if ($changed -and $UpdateInfo) {
        [System.IO.File]::WriteAllText($infoPath, $info, $utf8Bom)
        [System.IO.File]::WriteAllText((Join-Path $Staging 'info.txt'), $info, $utf8Bom)
        Write-Log 'src\info.txt updated with the detected versions' -Severity OK
    }
    elseif ($changed) { Write-Log 'info.txt is out of date - rerun with -UpdateInfo' -Severity WARN }

    if ($NoCompile) { Write-Log 'Staging finished (-NoCompile)' -Severity OK; return }

    # --- 5. Compile
    $iscc = [Environment]::ExpandEnvironmentVariables($cfg.IsccPath)
    if (-not (Test-Path $iscc)) { throw "ISCC not found: $iscc" }
    if (-not (Test-Path $OutDir)) { New-Item -ItemType Directory -Path $OutDir | Out-Null }
    $iss = Join-Path $Staging $cfg.IssFile
    $isccArgs = @('/Q', "/DMyAppVersion=$($cfg.InstallerVersion)", "/O$OutDir", $iss)
    Write-Log "ISCC $($isccArgs -join ' ')"
    & $iscc @isccArgs 2>&1 | ForEach-Object { Write-Log "$_" -Component 'ISCC' }
    if ($LASTEXITCODE -ne 0) { throw "ISCC failed with exit code $LASTEXITCODE" }

    $setup = Join-Path $OutDir 'OT_ZCM_DeploymentTools.exe'
    if (-not (Test-Path $setup)) { throw "Setup not found after compile: $setup" }
    $zip = Join-Path $OutDir ("OT_ZCM_DeploymentTools_v{0}.zip" -f $cfg.InstallerVersion)
    if (Test-Path $zip) { Remove-Item $zip -Force }
    # ZIP content: setup exe + CHANGELOG.md + README.md as readme.txt
    $zipStage = Join-Path $ProjectRoot 'build\zip'
    if (Test-Path $zipStage) { Remove-Item $zipStage -Recurse -Force }
    New-Item -ItemType Directory -Path $zipStage | Out-Null
    Copy-Item $setup $zipStage
    Copy-Item (Join-Path $ProjectRoot 'CHANGELOG.md') $zipStage
    $readme = [System.IO.File]::ReadAllText((Join-Path $ProjectRoot 'README.md'), [System.Text.Encoding]::UTF8)
    [System.IO.File]::WriteAllText((Join-Path $zipStage 'readme.txt'), $readme, $utf8Bom)
    Compress-Archive -Path (Join-Path $zipStage '*') -DestinationPath $zip
    $hash = (Get-FileHash $setup -Algorithm SHA256).Hash
    Set-Content -Path (Join-Path $OutDir 'SHA256SUMS.txt') -Value ("{0}  {1}" -f $hash, (Split-Path $setup -Leaf)) -Encoding ASCII
    Write-Log ("Setup created: {0} ({1:N1} MB), SHA256 {2}" -f $setup, ((Get-Item $setup).Length / 1MB), $hash) -Severity OK
}
catch {
    Write-Log $_.Exception.Message -Severity ERROR
    exit 1
}
