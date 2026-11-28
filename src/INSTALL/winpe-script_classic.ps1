#Autor: Oliver Koelsch & Oliver vorm Walde
#Date: 07.02.2026
#Script Version: 2.6.0.0

## Write log file for debugging, if started in maintenance mode
Start-Transcript -Path "x:\windows\system32\winscript.log"


#CUSTOMERINFO
$CUSTOMERNAME="ZCM GmbH"
$SOLUTIONNAME="WIN11 Installation - WINPE"



#Set Date
$Date=(Get-Date).ToString("dd.MM.yyyy hh:mm:ss")

###########  FUNCTIONS ###########################



###################### WRITE ZIS #############################

FUNCTION WRITE_ZIS
{
  #Writing Windows NetBios Name and DNSHostname to ZIS record
  $WSNAME=$WSNAME.ToUpper()
  zisedit ComputerName="$WSNAME"
  zisedit DNSHostname="$WSNAME"
  $obj = New-Object -ComObject Wscript.Shell
  $obj.Popup($WSNAME,10,"ZISD written",0)
}

#################### GET_WSNAME ##############################
FUNCTION GET_WSNAME_AUTOMATIC
{
$WSNAME=zisview computername
$IMAGESERVER=$env:PROXYADDR
$SMBIOS_BIOS_SERIAL_SHORT=$SMBIOS_BIOS_SERIAL.substring($SMBIOS_BIOS_SERIAL.length - 10,10)
$WSNAME  = "ZCM-" + $SMBIOS_BIOS_SERIAL_SHORT
WRITE_ZIS

### End Function GET_WSNAME ##############################
}

#################### GET_WSNAME ##############################
FUNCTION GET_WSNAME_MANUALLY
{
$WSNAME=zisview computername

IF ($WSNAME -eq $NULL) {

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Open Text Imaging Solution'
$form.Size = New-Object System.Drawing.Size(300,200)
$form.StartPosition = 'CenterScreen'

$okButton = New-Object System.Windows.Forms.Button
$okButton.Location = New-Object System.Drawing.Point(75,120)
$okButton.Size = New-Object System.Drawing.Size(75,23)
$okButton.Text = 'OK'
$okButton.DialogResult = [System.Windows.Forms.DialogResult]::OK
$form.AcceptButton = $okButton
$form.Controls.Add($okButton)

$cancelButton = New-Object System.Windows.Forms.Button
$cancelButton.Location = New-Object System.Drawing.Point(150,120)
$cancelButton.Size = New-Object System.Drawing.Size(75,23)
$cancelButton.Text = 'Cancel'
$cancelButton.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
$form.CancelButton = $cancelButton
$form.Controls.Add($cancelButton)

$label = New-Object System.Windows.Forms.Label
$label.Location = New-Object System.Drawing.Point(10,20)
$label.Size = New-Object System.Drawing.Size(280,20)
$label.Text = 'Wie lautet der Computernamen (max 15 Zeichen):'
$form.Controls.Add($label)

$textBox = New-Object System.Windows.Forms.TextBox
$textBox.Location = New-Object System.Drawing.Point(10,40)
$textBox.Size = New-Object System.Drawing.Size(260,20)
$form.Controls.Add($textBox)

$form.Topmost = $true

$form.Add_Shown({$textBox.Select()})
$result = $form.ShowDialog()

if ($result -eq [System.Windows.Forms.DialogResult]::OK)
{
    $wsname = $textBox.Text
    $wsname
}

WRITE_ZIS
}
}

################ CREATE PARTITIONS_UEFI ##########################
FUNCTION CREATE_PARTITIONS_UEFI
{
img -pd -all
img -pc 1 -type=NTFS -size=1024 -guid=WRE
img -pc 2 -type=FAT32 -size=1024 -guid=ESP
img -pc 3 -type=RAW -size=512 -guid=MRP
img -pc 4 -type=NTFS -guid=MBD
img -pa1
img -pa2
img -pa3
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
    $global:COMPUTERNAME=zisview computername
    #$global:COMPUTERSYSTEM=Get-WmiObject -Class:Win32_ComputerSystem
    $global:COMPUTERINFO=Get-ComputerInfo -Property BIOS*
    #$global:SMBIOS_PRODUCT=$COMPUTERSYSTEM.Model
    #$global:SMBIOS_MANUFACTURER=$COMPUTERSYSTEM.Manufacturer
    #$global:SMBIOS_BIOS_SERIAL=$COMPUTERINFO.Biosseralnumber
    $global:IMG_BOOT_MODE=$COMPUTERINFO.BiosFirmwareType
    $global:SMBIOS_MANUFACTURER=GET_ZISD_ENV SMBIOS_MANUFACTURER
    $global:SMBIOS_PRODUCT=GET_ZISD_ENV SMBIOS_PRODUCT
    $global:SMBIOS_MAC=GET_ZISD_ENV SMBIOS_MAC
    $global:SMBIOS_BIOS_SERIAL=GET_ZISD_ENV SMBIOS_BIOS_SERIAL
	$global:SMBIOS_BIOS_ASSET_TAG=GET_ZISD_ENV SMBIOS_BIOS_ASSET_TAG
}



