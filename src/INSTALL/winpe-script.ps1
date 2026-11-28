#Autor: Oliver Koelsch & Oliver vorm Walde
#Date: 26.05.2026
#Script Version: 2.7.11.0 - Inline img calls matching 6.6.8.0 pattern (literal partitions, no wrapper)

## Write log file for debugging, if started in maintenance mode
Start-Transcript -Path "x:\windows\system32\winscript.log"


#CUSTOMERINFO
$CUSTOMERNAME = "ZCM Gmbh"
$SOLUTIONNAME = "WIN11 Installation - WINPE"


#Set Date
$Date = (Get-Date).ToString("dd.MM.yyyy hh:mm:ss")

###########  FUNCTIONS ###########################

FUNCTION Show-Background {
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing

    $global:bgForm = New-Object System.Windows.Forms.Form
    $global:bgForm.WindowState = 'Maximized'
    $global:bgForm.FormBorderStyle = 'None'
    $global:bgForm.BackColor = [System.Drawing.Color]::FromArgb(0, 70, 127)
    $global:bgForm.TopMost = $false

    # Load background image if available
    if (Test-Path "X:\Windows\System32\background.bmp") {
        try {
            $global:bgForm.BackgroundImage = [System.Drawing.Image]::FromFile("X:\Windows\System32\background.bmp")
            $global:bgForm.BackgroundImageLayout = 'Stretch'
            Write-Host "Background image loaded" -ForegroundColor Green
        } catch {
            Write-Host "Background image could not be loaded - using color" -ForegroundColor Yellow
        }
    }

    # Get actual screen size dynamically
    $screenWidth  = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds.Width
    $screenHeight = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds.Height

    # Customer name - top left, large
    $customerLabel = New-Object System.Windows.Forms.Label
    $customerLabel.Text = $CUSTOMERNAME
    $customerLabel.ForeColor = [System.Drawing.Color]::White
    $customerLabel.Font = New-Object System.Drawing.Font("Arial", 32, [System.Drawing.FontStyle]::Bold)
    $customerLabel.Location = New-Object System.Drawing.Point(30, 30)
    $customerLabel.Size = New-Object System.Drawing.Size(900, 55)
    $customerLabel.BackColor = [System.Drawing.Color]::Transparent
    $global:bgForm.Controls.Add($customerLabel)

    # Company name label - bottom left
    $companyLabel = New-Object System.Windows.Forms.Label
    $companyLabel.Text = $SOLUTIONNAME
    $companyLabel.ForeColor = [System.Drawing.Color]::White
    $companyLabel.Font = New-Object System.Drawing.Font("Arial", 18, [System.Drawing.FontStyle]::Bold)
    $companyLabel.Location = New-Object System.Drawing.Point(30, ($screenHeight - 80))
    $companyLabel.Size = New-Object System.Drawing.Size(500, 35)
    $companyLabel.BackColor = [System.Drawing.Color]::Transparent
    $global:bgForm.Controls.Add($companyLabel)

    # Status label - bottom left below company name
    $global:statusLabel = New-Object System.Windows.Forms.Label
    $global:statusLabel.Text = "Initializing..."
    $global:statusLabel.ForeColor = [System.Drawing.Color]::LightGray
    $global:statusLabel.Font = New-Object System.Drawing.Font("Arial", 11)
    $global:statusLabel.Location = New-Object System.Drawing.Point(30, ($screenHeight - 45))
    $global:statusLabel.Size = New-Object System.Drawing.Size(700, 25)
    $global:statusLabel.BackColor = [System.Drawing.Color]::Transparent
    $global:bgForm.Controls.Add($global:statusLabel)

    # Configuration & inventory label - bottom right
    # Bottom aligned with status label: ($screenHeight - 45) + 25 = $screenHeight - 20
    # Label height = 245px -> Top = $screenHeight - 20 - 245 = $screenHeight - 265
    $configHeight = 245
    $global:configInfoLabel = New-Object System.Windows.Forms.Label
    $global:configInfoLabel.Text = "Loading configuration..."
    $global:configInfoLabel.ForeColor = [System.Drawing.Color]::LightGray
    $global:configInfoLabel.Font = New-Object System.Drawing.Font("Consolas", 9)
    $global:configInfoLabel.Location = New-Object System.Drawing.Point(($screenWidth - 320), ($screenHeight - 20 - $configHeight))
    $global:configInfoLabel.Size = New-Object System.Drawing.Size(305, $configHeight)
    $global:configInfoLabel.BackColor = [System.Drawing.Color]::Transparent
    $global:configInfoLabel.TextAlign = [System.Drawing.ContentAlignment]::TopLeft
    $global:bgForm.Controls.Add($global:configInfoLabel)

    $global:bgForm.Show()
    $global:bgForm.Refresh()
}

