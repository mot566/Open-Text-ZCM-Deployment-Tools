  #requires -Version 5.1
<#
OpenText ZENworks WinPE – Golden Image Capture (v3.1)
(c) Oliver vorm Walde, Opentext

Features:
- Automatically find offline Windows drive
- Edition/language (all languages -> TwoLetter ISO)/build via DISM
- 4 ZMG images partition-wise (EFI/RECOVERY/RESERVED/WINDOWS)
- Log to X:\Windows\system32
- Reset hard drive to initial state
- zisedit -c at the end
- Shutdown default ON

Notes:
- WinPE img.exe expects parameters with ‘-’ and supports -make/-proxy.
- For -make -proxy, if no folder is specified in the path, the image will end up in the default images directory; subdirectories are NOT created automatically.
#>

#region ====== KONFIG ======
$ImgExe      = "X:\\Windows\\System32\\img.exe"  # Pfad zu img.exe

# Target subfolder under .../content-repo/images (MUST exist). Leave blank => default images root.
$AddedPath   = ""   # z.B. 'W11' oder '' (leer)

$CompLevel   = 1        # 0-9
$DoShutdown  = $true   # TEST: default AUS
$LogRoot     = "X:\\Windows\\system32"

# Language in the file name: TwoLetter (DE, EN, FR, ...)
$LanguageTokenMode = 'TwoLetter'

# Partition detection:
# - $AutoDetectPartitions = $true  => DISKPART parsing (recommended)
# - $AutoDetectPartitions = $false => use $PartitionLayout manually
$AutoDetectPartitions = $true

# Manual fallback (only if AutoDetectPartitions = $false)
# Standard UEFI/GPT layout is often: 1=Recovery, 2=EFI, 3=Reserved (MSR), 4=WINDOWS
# Prefer AutoDetect.
$PartitionLayout = [ordered]@{
    RECOVERY = 1
    EFI      = 2
    RESERVED = 3
    WINDOWS  = 4
}

# Feature-Release Mapping über Buildnummer (ergänze bei Bedarf)
$BuildToFeature = @{
    22631 = '23H2'
    26100 = '24H2'
    26200 = '25H2'
    26300 = '26H2'
}
#endregion

#region ====== LOGGING ======
$ts = Get-Date -Format "yyyyMMdd_HHmmss"
$LogFile = Join-Path $LogRoot "ZCM_GoldenCapture_${ts}.log"

function Write-Log {
    param([string]$Message, [ValidateSet('INFO','WARN','ERROR')] [string]$Level='INFO')
    $line = "{0} [{1}] {2}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Level, $Message
    $line | Tee-Object -FilePath $LogFile -Append | Out-Host
}

function Invoke-Native {
    param(
        [Parameter(Mandatory)][string]$FilePath,
        [string[]]$Arguments = @(),
        [int[]]$SuccessExitCodes = @(0),
        [switch]$LogOutput
    )

    Write-Log "RUN: $FilePath $($Arguments -join ' ')"
    $out = & $FilePath @Arguments 2>&1
    $code = $LASTEXITCODE

    if ($LogOutput) {
        $out | ForEach-Object { Write-Log "  $($_)" }
    }

    Write-Log "EXITCODE: $code"

    if ($SuccessExitCodes -notcontains $code) {
        throw "Command failed ($FilePath). ExitCode=$code"
    }

    return $out
}
#endregion

#region ====== HELPERS ======
function Get-LanguageToken {
    param([string]$IetfTag)

    if ([string]::IsNullOrWhiteSpace($IetfTag)) {
        return 'UNK'
    }

    $tag = $IetfTag.Trim() -replace '_','-'

    $two = $null
    try {
        $ci = [System.Globalization.CultureInfo]::GetCultureInfo($tag)
        $two = $ci.TwoLetterISOLanguageName.ToUpper()
    } catch {
        $two = ($tag.Split('-')[0]).ToUpper()
    }

    switch ($LanguageTokenMode) {
        'TwoLetter'  { return $two }
        'LangRegion' {
            if ($tag -match '-') {
                $reg = ($tag.Split('-')[1]).ToUpper()
                return "$two$reg"
            }
            return $two
        }
        'IETF'       { return $tag }
        'Underscore' { return ($tag -replace '-','_') }
        default      { return $two }
    }
}

