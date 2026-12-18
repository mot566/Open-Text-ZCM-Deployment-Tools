; OpenText ZCM Deployment Tools - Inno Setup script
; Copyright by Oliver vorm Walde, Opentext 2026
; Build:   .\tools\Build-Dist.ps1 (stages the git dist\ folders, then compiles this script)
; Changelog:
;   1.5.5 - 2026-12-18 - Deployment Monitor 1.0.10 (dashboard in es, fr, pt, it).
;   1.5.4 - 2026-12-18 - NCSDeploymentHelper.Config.cfg: SendMail=0 (error mails off by default).
;   1.5.3 - 2026-12-18 - DT Config Editor 0.9.45, W11_SYSPREP_TEMPLATE_nG.zmg (next generation template), updated DT Config Editor defaults.
;   1.5.2 - 2026-12-17 - DT Config Editor 0.9.44, NCS Log Analyzer 0.5.2 (C:\Install), updated NCSMonitorDeployment templates.
;   1.5.1 - 2026-12-09 - Updated DT Config Editor templates (AuthHookNCS-Config.reg, NCSMonitorDeployment-Config.reg).
;   1.5.0 - 2026-12-02 - Deployment Monitor 1.0.9 (agent installation progress from ZPA.status).
;   1.4.9 - 2026-12-01 - DT Config Editor 0.9.39.
;   1.4.8 - 2026-11-28 - Sources now staged from the git dist\ folders by Build-Dist.ps1;
;                        version passed via /DMyAppVersion; WinPE Builder 1.52 from git dist;
;                        added readmes (no training PDFs, no flyer), Win11LanguageExtractor config/readme, WinPE sample scripts;
;                        added missing desktop links for ZEN Tree Builder and Deployment Wizard;
;                        setup exe without version in the file name (OT_ZCM_DeploymentTools.exe),
;                        the release ZIP keeps the version.
;   1.4.7 - 2026-11-26 - .NET 10 Desktop Runtime check and download.

#define MyAppName "OpenText ZCM Deployment Tools"
#ifndef MyAppVersion
  #define MyAppVersion "1.5.5"
#endif
#define MyAppPublisher "OpenText"