FUNCTION Update-Status {
    param([string]$Message, [string]$Color = "LightGray")
    Write-Host $Message -ForegroundColor Yellow
    if ($global:statusLabel) {
        $global:statusLabel.Text = $Message
        switch ($Color) {
            "Green"  { $global:statusLabel.ForeColor = [System.Drawing.Color]::LightGreen }
            "Red"    { $global:statusLabel.ForeColor = [System.Drawing.Color]::Red }
            "Yellow" { $global:statusLabel.ForeColor = [System.Drawing.Color]::Yellow }
            default  { $global:statusLabel.ForeColor = [System.Drawing.Color]::LightGray }
        }
        $global:bgForm.Refresh()
    }
}

############### ERROR HANDLER ###############################
FUNCTION Show-ErrorAndExit {
    param(
        [string]$Title   = "Image Restore Error",
        [string]$Message = "An unknown error occurred."
    )

    # Console output (also lands in transcript)
    Write-Host ""
    Write-Host "==========================================" -ForegroundColor Red
    Write-Host "  FATAL ERROR" -ForegroundColor Red
    Write-Host "  $Title" -ForegroundColor Red
    Write-Host "------------------------------------------" -ForegroundColor Red
    Write-Host $Message -ForegroundColor Red
    Write-Host "==========================================" -ForegroundColor Red
    Write-Host ""

    # Update status label on background
    Update-Status "ERROR: $Title" "Red"
    if ($global:bgForm) { try { $global:bgForm.Refresh() } catch { } }

    # Build a custom red error dialog - far more visible than WScript.Shell.Popup
    try {
        Add-Type -AssemblyName System.Windows.Forms
        Add-Type -AssemblyName System.Drawing

        $errForm = New-Object System.Windows.Forms.Form
        $errForm.Text = "Deployment Error"
        $errForm.StartPosition = 'CenterScreen'
        $errForm.Size = New-Object System.Drawing.Size(720, 470)
        $errForm.BackColor = [System.Drawing.Color]::FromArgb(139, 0, 0)
        $errForm.ForeColor = [System.Drawing.Color]::White
        $errForm.TopMost = $true
        $errForm.FormBorderStyle = 'FixedDialog'
        $errForm.MaximizeBox = $false
        $errForm.MinimizeBox = $false
        $errForm.ControlBox = $false

        $bigTitle = New-Object System.Windows.Forms.Label
        $bigTitle.Text = "DEPLOYMENT FAILED"
        $bigTitle.Font = New-Object System.Drawing.Font("Arial", 22, [System.Drawing.FontStyle]::Bold)
        $bigTitle.ForeColor = [System.Drawing.Color]::White
        $bigTitle.Location = New-Object System.Drawing.Point(20, 20)
        $bigTitle.Size = New-Object System.Drawing.Size(680, 40)
        $bigTitle.TextAlign = 'MiddleCenter'
        $errForm.Controls.Add($bigTitle)

        $subTitle = New-Object System.Windows.Forms.Label
        $subTitle.Text = $Title
        $subTitle.Font = New-Object System.Drawing.Font("Arial", 12, [System.Drawing.FontStyle]::Bold)
        $subTitle.ForeColor = [System.Drawing.Color]::Yellow
        $subTitle.Location = New-Object System.Drawing.Point(20, 70)
        $subTitle.Size = New-Object System.Drawing.Size(680, 25)
        $subTitle.TextAlign = 'MiddleCenter'
        $errForm.Controls.Add($subTitle)

        $msgBox = New-Object System.Windows.Forms.TextBox
        $msgBox.Multiline = $true
        $msgBox.ReadOnly = $true
        $msgBox.ScrollBars = 'Vertical'
        $msgBox.BackColor = [System.Drawing.Color]::FromArgb(80, 0, 0)
        $msgBox.ForeColor = [System.Drawing.Color]::White
        $msgBox.Font = New-Object System.Drawing.Font("Consolas", 10)
        $msgBox.Text = $Message
        $msgBox.Location = New-Object System.Drawing.Point(20, 110)
        $msgBox.Size = New-Object System.Drawing.Size(660, 250)
        $errForm.Controls.Add($msgBox)

        $okButton = New-Object System.Windows.Forms.Button
        $okButton.Text = "Close && Abort"
        $okButton.Location = New-Object System.Drawing.Point(295, 380)
        $okButton.Size = New-Object System.Drawing.Size(130, 35)
        $okButton.BackColor = [System.Drawing.Color]::White
        $okButton.ForeColor = [System.Drawing.Color]::Black
        $okButton.Font = New-Object System.Drawing.Font("Arial", 10, [System.Drawing.FontStyle]::Bold)
        $okButton.DialogResult = [System.Windows.Forms.DialogResult]::OK
        $errForm.Controls.Add($okButton)
        $errForm.AcceptButton = $okButton

        # Show modally so script blocks until user clicks
        $errForm.ShowDialog() | Out-Null
        $errForm.Dispose()
    } catch {
        # Fallback if WinForms fails: WScript.Shell with system-modal flag
        Write-Host "WinForms error dialog failed: $_" -ForegroundColor Red
        try {
            $shell = New-Object -ComObject Wscript.Shell
            # 16 = Stop icon, 4096 = MB_SYSTEMMODAL
            $shell.Popup("$Message`r`n`r`nDeployment will be aborted.", 0, $Title, 4112) | Out-Null
        } catch {
            Write-Host "Could not display any popup: $_" -ForegroundColor Red
        }
    }

    try { Stop-Transcript | Out-Null } catch { }
    if ($global:bgForm) { try { $global:bgForm.Dispose() } catch { } }
    exit 1
}