function Join-ServerImagePath {
    param(
        [string]$Folder,
        [string]$FileName
    )

    if ([string]::IsNullOrWhiteSpace($Folder)) {
        # No folder specified => only filename.
        # ZENworks stores it in the default images directory when no folders are specified. citeturn2search8
        return $FileName
    }

    # Normalize: remove leading/trailing slashes
    $f = $Folder.Trim().TrimStart('\','/').TrimEnd('\','/')
    return "$f\\$FileName"
}
#endregion

#region ====== PROXYADDR AUTO ======
$SettingsCandidates = @(
    'X:\\settings.txt',
    'X:\\ZENworks\\settings.txt',
    'X:\\Windows\\Temp\\settings.txt',
    'X:\\Windows\\System32\\settings.txt'
)

function Resolve-ZcmProxyAddr {
    if (-not [string]::IsNullOrWhiteSpace($env:PROXYADDR)) { return $env:PROXYADDR }

    foreach ($p in $SettingsCandidates) {
        if (Test-Path $p) {
            try {
                $line = Get-Content -LiteralPath $p -ErrorAction Stop |
                    Where-Object { $_ -match '^\s*PROXYADDR\s*=' } |
                    Select-Object -First 1
                if ($line) {
                    $val = ($line -split '=',2)[1].Trim()
                    if ($val) { return $val }
                }
            } catch {}
        }
    }

    return $null
}
#endregion

#region ====== OFFLINE WINDOWS DRIVE ======
function Find-OfflineWindowsDrive {
    $drives = Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Name -ne 'X' }

    foreach ($d in $drives) {
        $soft = Join-Path $d.Root 'Windows\System32\Config\SOFTWARE'
        $sys  = Join-Path $d.Root 'Windows\System32\Config\SYSTEM'
        if ([System.IO.File]::Exists($soft) -and [System.IO.File]::Exists($sys)) {
            return ($d.Name + ':')
        }
    }

    return $null
}
#endregion

#region ====== OS DETECTION VIA DISM ======
function Get-OfflineWindowsInfoDism {
    param([Parameter(Mandatory)][string]$WindowsDrive)

    $image = "$WindowsDrive\\"  # dism expects trailing backslash

    $edOut = Invoke-Native -FilePath 'dism.exe' -Arguments @('/English', "/Image:$image", '/Get-CurrentEdition') -LogOutput
    $editionLine = ($edOut | Where-Object { $_ -match '^\s*Current Edition\s*:\s*' } | Select-Object -First 1)
    $edition = if ($editionLine) { ($editionLine -split ':',2)[1].Trim() } else { $null }

    $intlOut = Invoke-Native -FilePath 'dism.exe' -Arguments @('/English', "/Image:$image", '/Get-Intl') -LogOutput
    $uiLine = ($intlOut | Where-Object { $_ -match '^\s*Default system UI language\s*:\s*' } | Select-Object -First 1)
    $ui = if ($uiLine) { ($uiLine -split ':',2)[1].Trim() } else { $null }

    $imgVerLine = ($intlOut | Where-Object { $_ -match '^\s*Image Version\s*:\s*' } | Select-Object -First 1)
    $imgVer = if ($imgVerLine) { ($imgVerLine -split ':',2)[1].Trim() } else { $null }

    $build = $null
    if ($imgVer -match '10\.0\.(\d+)\.') { $build = [int]$matches[1] }

    $feature = $null
    if ($build -and $BuildToFeature.ContainsKey($build)) { $feature = $BuildToFeature[$build] }
    if (-not $feature -and $build) { $feature = "Build$build" }

    $lang2 = Get-LanguageToken -IetfTag $ui

    $edShort = 'UNK'
    if ($edition -match 'Enterprise') { $edShort = 'EE' }
    elseif ($edition -match 'Professional') { $edShort = 'PRO' }
    elseif ($edition -match 'Education') { $edShort = 'EDU' }

    [pscustomobject]@{
        WindowsDrive   = $WindowsDrive
        Edition        = $edition
        EditionShort   = $edShort
        DefaultUILang  = $ui
        Lang2          = $lang2
        ImageVersion   = $imgVer
        Build          = $build
        Feature        = $feature
    }
}
#endregion