##################### Get HWINFO #########################
FUNCTION GET_HWINFO 
{

############## VMWARE ##############
if ( "$SMBIOS_PRODUCT" -match "VMware*") {

$global:HARDWARE_IMAGE="VMwareWorkstation-v13-24915695"
$global:HW_TYPE="DESKTOP"
write-host "Hardwareimage:$HARDWARE_IMAGE"
}

############## Lenovo T490s ##############
if ( "$SMBIOS_PRODUCT" -like "20N*") {

$global:HARDWARE_IMAGE="LENOVOT490S"
$global:HW_TYPE="NOTEBOOK"
write-host "Hardwareimage:$HARDWARE_IMAGE"
}

############## Lenovo T480s ##############
if ( "$SMBIOS_PRODUCT" -like "20L*") {

$global:HARDWARE_IMAGE="LENOVOT480S"
$global:HW_TYPE="NOTEBOOK"
write-host "Hardwareimage:$HARDWARE_IMAGE"
}

############## Surface Pro 3 ##############
if ( "$SMBIOS_PRODUCT" -match "Surface Pro 3") {

$global:HARDWARE_IMAGE="SURFACEPRO3"
$global:HW_TYPE="NOTEBOOK"
write-host "Hardwareimage:$HARDWARE_IMAGE"
}

############## Surface Pro 6 ##############
if ( "$SMBIOS_PRODUCT" -match "Surface Pro 6") {

$global:HARDWARE_IMAGE="SURFACEPRO6"
$global:HW_TYPE="NOTEBOOK"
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
$IMAGESERVER=$PROXYADDR
write-host "Restoring Windows Boot (EFI) Partitions ...."
write-host "img -rp W11_25H2_EN_EE_x64_EFI.zmg -ip=$IMAGESERVER -ap=a1:p2"
img -rp W11_25H2_EN_EE_x64_EFI.zmg -ip=$IMAGESERVER -ap=a1:p2

write-host "Restoring Windows Reserved Partitions ...."
write-host "img -rp W11_25H2_EN_EE_x64_RESERVED.zmg -ip=$IMAGESERVER -ap=a1:p3"
img -rp W11_25H2_EN_EE_x64_RESERVED.zmg -ip=$IMAGESERVER -ap=a1:p3

write-host "Restoring Windows Recovery Partitions ...."
write-host "img -rp W11_25H2_EN_EE_x64_RECOVERY.zmg -ip=$IMAGESERVER -ap=a1:p1"
img -rp W11_25H2_EN_EE_x64_RECOVERY.zmg -ip=$IMAGESERVER -ap=a1:p1

write-host "Restoring Windows Base Partitions ...."
write-host "img -rp W11_25H2_EN_EE_x64_WINDOWS.zmg -ip=$IMAGESERVER -ap=a1:p4"
img -rp W11_25H2_EN_EE_x64_WINDOWS.zmg -ip=$IMAGESERVER -ap=a1:p4

write-host "Restoring Addon-Images...."
write-host "Restoring Sysprep ...."
write-host "img -rp W11_25H2_SYSPREP_EN_EE_x64.zmg -ap=a1:p4"
img -rp W11_25H2_SYSPREP_EN_EE_x64.zmg -ap=a1:p4
write-host "Restoring Hardware-Images W11_${HARDWARE_IMAGE}...."
write-host "img -rp W11_$HARDWARE_IMAGE.zmg -ip=$IMAGESERVER -ap=a1:p4"
img -rp W11_$HARDWARE_IMAGE.zmg -ip=$IMAGESERVER -ap=a1:p4
write-host "Restoring ZEN Agent ...."
write-host "img -rp W11-ZCMAGENT-x64.zmg -ip=$IMAGESERVER -ap=a1:p4"
img -rp W11-ZCMAGENT-x64.zmg -ip=$IMAGESERVER -ap=a1:p4
} 


#### Main script starts here ###############################################
WORKSTATION_INFO
$SMBIOS_BIOS_SERIAL=$SMBIOS_BIOS_SERIAL -replace '\s',''
write-host  "-------------------- Workstation Infos --------------------"						
write-host  "Manufacturer: $SMBIOS_MANUFACTURER"								
write-host  "Product: $SMBIOS_PRODUCT"
write-host  "Serial Number: $SMBIOS_BIOS_SERIAL"        								
write-host	"Asset Tag: $SMBIOS_BIOS_ASSET_TAG"
write-host  "Computername: $COMPUTERNAME"
write-Host  "Boot-Mode: $IMG_BOOT_MODE"	
write-host  "-----------------------------------------------------------"

GET_HWINFO
#GET_WSNAME_AUTOMATIC
GET_WSNAME_MANUALLY
CREATE_PARTITIONS_UEFI
RESTORE_IMAGES_UEFI 