FUNCTION Update-ConfigInfo {
    if ($global:configInfoLabel) {
        # Vereinfachte Version: Windows-Werte sind fest auf W11 25H2 EN EE verdrahtet
        $global:configInfoLabel.Text = @"
Workstation : $global:WSNAME
Windows     : Windows 11 - 25H2
Edition     : EE (Enterprise)
Language    : en-US
Serial      : $global:SMBIOS_BIOS_SERIAL
Asset Tag   : $global:SMBIOS_BIOS_ASSET_TAG
------------------------------
Manufacturer: $global:SMBIOS_MANUFACTURER
Model       : $global:SMBIOS_PRODUCT
MAC         : $global:SMBIOS_MAC
Boot Mode   : $global:IMG_BOOT_MODE
HW Type     : $global:HW_TYPE
HW Image    : $global:HARDWARE_IMAGE
"@
        $global:configInfoLabel.ForeColor = [System.Drawing.Color]::LightGreen
        $global:bgForm.Refresh()
    }
}

###################### WRITE ZIS #############################

FUNCTION WRITE_ZIS
{
  #Writing Windows NetBios Name and DNSHostname to ZIS record
  if ($global:WSNAME) {
      $global:WSNAME = $global:WSNAME.ToUpper()
      zisedit ComputerName="$global:WSNAME"
      zisedit DNSHostname="$global:WSNAME"
      Write-Host "ZISD written: $global:WSNAME" -ForegroundColor Green
  } else {
      Write-Host "WRITE_ZIS skipped - WSNAME is empty" -ForegroundColor Yellow
  }
}