#region ====== PARTITION LAYOUT AUTO (DISKPART) ======
function Convert-SizeToMB {
    param([string]$SizeText)
    if ([string]::IsNullOrWhiteSpace($SizeText)) { return $null }

    $t = $SizeText.Trim()
    if ($t -match '^(\d+(?:\.\d+)?)\s*GB$') { return [int]([double]$matches[1] * 1024) }
    if ($t -match '^(\d+(?:\.\d+)?)\s*MB$') { return [int]([double]$matches[1]) }
    if ($t -match '^(\d+(?:\.\d+)?)\s*KB$') { return [int]([double]$matches[1] / 1024) }
    return $null
}

function Get-PartitionLayoutDiskpart {
    <#
    Erwartet GPT/UEFI. Diskpart list partition gibt Types: System, Reserved, Primary, Recovery.
    Wir nehmen:
    - EFI      = Type 'System'
    - RESERVED = Type 'Reserved'
    - RECOVERY = Type 'Recovery'
    - WINDOWS  = größte Type 'Primary'
    #>

    $dpScript = @(
        'select disk 0',
        'list partition',
        'exit'
    )

    $tmp = Join-Path $env:TEMP "dp_${ts}.txt"
    $dpScript | Set-Content -LiteralPath $tmp -Encoding ASCII

    $out = Invoke-Native -FilePath 'diskpart.exe' -Arguments @('/s', $tmp) -LogOutput

    $parts = @()
    foreach ($line in $out) {
        # Example: "  Partition 1    System             100 MB  1024 KB"
        if ($line -match '^\s*Partition\s+(\d+)\s+(System|Reserved|Primary|Recovery)\s+(.+?)\s+\d') {
            $num = [int]$matches[1]
            $typ = $matches[2]
            # size is tricky; take last size token like "100 MB" or "8 GB"
            # We'll find the first occurrence of "<num> <unit>" after type
            $sizeMatch = [regex]::Match($line, '(\d+(?:\.\d+)?)\s*(KB|MB|GB)')
            $sizeTxt = $sizeMatch.Value
            $sizeMB = Convert-SizeToMB $sizeTxt
            $parts += [pscustomobject]@{ Number=$num; Type=$typ; SizeText=$sizeTxt; SizeMB=$sizeMB; Raw=$line }
        }
    }

    if (-not $parts) {
        throw "diskpart parsing failed (no partitions detected)."
    }

    Write-Log "diskpart detected partitions:" 
    $parts | Sort-Object Number | ForEach-Object { Write-Log ("  #{0} {1} {2}" -f $_.Number,$_.Type,$_.SizeText) }

    $efi = ($parts | Where-Object Type -eq 'System' | Sort-Object Number | Select-Object -First 1).Number
    $msr = ($parts | Where-Object Type -eq 'Reserved' | Sort-Object Number | Select-Object -First 1).Number
    $rec = ($parts | Where-Object Type -eq 'Recovery' | Sort-Object Number | Select-Object -First 1).Number

    $prim = $parts | Where-Object Type -eq 'Primary'
    $win = ($prim | Sort-Object SizeMB -Descending | Select-Object -First 1).Number

    if (-not $efi -or -not $msr -or -not $win) {
        throw "diskpart could not map all required partitions (EFI/Reserved/Windows)."
    }

    # Recovery is optional in some layouts; fallback to 1 if missing
    if (-not $rec) {
        Write-Log "No Recovery partition detected via diskpart; using fallback RECOVERY=1" 'WARN'
        $rec = 1
    }

    return [ordered]@{
        RECOVERY = $rec
        EFI      = $efi
        RESERVED = $msr
        WINDOWS  = $win
    }
}
#endregion