[Setup]
AppId={{D9F74A10-2A54-4D56-9E06-AB1234567890}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
VersionInfoVersion={#MyAppVersion}
VersionInfoProductVersion={#MyAppVersion}
DefaultDirName={commonpf}\OpenText\Deployment
DefaultGroupName=OT ZCM Deployment Tools
DisableProgramGroupPage=no
OutputDir=Output
OutputBaseFilename=OT_ZCM_DeploymentTools
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
LicenseFile=Disclaimer.txt
InfoBeforeFile=Info.txt
SetupIconFile=ot.ico
WizardImageFile=153.png
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
AlwaysShowComponentsList=yes
DisableReadyMemo=no
UninstallDisplayIcon={app}\unins000.exe
PrivilegesRequired=admin

[Components]
Name: "winpebuilder"; Description: "WinPE Builder"
Name: "win11isobuilder"; Description: "Win11 ISO Builder"
Name: "winpescriptbuilder"; Description: "WinPE Script Builder"
Name: "zentreebuilder"; Description: "ZEN Tree Builder"
Name: "dtconfigeditor"; Description: "DT Config Editor"
Name: "dcmanager"; Description: "Driver Catalog Manager"
Name: "deploymentwizard"; Description: "Deployment Wizard"
Name: "zcmcontent"; Description: "Additional Examples for ZENworks Imaging"

[Tasks]
Name: "desktop_winpescriptbuilder"; Description: "Create Desktop-Link for WinPE Script Builder"; Components: winpescriptbuilder
Name: "desktop_zentreebuilder"; Description: "Create Desktop-Link for ZEN Tree Builder"; Components: zentreebuilder
Name: "desktop_dtconfig"; Description: "Create Desktop-Link for DTConfigEditor"; Components: dtconfigeditor
Name: "desktop_dcmanager"; Description: "Create Desktop-Link for Driver Catalog Manager"; Components: dcmanager
Name: "desktop_deploymentwizard"; Description: "Create Desktop-Link for Deployment Wizard"; Components: deploymentwizard

[Dirs]
Name: "{code:GetDTConfigFilesPath}"; Components: dtconfigeditor
Name: "{code:GetZCMContentPath}"; Components: zcmcontent
Name: "{code:GetZCMContentPath}\Output"; Components: zcmcontent

[Icons]
Name: "{group}\ZEN Tree Builder"; Filename: "{app}\ZENTreeBuilder\ZENTreeBuilder.exe"; Components: zentreebuilder
Name: "{group}\Win11 Language Extractor"; Filename: "{app}\Win11ISOBuilder\Win11LanguageExtractor.GUI.exe"; Parameters: "D:\"; Components: win11isobuilder
Name: "{group}\WinPE Script Builder"; Filename: "{app}\WinPEScriptBuilder\WinPEScriptBuilder.exe"; Components: winpescriptbuilder
Name: "{group}\JSON WS Config Editor"; Filename: "{app}\WinPEScriptBuilder\WSConfigEditor.exe"; Components: winpescriptbuilder
Name: "{group}\Win11 ISO Builder"; Filename: "{app}\Win11ISOBuilder\Win11ISOBuilder.exe"; Components: win11isobuilder
Name: "{group}\WinPE Image Builder"; Filename: "{app}\WinPEBuilder\WinPEBuilder.exe"; Components: winpebuilder
Name: "{group}\Driver Catalog Manager"; Filename: "{app}\DriverCatalogManager\DCManager.exe"; Components: dcmanager
Name: "{group}\DT Config Editor"; Filename: "{app}\DTConfigEditor\DTConfigEditor.exe"; Components: dtconfigeditor
Name: "{group}\Deployment Wizard"; Filename: "{app}\DeploymentWizard\DeploymentWizard.exe"; Components: deploymentwizard
Name: "{autodesktop}\DT Config Editor"; Filename: "{app}\DTConfigEditor\DTConfigEditor.exe"; Components: dtconfigeditor; Tasks: desktop_dtconfig
Name: "{autodesktop}\Driver Catalog Manager"; Filename: "{app}\DriverCatalogManager\DCManager.exe"; Components: dcmanager; Tasks: desktop_dcmanager
Name: "{autodesktop}\WinPE Script Builder"; Filename: "{app}\WinPEScriptBuilder\WinPEScriptBuilder.exe"; Components: winpescriptbuilder; Tasks: desktop_winpescriptbuilder
Name: "{autodesktop}\ZEN Tree Builder"; Filename: "{app}\ZENTreeBuilder\ZENTreeBuilder.exe"; Components: zentreebuilder; Tasks: desktop_zentreebuilder
Name: "{autodesktop}\Deployment Wizard"; Filename: "{app}\DeploymentWizard\DeploymentWizard.exe"; Components: deploymentwizard; Tasks: desktop_deploymentwizard


[Files]
; WinPE Builder
Source: "WinPEBuilder\WinPEBuilder.exe"; DestDir: "{app}\WinPEBuilder"; Components: winpebuilder; Flags: ignoreversion
Source: "WinPEBuilder\WinPE-Image-Builder-Documentation.pdf"; DestDir: "{app}\WinPEBuilder"; Components: winpebuilder; Flags: ignoreversion
Source: "WinPEBuilder\readme.txt"; DestDir: "{app}\WinPEBuilder"; Components: winpebuilder; Flags: ignoreversion
; Win11 ISO Builder
Source: "Win11ISOBuilder\Win11ISOBuilder.exe"; DestDir: "{app}\Win11ISOBuilder"; Components: win11isobuilder; Flags: ignoreversion
Source: "Win11ISOBuilder\Win11-ISO-Builder-Documentation.pdf"; DestDir: "{app}\Win11ISOBuilder"; Components: win11isobuilder; Flags: ignoreversion
Source: "Win11ISOBuilder\Win11LanguageExtractor.GUI.exe"; DestDir: "{app}\Win11ISOBuilder"; Components: win11isobuilder; Flags: ignoreversion
Source: "Win11ISOBuilder\readme.txt"; DestDir: "{app}\Win11ISOBuilder"; Components: win11isobuilder; Flags: ignoreversion
Source: "Win11ISOBuilder\Win11LanguageExtractor.Gui.exe.config"; DestDir: "{app}\Win11ISOBuilder"; Components: win11isobuilder; Flags: ignoreversion
Source: "Win11ISOBuilder\Win11LanguageExtractor.Gui.txt"; DestDir: "{app}\Win11ISOBuilder"; Components: win11isobuilder; Flags: ignoreversion
; WinPE Script Builder
Source: "WinPEScriptBuilder\WinPEScriptBuilder.exe"; DestDir: "{app}\WinPEScriptBuilder"; Components: winpescriptbuilder; Flags: ignoreversion
Source: "WinPEScriptBuilder\WSConfigEditor.exe"; DestDir: "{app}\WinPEScriptBuilder"; Components: winpescriptbuilder; Flags: ignoreversion
Source: "WinPEScriptBuilder\WSConfigEditor-readme.txt"; DestDir: "{app}\WinPEScriptBuilder"; Components: winpescriptbuilder; Flags: ignoreversion
Source: "WinPEScriptBuilder\readme.txt"; DestDir: "{app}\WinPEScriptBuilder"; Components: winpescriptbuilder; Flags: ignoreversion
Source: "WinPEScriptBuilder\WinPEScriptBuilder-Functions.pdf"; DestDir: "{app}\WinPEScriptBuilder"; Components: winpescriptbuilder; Flags: ignoreversion
; ZEN Tree Builder
Source: "ZENTreeBuilder\ZENTreeBuilder.exe"; DestDir: "{app}\ZENTreeBuilder"; Components: zentreebuilder; Flags: ignoreversion
Source: "ZENTreeBuilder\ZENTreeBuilder_Functions.pdf"; DestDir: "{app}\ZENTreeBuilder"; Components: zentreebuilder; Flags: ignoreversion
; Driver Catalog Manager
Source: "DriverCatalogManager\DCManager.exe"; DestDir: "{app}\DriverCatalogManager"; Components: dcmanager; Flags: ignoreversion
Source: "DriverCatalogManager\Functions.pdf"; DestDir: "{app}\DriverCatalogManager"; Components: dcmanager; Flags: ignoreversion
Source: "DriverCatalogManager\README.txt"; DestDir: "{app}\DriverCatalogManager"; Components: dcmanager; Flags: ignoreversion
; DTConfigEditor
Source: "DTConfigEditor\DTConfigEditor.exe"; DestDir: "{app}\DTConfigEditor"; Components: dtconfigeditor; Flags: ignoreversion
Source: "DTConfigEditor\DTConfigEditor_FunctionSummary.pdf"; DestDir: "{app}\DTConfigEditor"; Components: dtconfigeditor; Flags: ignoreversion
Source: "DTConfigEditor\readme.txt"; DestDir: "{app}\DTConfigEditor"; Components: dtconfigeditor; Flags: ignoreversion
Source: "DTConfigEditor\AuthHookNCS-Config.reg"; DestDir: "{code:GetDTConfigFilesPath}"; Components: dtconfigeditor; Flags: ignoreversion; Check: InstallDTConfigFiles
Source: "DTConfigEditor\NCSDeploymentControl.reg"; DestDir: "{code:GetDTConfigFilesPath}"; Components: dtconfigeditor; Flags: ignoreversion; Check: InstallDTConfigFiles
Source: "DTConfigEditor\NCSDeploymentHelper.Config.cfg"; DestDir: "{code:GetDTConfigFilesPath}"; Components: dtconfigeditor; Flags: ignoreversion; Check: InstallDTConfigFiles
Source: "DTConfigEditor\NCSMonitorDeployment-Config.reg"; DestDir: "{code:GetDTConfigFilesPath}"; Components: dtconfigeditor; Flags: ignoreversion; Check: InstallDTConfigFiles
Source: "DTConfigEditor\NCSMonitorDeployment-RunKey.reg"; DestDir: "{code:GetDTConfigFilesPath}"; Components: dtconfigeditor; Flags: ignoreversion; Check: InstallDTConfigFiles
Source: "DTConfigEditor\unattend.xml"; DestDir: "{code:GetDTConfigFilesPath}"; Components: dtconfigeditor; Flags: ignoreversion; Check: InstallDTConfigFiles
Source: "DTConfigEditor\W11_SYSPREP_TEMPLATE.zmg"; DestDir: "{code:GetDTConfigFilesPath}"; Components: dtconfigeditor; Flags: ignoreversion; Check: InstallDTConfigFiles
Source: "DTConfigEditor\W11_SYSPREP_TEMPLATE_nG.zmg"; DestDir: "{code:GetDTConfigFilesPath}"; Components: dtconfigeditor; Flags: ignoreversion; Check: InstallDTConfigFiles
Source: "DTConfigEditor\W11-ZCMAGENT-x64_empty.zmg"; DestDir: "{code:GetDTConfigFilesPath}"; Components: dtconfigeditor; Flags: ignoreversion; Check: InstallDTConfigFiles
; Deployment Wizard
Source: "DeploymentWizard\DeploymentWizard.exe"; DestDir: "{app}\DeploymentWizard"; Components: deploymentwizard; Flags: ignoreversion
Source: "DeploymentWizard\DeploymentWizard.cfg"; DestDir: "{app}\DeploymentWizard"; Components: deploymentwizard; Flags: ignoreversion
; ZCM Content
Source: "install\background.bmp"; DestDir: "{code:GetZCMContentPath}"; Components: zcmcontent; Flags: ignoreversion; Check: InstallZCMContent
Source: "install\custom_ostargets.xml"; DestDir: "{code:GetZCMContentPath}"; Components: zcmcontent; Flags: ignoreversion; Check: InstallZCMContent
Source: "install\image.cmd"; DestDir: "{code:GetZCMContentPath}"; Components: zcmcontent; Flags: ignoreversion; Check: InstallZCMContent
Source: "install\image_classic.cmd"; DestDir: "{code:GetZCMContentPath}"; Components: zcmcontent; Flags: ignoreversion; Check: InstallZCMContent
Source: "install\saveGoldenImage.ps1"; DestDir: "{code:GetZCMContentPath}"; Components: zcmcontent; Flags: ignoreversion; Check: InstallZCMContent
Source: "install\add-script.cmd"; DestDir: "{code:GetZCMContentPath}"; Components: zcmcontent; Flags: ignoreversion; Check: InstallZCMContent
Source: "install\winpe-script.ps1"; DestDir: "{code:GetZCMContentPath}"; Components: zcmcontent; Flags: ignoreversion; Check: InstallZCMContent
Source: "install\winpe-script_classic.ps1"; DestDir: "{code:GetZCMContentPath}"; Components: zcmcontent; Flags: ignoreversion; Check: InstallZCMContent
Source: "install\mdb_export_example.json"; DestDir: "{code:GetZCMContentPath}"; Components: zcmcontent; Flags: ignoreversion; Check: InstallZCMContent
Source: "install\mtl_export_example1.json"; DestDir: "{code:GetZCMContentPath}"; Components: zcmcontent; Flags: ignoreversion; Check: InstallZCMContent
Source: "install\mtl_export_example2.json"; DestDir: "{code:GetZCMContentPath}"; Components: zcmcontent; Flags: ignoreversion; Check: InstallZCMContent
Source: "install\ZENworks_Image_Explorer.ico"; DestDir: "{code:GetZCMContentPath}"; Components: zcmcontent; Flags: ignoreversion; Check: InstallZCMContent
Source: "install\NCSLogAnalyzer.exe"; DestDir: "{code:GetZCMContentPath}"; Components: zcmcontent; Flags: ignoreversion; Check: InstallZCMContent
Source: "install\ZmanLauncher-v*.zip"; DestDir: "{code:GetZCMContentPath}"; Components: zcmcontent; Flags: ignoreversion; Check: InstallZCMContent
Source: "install\ZCM-BUNDLES\*"; DestDir: "{code:GetZCMContentPath}\ZCM-BUNDLES"; Components: zcmcontent; Flags: recursesubdirs createallsubdirs; Check: InstallZCMContent
Source: "install\DeploymentMonitor\*"; DestDir: "{code:GetZCMContentPath}\DeploymentMonitor"; Components: zcmcontent; Flags: recursesubdirs createallsubdirs ignoreversion; Check: InstallZCMContent
Source: "install\ImageConfigShare\*"; DestDir: "{code:GetZCMContentPath}\ImageConfigShare"; Components: zcmcontent; Flags: recursesubdirs createallsubdirs ignoreversion; Check: InstallZCMContent

[INI]
; Tells the Deployment Wizard where the tools were installed.
Filename: "{app}\DeploymentWizard\DeploymentWizard.cfg"; Section: "Wizard"; Key: "ToolsRoot"; String: "{app}"; Components: deploymentwizard
Filename: "{app}\DeploymentWizard\DeploymentWizard.cfg"; Section: "Tool.DeploymentMonitor"; Key: "Folder"; String: "{code:GetZCMContentPath}\DeploymentMonitor"; Components: deploymentwizard

[UninstallDelete]
Type: files; Name: "{commonappdata}\OpenText\DTConfigEditor\DTConfigEditor.ini"
Type: files; Name: "{app}\WinPEScriptBuilder\wsconfigeditor.settings"
Type: dirifempty; Name: "{commonappdata}\OpenText\DTConfigEditor"
Type: dirifempty; Name: "{app}\DTConfigEditor"
Type: dirifempty; Name: "{app}\Win11ISOBuilder"
Type: dirifempty; Name: "{app}\WinPEBuilder"
Type: dirifempty; Name: "{app}"

[Code]
var
  WinPEBuilderPage: TInputDirWizardPage;
  Win11ISOBuilderPage: TInputDirWizardPage;
  DTConfigPage: TInputDirWizardPage;
  ZCMContentPage: TInputDirWizardPage;
  OverwriteDTConfig: Boolean;
  OverwriteZCMContent: Boolean;
  DotNetDownloadPage: TDownloadWizardPage;
  DotNetInstallPage: TOutputMarqueeProgressWizardPage;

procedure InitializeWizard;
begin
  DotNetDownloadPage := CreateDownloadPage(
    'Downloading Microsoft .NET 10 Desktop Runtime',
    'Setup is downloading the required Microsoft runtime.',
    nil);
  DotNetDownloadPage.ShowBaseNameInsteadOfUrl := True;

  DotNetInstallPage := CreateOutputMarqueeProgressPage(
    'Installing Microsoft .NET 10 Desktop Runtime',
    'Please wait while the required Microsoft runtime is installed.');

  WinPEBuilderPage := CreateInputDirPage(wpSelectComponents,
    'WinPE Builder Configuration', 'Data location for WinPE Builder',
    'Select the destination directory for the WinPE Builder Data.', False, '');
  WinPEBuilderPage.Add('');
  WinPEBuilderPage.Values[0] := 'C:\WinPEImageBuilder';

  Win11ISOBuilderPage := CreateInputDirPage(WinPEBuilderPage.ID,
    'Win11 ISO Builder Configuration', 'Data location for Win11 ISO Builder',
    'Select the destination directory for the Win11 ISO Builder Data.', False, '');
  Win11ISOBuilderPage.Add('');
  Win11ISOBuilderPage.Values[0] := 'C:\Win11Build';

  DTConfigPage := CreateInputDirPage(Win11ISOBuilderPage.ID,
    'DTConfigEditor Configuration', 'Directory for configuration files',
    'Select the base destination directory for the DT Configuration Editor files.', False, '');
  DTConfigPage.Add('');
  DTConfigPage.Values[0] := 'C:\Addon Images';

  ZCMContentPage := CreateInputDirPage(DTConfigPage.ID,
    'Additional Examples for ZENworks Imaging', 'Directory for the Additional Examples',
    'Select the destination directory for the Additional Examples.', False, '');
  ZCMContentPage.Add('');
  ZCMContentPage.Values[0] := 'C:\Install';

  OverwriteDTConfig := True;
  OverwriteZCMContent := True;
  WizardSelectComponents('winpebuilder,win11isobuilder,zentreebuilder,winpescriptbuilder,dtconfigeditor,dcmanager,deploymentwizard,zcmcontent');
end;

function GetDTConfigPath(Value: string): string;
begin Result := DTConfigPage.Values[0]; end;
function GetDTConfigFilesPath(Value: string): string;
begin Result := AddBackslash(DTConfigPage.Values[0]) + 'ncsconfig'; end;
function GetZCMContentPath(Value: string): string;
begin Result := ZCMContentPage.Values[0]; end;
function GetWinPEBuilderPath(Value: string): string;
begin Result := WinPEBuilderPage.Values[0]; end;
function GetWin11ISOBuilderPath(Value: string): string;
begin Result := Win11ISOBuilderPage.Values[0]; end;
function InstallDTConfigFiles: Boolean;
begin Result := OverwriteDTConfig; end;
function InstallZCMContent: Boolean;
begin Result := OverwriteZCMContent; end;

function NextButtonClick(CurPageID: Integer): Boolean;
var MsgText: string;
begin
  Result := True;
  if (CurPageID = DTConfigPage.ID) and WizardIsComponentSelected('dtconfigeditor') then
  begin
    OverwriteDTConfig := True;
    if FileExists(AddBackslash(GetDTConfigFilesPath('')) + 'NCSDeploymentHelper.Config.cfg') then
    begin
      MsgText := 'Directory: ' + GetDTConfigFilesPath('') + ' - overwrite existing DTConfigEditor files? Did you backup your existing files?';
      if MsgBox(MsgText, mbConfirmation, MB_YESNO) = IDNO then OverwriteDTConfig := False;
    end;
  end;
  if (CurPageID = ZCMContentPage.ID) and WizardIsComponentSelected('zcmcontent') then
  begin
    OverwriteZCMContent := True;
    if FileExists(AddBackslash(GetZCMContentPath('')) + 'custom_ostargets.xml') or
       DirExists(AddBackslash(GetZCMContentPath('')) + 'ZCM-BUNDLES') then
    begin
      MsgText := 'Directory: ' + GetZCMContentPath('') + ' - overwrite existing ZCM Content files? Did you backup your existing files?';
      if MsgBox(MsgText, mbConfirmation, MB_YESNO) = IDNO then OverwriteZCMContent := False;
    end;
  end;
end;

procedure CreateDTConfigEditorIni;
var ConfigPath, ConfigFilesPath, IniDir, IniFile, Content: string;
begin
  ConfigPath := GetDTConfigPath('');
  ConfigFilesPath := GetDTConfigFilesPath('');
  IniDir := ExpandConstant('{commonappdata}\OpenText\DTConfigEditor');
  ForceDirectories(IniDir);
  IniFile := AddBackslash(IniDir) + 'DTConfigEditor.ini';
  Content :=
    'Path_ZmgExp=C:\Novell\ZENworks\bin\preboot\zmgexp.bat' + #13#10 +
    'Path_ZmgImage=' + #13#10 +
    'Path_NcsConfig=' + ConfigFilesPath + #13#10 +
    'Path_AddonImages=' + ConfigPath + #13#10 +
    'Path_CFG=' + ConfigFilesPath + '\NCSDeploymentHelper.Config.cfg' + #13#10 +
    'Path_REG1=' + ConfigFilesPath + '\AuthHookNCS-Config.reg' + #13#10 +
    'Path_REG2=' + ConfigFilesPath + '\NCSDeploymentControl.reg' + #13#10 +
    'Path_REG3=' + ConfigFilesPath + '\NCSMonitorDeployment-Config.reg' + #13#10 +
    'Path_REG4=' + ConfigFilesPath + '\NCSMonitorDeployment-RunKey.reg' + #13#10 +
    'Path_XML=' + ConfigFilesPath + '\unattend.xml' + #13#10 +
    'DataFolder=C:\DTConfigData' + #13#10 +
    'Recent0=C:\DTConfigData\MTL\MTL.dtce' + #13#10 +
    'Recent1=' + #13#10 + 'Recent2=' + #13#10 + 'Recent3=' + #13#10 + 'Recent4=' + #13#10;
  SaveStringToFile(IniFile, Content, False);
end;

procedure GrantDTConfigPermissions;
var ResultCode: Integer;
begin
  ForceDirectories(ExpandConstant('{commonappdata}\OpenText\DTConfigEditor'));
  Exec('icacls.exe', '"' + ExpandConstant('{commonappdata}\OpenText\DTConfigEditor') + '" /grant *S-1-5-32-545:(OI)(CI)M', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if (CurStep = ssPostInstall) and WizardIsComponentSelected('dtconfigeditor') then
  begin
    CreateDTConfigEditorIni;
    GrantDTConfigPermissions;
  end;
end;

function ShouldSkipPage(PageID: Integer): Boolean;
begin
  Result := False;
  if (PageID = WinPEBuilderPage.ID) and not WizardIsComponentSelected('winpebuilder') then Result := True;
  if (PageID = Win11ISOBuilderPage.ID) and not WizardIsComponentSelected('win11isobuilder') then Result := True;
  if (PageID = DTConfigPage.ID) and not WizardIsComponentSelected('dtconfigeditor') then Result := True;
  if (PageID = ZCMContentPage.ID) and not WizardIsComponentSelected('zcmcontent') then Result := True;
end;

function IsDotNetDesktop10Installed: Boolean;
var
  DotNetExe: string;
  OutputFile: string;
  OutputText: AnsiString;
  ResultCode: Integer;
begin
  Result := False;

  DotNetExe := ExpandConstant('{commonpf64}\dotnet\dotnet.exe');
  OutputFile := ExpandConstant('{tmp}\dotnet-runtimes.txt');

  if not FileExists(DotNetExe) then
    Exit;

  DeleteFile(OutputFile);

  if Exec(
       ExpandConstant('{cmd}'),
       '/C ""' + DotNetExe + '" --list-runtimes > "' + OutputFile + '" 2>&1"',
       '',
       SW_HIDE,
       ewWaitUntilTerminated,
       ResultCode) then
  begin
    if (ResultCode = 0) and LoadStringFromFile(OutputFile, OutputText) then
    begin
      Result := Pos('Microsoft.WindowsDesktop.App 10.', OutputText) > 0;
      if Result then
        Log('Microsoft .NET 10 Desktop Runtime detected using dotnet --list-runtimes.')
      else
        Log('Microsoft .NET 10 Desktop Runtime not present in dotnet --list-runtimes output.');
    end;
  end;
end;

function ResolveDotNetDesktop10Url(var DownloadUrl: string): Boolean;
var
  PsFile: string;
  UrlFile: string;
  Ps: string;
  ResultCode: Integer;
  UrlText: AnsiString;
begin
  Result := False;
  DownloadUrl := '';
  PsFile := ExpandConstant('{tmp}\Resolve-DotNetDesktop10.ps1');
  UrlFile := ExpandConstant('{tmp}\dotnet10-download-url.txt');

  Ps :=
    '$ErrorActionPreference = ''Stop''' + #13#10 +
    '$metadataUrl = ''https://builds.dotnet.microsoft.com/dotnet/release-metadata/10.0/releases.json''' + #13#10 +
    '$metadata = Invoke-RestMethod -Uri $metadataUrl -UseBasicParsing' + #13#10 +
    '$latestVersion = $metadata.''latest-release''' + #13#10 +
    '$release = $metadata.releases | Where-Object { $_.''release-version'' -eq $latestVersion } | Select-Object -First 1' + #13#10 +
    'if (-not $release) { throw ''Latest .NET 10 release entry not found.'' }' + #13#10 +
    '$file = $release.windowsdesktop.files | Where-Object { $_.rid -eq ''win-x64'' -and $_.url -match ''windowsdesktop-runtime.*win-x64\.exe$'' } | Select-Object -First 1' + #13#10 +
    'if (-not $file) { $file = $release.windowsdesktop.files | Where-Object { $_.rid -eq ''win-x64'' -and $_.name -match ''windowsdesktop-runtime.*win-x64\.exe$'' } | Select-Object -First 1 }' + #13#10 +
    'if (-not $file) { throw ''.NET 10 Desktop Runtime x64 installer not found.'' }' + #13#10 +
    '[System.IO.File]::WriteAllText(''' + UrlFile + ''', $file.url, [System.Text.Encoding]::ASCII)' + #13#10;

  DeleteFile(UrlFile);
  if not SaveStringToFile(PsFile, Ps, False) then
    Exit;

  if not Exec(
    ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
    '-NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "' + PsFile + '"',
    '', SW_HIDE, ewWaitUntilTerminated, ResultCode) then
    Exit;

  if (ResultCode = 0) and LoadStringFromFile(UrlFile, UrlText) then
  begin
    DownloadUrl := Trim(UrlText);
    Result := DownloadUrl <> '';
  end;
end;

function InstallDotNetDesktop10: Boolean;
var
  DownloadUrl: string;
  RuntimeInstaller: string;
  LogDir: string;
  LogFile: string;
  ResultCode: Integer;
  ErrorText: string;
begin
  Result := False;
  RuntimeInstaller := ExpandConstant('{tmp}\windowsdesktop-runtime-10-win-x64.exe');
  LogDir := ExpandConstant('{commonappdata}\OpenText\DeploymentTools\Logs');
  ForceDirectories(LogDir);
  LogFile := AddBackslash(LogDir) + 'dotnet10-install.log';

  if not ResolveDotNetDesktop10Url(DownloadUrl) then
  begin
    MsgBox('The current Microsoft .NET 10 Desktop Runtime download URL could not be determined.', mbError, MB_OK);
    Exit;
  end;

  DotNetDownloadPage.Clear;
  DotNetDownloadPage.Add(DownloadUrl, 'windowsdesktop-runtime-10-win-x64.exe', '');
  DotNetDownloadPage.Show;
  try
    try
      DotNetDownloadPage.Download;
    except
      if DotNetDownloadPage.AbortedByUser then
        ErrorText := 'The .NET 10 Desktop Runtime download was canceled.'
      else
        ErrorText := 'The .NET 10 Desktop Runtime download failed: ' + GetExceptionMessage;
      MsgBox(ErrorText, mbError, MB_OK);
      Exit;
    end;
  finally
    DotNetDownloadPage.Hide;
  end;

  DotNetInstallPage.SetText(
    'Installing Microsoft .NET 10 Desktop Runtime...',
    ExtractFileName(RuntimeInstaller));
  DotNetInstallPage.Show;
  try
    DotNetInstallPage.Animate;
    WizardForm.Refresh;
    if not Exec(
      RuntimeInstaller,
      '/install /quiet /norestart /log "' + LogFile + '"',
      '', SW_HIDE, ewWaitUntilTerminated, ResultCode) then
    begin
      MsgBox('The Microsoft .NET 10 Desktop Runtime installer could not be started.', mbError, MB_OK);
      Exit;
    end;
  finally
    DotNetInstallPage.Hide;
  end;

  Result := (ResultCode = 0) or (ResultCode = 3010) or (ResultCode = 1641);
  if not Result then
    MsgBox('Microsoft .NET 10 Desktop Runtime installation failed. Exit code: ' + IntToStr(ResultCode) + '. Log: ' + LogFile, mbError, MB_OK);
end;
function PrepareToInstall(var NeedsRestart: Boolean): string;
begin
  Result := '';
  if not IsDotNetDesktop10Installed then
  begin
    WizardForm.StatusLabel.Caption := 'Installing Microsoft .NET 10 Desktop Runtime...';
    if not InstallDotNetDesktop10 then
    begin
      Result := 'Microsoft .NET 10 Desktop Runtime is required, but download or installation failed. Check C:\ProgramData\OpenText\DeploymentTools\Logs\dotnet10-install.log.';
      Exit;
    end;
    if not IsDotNetDesktop10Installed then
      Result := 'The .NET installer completed, but Microsoft.WindowsDesktop.App 10.x was not detected.';
  end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var ResultCode: Integer;
begin
  if CurUninstallStep = usUninstall then
  begin
    if FileExists(ExpandConstant('{app}\WinPEBuilder\WinPEBuilder.exe')) then Exec(ExpandConstant('{app}\WinPEBuilder\WinPEBuilder.exe'), '/UNINSTALL /S', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
    if FileExists(ExpandConstant('{app}\Win11ISOBuilder\Win11ISOBuilder.exe')) then Exec(ExpandConstant('{app}\Win11ISOBuilder\Win11ISOBuilder.exe'), '/UNINSTALL /S', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  end;
end;

[Run]
Filename: "{app}\WinPEBuilder\WinPEBuilder.exe"; Parameters: "/S /WORKINGDIR=""{code:GetWinPEBuilderPath}"""; Components: winpebuilder; Flags: waituntilterminated runhidden
Filename: "{app}\Win11ISOBuilder\Win11ISOBuilder.exe"; Parameters: "/S /WORKINGDIR=""{code:GetWin11ISOBuilderPath}"""; Components: win11isobuilder; Flags: waituntilterminated runhidden
Filename: "{app}\DeploymentWizard\DeploymentWizard.exe"; Description: "Start Deployment Wizard"; Components: deploymentwizard; Flags: nowait postinstall skipifsilent