#################### Build automatic fallback name ##########
FUNCTION GET_AUTOMATIC_NAME
{
    if ([string]::IsNullOrWhiteSpace($SMBIOS_BIOS_SERIAL)) {
        # No serial available - last resort: random suffix so name is never empty
        $suffix = -join ((1..10) | ForEach-Object { '{0:X}' -f (Get-Random -Maximum 16) })
    } elseif ($SMBIOS_BIOS_SERIAL.length -gt 10) {
        $suffix = $SMBIOS_BIOS_SERIAL.substring($SMBIOS_BIOS_SERIAL.length - 10, 10)
    } else {
        $suffix = $SMBIOS_BIOS_SERIAL
    }
    return "ZCM-$suffix"
}

#################### GET_WSNAME ##############################
FUNCTION GET_WSNAME_AUTOMATIC
{
    $global:WSNAME = GET_AUTOMATIC_NAME
    WRITE_ZIS

### End Function GET_WSNAME ##############################
}

#################### GET_WSNAME ##############################
FUNCTION GET_WSNAME_MANUALLY
{
    $existing = zisview computername
    $autoName = GET_AUTOMATIC_NAME

    # If ZIS already holds a name, take it and we're done
    if (-not [string]::IsNullOrWhiteSpace($existing)) {
        $global:WSNAME = $existing
        WRITE_ZIS
        return
    }

    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing

    $form = New-Object System.Windows.Forms.Form
    $form.Text = 'Open Text Imaging Solution'
    $form.Size = New-Object System.Drawing.Size(320,210)
    $form.StartPosition = 'CenterScreen'
    $form.TopMost = $true

    $okButton = New-Object System.Windows.Forms.Button
    $okButton.Location = New-Object System.Drawing.Point(85,130)
    $okButton.Size = New-Object System.Drawing.Size(75,23)
    $okButton.Text = 'OK'
    $okButton.DialogResult = [System.Windows.Forms.DialogResult]::OK
    $form.AcceptButton = $okButton
    $form.Controls.Add($okButton)

    $cancelButton = New-Object System.Windows.Forms.Button
    $cancelButton.Location = New-Object System.Drawing.Point(165,130)
    $cancelButton.Size = New-Object System.Drawing.Size(75,23)
    $cancelButton.Text = 'Cancel'
    $cancelButton.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
    $form.CancelButton = $cancelButton
    $form.Controls.Add($cancelButton)

    $label = New-Object System.Windows.Forms.Label
    $label.Location = New-Object System.Drawing.Point(10,15)
    $label.Size = New-Object System.Drawing.Size(290,20)
    $label.Text = 'Computername (max 15 Characters):'
    $form.Controls.Add($label)

    $textBox = New-Object System.Windows.Forms.TextBox
    $textBox.Location = New-Object System.Drawing.Point(10,40)
    $textBox.Size = New-Object System.Drawing.Size(290,20)
    $textBox.MaxLength = 15
    $textBox.Text = $autoName   # Pre-fill so OK without typing still works
    $form.Controls.Add($textBox)

    $hintLabel = New-Object System.Windows.Forms.Label
    $hintLabel.Location = New-Object System.Drawing.Point(10,70)
    $hintLabel.Size = New-Object System.Drawing.Size(290,50)
    $hintLabel.Text = "If you click Cancel or leave the field blank`r`n'$autoName' is used automatically.."
    $hintLabel.ForeColor = [System.Drawing.Color]::DimGray
    $form.Controls.Add($hintLabel)

    $form.Add_Shown({ $textBox.SelectAll(); $textBox.Focus() })
    $result = $form.ShowDialog()

    if ($result -eq [System.Windows.Forms.DialogResult]::OK -and -not [string]::IsNullOrWhiteSpace($textBox.Text)) {
        $global:WSNAME = $textBox.Text.Trim()
    } else {
        Write-Host "No manual name provided - falling back to automatic name" -ForegroundColor Yellow
        $global:WSNAME = $autoName
    }

    $form.Dispose()
    WRITE_ZIS
}