#region ====== IMAGING ======
function Capture-Partitions {
    param(
        [Parameter(Mandatory)][string]$Prefix,
        [Parameter(Mandatory)][hashtable]$Layout
    )

    $fileEFI = "${Prefix}_EFI.zmg"
    $fileREC = "${Prefix}_RECOVERY.zmg"
    $fileRES = "${Prefix}_RESERVED.zmg"
    $fileWIN = "${Prefix}_WINDOWS.zmg"

    $jobs = @(
        @{ Name='RECOVERY'; File=(Join-ServerImagePath $AddedPath $fileREC); Exclude=@($Layout.EFI,$Layout.RESERVED,$Layout.WINDOWS) },
        @{ Name='EFI';      File=(Join-ServerImagePath $AddedPath $fileEFI); Exclude=@($Layout.RECOVERY,$Layout.RESERVED,$Layout.WINDOWS) },
        @{ Name='RESERVED'; File=(Join-ServerImagePath $AddedPath $fileRES); Exclude=@($Layout.RECOVERY,$Layout.EFI,$Layout.WINDOWS) },
        @{ Name='WINDOWS';  File=(Join-ServerImagePath $AddedPath $fileWIN); Exclude=@($Layout.RECOVERY,$Layout.EFI,$Layout.RESERVED) }
    )

    foreach ($j in $jobs) {
        Write-Log "--- Capturing $($j.Name) -> $($j.File)" 'INFO'
        $args = @('-make','-proxy', $j.File, "-comp=$CompLevel")
        foreach ($x in $j.Exclude) { $args += "-x$x" }

        # If the path contains a folder, it must exist (ZENworks does not create it)
        Invoke-Native -FilePath $ImgExe -Arguments $args -LogOutput
    }
}
#endregion

#region ====== MAIN ======
try {
    Write-Log "=== ZCM WinPE Golden Capture START ==="
    Write-Log "LogFile: $LogFile"

    if (-not (Test-Path $ImgExe)) { throw "img.exe not found at $ImgExe" }

    $proxy = Resolve-ZcmProxyAddr
    if (-not $proxy) { throw "Could not auto-detect PROXYADDR." }
    $env:PROXYADDR = $proxy
    Write-Log "Using PROXYADDR=$($env:PROXYADDR)"

    # Offline Windows
    $winDrive = Find-OfflineWindowsDrive
    if (-not $winDrive) { throw "Could not find offline Windows installation (BitLocker locked?)." }
    Write-Log "Offline Windows detected on drive: $winDrive"

    $info = Get-OfflineWindowsInfoDism -WindowsDrive $winDrive
    Write-Log ("Detected (DISM): Edition='{0}', Feature='{1}', Lang='{2}', ImageVersion='{3}'" -f $info.Edition,$info.Feature,$info.Lang2,$info.ImageVersion)

    $prefix = "W11_{0}_{1}_{2}_x64" -f $info.Feature, $info.Lang2, $info.EditionShort
    Write-Log "Image prefix: $prefix"

    # Partition layout
    if ($AutoDetectPartitions) {
        $layout = Get-PartitionLayoutDiskpart
        Write-Log ("Partition layout (auto): RECOVERY={0}, EFI={1}, RESERVED={2}, WINDOWS={3}" -f $layout.RECOVERY,$layout.EFI,$layout.RESERVED,$layout.WINDOWS)
    } else {
        $layout = $PartitionLayout
        Write-Log ("Partition layout (manual): RECOVERY={0}, EFI={1}, RESERVED={2}, WINDOWS={3}" -f $layout.RECOVERY,$layout.EFI,$layout.RESERVED,$layout.WINDOWS)
    }

    # Capture
    Capture-Partitions -Prefix $prefix -Layout $layout

    # OPTIONAL (AUSKOMMENTIERT): Completely reset hard drive to ‘clean’ state
    # WARNING: This will delete ALL partitions on disk 0 (data loss)..
    Write-Log "[WIPE] Deleting all partitions on disk (img -pd -all)" 'WARN'
    Invoke-Native -FilePath $ImgExe -Arguments @('-pd','-all') -SuccessExitCodes @(0) -LogOutput

    # Clear ISD
    Write-Log "Clearing Image-Safe Data fields (zisedit -c)"
    Invoke-Native -FilePath 'zisedit.exe' -Arguments @('-c') -SuccessExitCodes @(0,1) -LogOutput

    Write-Log "=== ZCM WinPE Golden Capture SUCCESS ==="

    if ($DoShutdown) {
        Write-Log "Shutdown enabled -> shutting down..."
        Invoke-Native -FilePath 'wpeutil.exe' -Arguments @('shutdown') -SuccessExitCodes @(0) -LogOutput
    } else {
        Write-Log "Shutdown disabled (testing mode)."
    }
}
catch {
    Write-Log ("FAILED: " + $_.Exception.Message) 'ERROR'
    Write-Log $_.Exception.ToString() 'ERROR'
}
#endregion