################ CREATE PARTITIONS_UEFI ##########################
FUNCTION CREATE_PARTITIONS_UEFI
{
img -pd -all
img -pc 1 -type=FAT32 -size=512 -guid=ESP
img -pc 2 -type=RAW -size=128 -guid=MRP
img -pc 3 -type=NTFS -size=98% -guid=MBD
img -pc 4 -type=NTFS -guid=WRE
img -pa1
img -pa2
img -pa4
}

############### GET ENVIRONMENT FROM zisview -s ############################################################
FUNCTION GET_ZISD_ENV {
        Param (
        [String]
        $ZISViewOption
        )

        if ( -not ( Test-Path "${env:SystemRoot}\System32\zisview.txt") ){
                if ( Test-Path "${env:SystemRoot}\System32\zisview.exe" ){
                    zisview -s >"${env:SystemRoot}\System32\zisview.txt"
                } else {
                    write-host "[${Date}][FATAL] command '${env:SystemRoot}\System32\zisview.exe' not found"
                }
            }
            if ( Test-Path "${env:SystemRoot}\System32\zisview.txt"){
                $ZISViewOptionOut = get-content ${env:SystemRoot}\System32\zisview.txt | ForEach-Object {$_|select-string $ZISViewOption}
                $ZISViewOptionOut = $ZISViewOptionOut -Split("=")
                $ZISViewOptionOut = $ZISViewOptionOut[1] -replace ("""","")
                Return $ZISViewOptionOut
                }


}


############### WORKSTATION INFO ############################
FUNCTION WORKSTATION_INFO
{
    $global:COMPUTERNAME = zisview computername
    $global:COMPUTERINFO = Get-ComputerInfo -Property BIOS*
    $global:IMG_BOOT_MODE = $COMPUTERINFO.BiosFirmwareType
    $global:SMBIOS_MANUFACTURER = GET_ZISD_ENV SMBIOS_MANUFACTURER
    $global:SMBIOS_PRODUCT = GET_ZISD_ENV SMBIOS_PRODUCT
    $global:SMBIOS_MAC = GET_ZISD_ENV SMBIOS_MAC
    $global:SMBIOS_BIOS_SERIAL = GET_ZISD_ENV SMBIOS_BIOS_SERIAL
    $global:SMBIOS_BIOS_ASSET_TAG = GET_ZISD_ENV SMBIOS_BIOS_ASSET_TAG
}



##################### Get HWINFO #########################
FUNCTION GET_HWINFO
{

############## VMWARE ##############
if ( "$SMBIOS_PRODUCT" -match "VMware*") {

$global:HARDWARE_IMAGE = "VMwareWorkstation-v13-24915695"
$global:HW_TYPE = "DESKTOP"
write-host "Hardwareimage:$HARDWARE_IMAGE"
}

############## Lenovo T490s ##############
if ( "$SMBIOS_PRODUCT" -like "20N*") {

$global:HARDWARE_IMAGE = "LENOVOT490S"
$global:HW_TYPE = "NOTEBOOK"
write-host "Hardwareimage:$HARDWARE_IMAGE"
}

############## Lenovo T480s ##############
if ( "$SMBIOS_PRODUCT" -like "20L*") {

$global:HARDWARE_IMAGE = "LENOVOT480S"
$global:HW_TYPE = "NOTEBOOK"
write-host "Hardwareimage:$HARDWARE_IMAGE"
}

############## Surface Pro 3 ##############
if ( "$SMBIOS_PRODUCT" -match "Surface Pro 3") {

$global:HARDWARE_IMAGE = "SURFACEPRO3"
$global:HW_TYPE = "NOTEBOOK"
write-host "Hardwareimage:$HARDWARE_IMAGE"
}

############## Surface Pro 6 ##############
if ( "$SMBIOS_PRODUCT" -match "Surface Pro 6") {

$global:HARDWARE_IMAGE = "SURFACEPRO6"
$global:HW_TYPE = "NOTEBOOK"
write-host "Hardwareimage:$HARDWARE_IMAGE"
}

FUNCTION  POPUP {
$obj = New-Object -ComObject Wscript.Shell
$obj.Popup($message,40,"Warning",0)
}
############ END HW_INFO ###########
}

FUNCTION RESTORE_IMAGES_UEFI
{
    #Restore Images
    $IMAGESERVER = $env:PROXYADDR

    Update-Status "=== Starting Image Restore | Edition: EE ===" "Yellow"

    # Sanity check - hardware image must be known before we try to restore it
    if ([string]::IsNullOrWhiteSpace($global:HARDWARE_IMAGE)) {
        Show-ErrorAndExit -Title "Unknown Hardware" -Message "No hardware image defined for this model:`r`n$SMBIOS_PRODUCT`r`n`r`nAdd a matching entry to GET_HWINFO."
    }
    if ([string]::IsNullOrWhiteSpace($IMAGESERVER)) {
        Show-ErrorAndExit -Title "No Image Server" -Message "Environment variable PROXYADDR is not set. Cannot reach the image server."
    }

    # --- Step 1: EFI ---
    $IMAGE = "W11_25H2_EN_EE_x64_EFI.zmg"
    Update-Status "[1/7] Restoring EFI partition..." "Yellow"
    Write-Host "img -rp $IMAGE -ip=$IMAGESERVER -ap=a1:p1" -ForegroundColor Gray
    img -rp $IMAGE -ip=$IMAGESERVER -ap=a1:p1
    if ($LASTEXITCODE -ne 0) {
        Show-ErrorAndExit -Title "Step 1/7 failed - EFI partition" -Message "Image could not be restored.`r`n`r`nImage:     $IMAGE`r`nPartition: a1:p1`r`nServer:    $IMAGESERVER`r`n`r`nimg.exe exit code: $LASTEXITCODE"
    }

    # --- Step 2: Reserved ---
    $IMAGE = "W11_25H2_EN_EE_x64_RESERVED.zmg"
    Update-Status "[2/7] Restoring Reserved partition..." "Yellow"
    Write-Host "img -rp $IMAGE -ip=$IMAGESERVER -ap=a1:p2" -ForegroundColor Gray
    img -rp $IMAGE -ip=$IMAGESERVER -ap=a1:p2
    if ($LASTEXITCODE -ne 0) {
        Show-ErrorAndExit -Title "Step 2/7 failed - Reserved partition" -Message "Image could not be restored.`r`n`r`nImage:     $IMAGE`r`nPartition: a1:p2`r`nServer:    $IMAGESERVER`r`n`r`nimg.exe exit code: $LASTEXITCODE"
    }

    # --- Step 3: Windows ---
    $IMAGE = "W11_25H2_EN_EE_x64_WINDOWS.zmg"
    Update-Status "[3/7] Restoring Windows partition..." "Yellow"
    Write-Host "img -rp $IMAGE -ip=$IMAGESERVER -ap=a1:p3" -ForegroundColor Gray
    img -rp $IMAGE -ip=$IMAGESERVER -ap=a1:p3
    if ($LASTEXITCODE -ne 0) {
        Show-ErrorAndExit -Title "Step 3/7 failed - Windows partition" -Message "Image could not be restored.`r`n`r`nImage:     $IMAGE`r`nPartition: a1:p3`r`nServer:    $IMAGESERVER`r`n`r`nimg.exe exit code: $LASTEXITCODE"
    }

    # --- Step 4: Recovery ---
    $IMAGE = "W11_25H2_EN_EE_x64_RECOVERY.zmg"
    Update-Status "[4/7] Restoring Recovery partition..." "Yellow"
    Write-Host "img -rp $IMAGE -ip=$IMAGESERVER -ap=a1:p4" -ForegroundColor Gray
    img -rp $IMAGE -ip=$IMAGESERVER -ap=a1:p4
    if ($LASTEXITCODE -ne 0) {
        Show-ErrorAndExit -Title "Step 4/7 failed - Recovery partition" -Message "Image could not be restored.`r`n`r`nImage:     $IMAGE`r`nPartition: a1:p4`r`nServer:    $IMAGESERVER`r`n`r`nimg.exe exit code: $LASTEXITCODE"
    }

    # --- Step 5: Sysprep addon ---
    $IMAGE = "W11_25H2_SYSPREP_EN_EE_x64.zmg"
    Update-Status "[5/7] Restoring Sysprep addon..." "Yellow"
    Write-Host "img -rp $IMAGE -ip=$IMAGESERVER -ap=a1:p3" -ForegroundColor Gray
    img -rp $IMAGE -ip=$IMAGESERVER -ap=a1:p3
    if ($LASTEXITCODE -ne 0) {
        Show-ErrorAndExit -Title "Step 5/7 failed - Sysprep addon" -Message "Image could not be restored.`r`n`r`nImage:     $IMAGE`r`nPartition: a1:p3`r`nServer:    $IMAGESERVER`r`n`r`nimg.exe exit code: $LASTEXITCODE"
    }

    # --- Step 6: Hardware drivers ---
    $IMAGE = "W11_$HARDWARE_IMAGE.zmg"
    Update-Status "[6/7] Restoring Hardware drivers ($HARDWARE_IMAGE)..." "Yellow"
    Write-Host "img -rp $IMAGE -ip=$IMAGESERVER -ap=a1:p3" -ForegroundColor Gray
    img -rp $IMAGE -ip=$IMAGESERVER -ap=a1:p3
    if ($LASTEXITCODE -ne 0) {
        Show-ErrorAndExit -Title "Step 6/7 failed - Hardware drivers" -Message "Image could not be restored.`r`n`r`nImage:     $IMAGE`r`nPartition: a1:p3`r`nServer:    $IMAGESERVER`r`n`r`nimg.exe exit code: $LASTEXITCODE"
    }

    # --- Step 7: ZCM Agent ---
    $IMAGE = "W11-ZCMAGENT-x64.zmg"
    Update-Status "[7/7] Restoring ZCM Agent..." "Yellow"
    Write-Host "img -rp $IMAGE -ip=$IMAGESERVER -ap=a1:p3" -ForegroundColor Gray
    img -rp $IMAGE -ip=$IMAGESERVER -ap=a1:p3
    if ($LASTEXITCODE -ne 0) {
        Show-ErrorAndExit -Title "Step 7/7 failed - ZCM Agent" -Message "Image could not be restored.`r`n`r`nImage:     $IMAGE`r`nPartition: a1:p3`r`nServer:    $IMAGESERVER`r`n`r`nimg.exe exit code: $LASTEXITCODE"
    }

    Update-Status "=== Image Restore completed ===" "Green"
}


#### Main script starts here ###############################################

#### MAIN EXECUTION ####

# Show background before anything else
Show-Background
Update-Status "Starting deployment..." "Yellow"

Update-Status "Gathering workstation info..." "Yellow"
WORKSTATION_INFO
$SMBIOS_BIOS_SERIAL = $SMBIOS_BIOS_SERIAL -replace '\s',''

Update-Status "Detecting hardware..." "Yellow"
GET_HWINFO

Update-Status "Requesting workstation name..." "Yellow"
#GET_WSNAME_AUTOMATIC
GET_WSNAME_MANUALLY

# Final safety net - WSNAME must never be empty when we proceed
if ([string]::IsNullOrWhiteSpace($global:WSNAME)) {
    Write-Host "WSNAME still empty after GET_WSNAME_MANUALLY - forcing automatic name" -ForegroundColor Red
    $global:WSNAME = GET_AUTOMATIC_NAME
    WRITE_ZIS
}

# Show full config + hardware info bottom right - aligned with status label
Update-ConfigInfo

Update-Status "Creating partitions..." "Yellow"
CREATE_PARTITIONS_UEFI

RESTORE_IMAGES_UEFI

Update-Status "Deployment completed successfully!" "Green"

if ($global:bgForm) {
    Start-Sleep -Seconds 2
    $global:bgForm.Dispose()
}
