# Changelog

## 1.5.5 – 2026-12-18
- Deployment Monitor 1.0.10: dashboard also in Spanish, French, Portuguese (Portugal) and Italian.
- Updated Deployment Monitor reference and WinPE Script Builder function reference (PDF).
- Build: the WinPE files are taken from the released branch (`origin/main`), no longer from whatever
  branch is checked out in the WinPE folder.

## 1.5.4 – 2026-12-18
- DT Config Editor defaults: `NCSDeploymentHelper.Config.cfg` now has `SendMail=0` (was `1`) in
  `[Config.NCS Framework]`: no error mails are sent by default. Set `SendMail=1` and the
  `SendMail.*` server/address values to enable them.

## 1.5.3 – 2026-12-18
- DT Config Editor 0.9.45: balloon help for all template parameters, drop-down choices for
  fixed-value parameters in the Edit and New row dialogs.
- New DT Config Editor template `W11_SYSPREP_TEMPLATE_nG.zmg` (next generation), installed next to
  `W11_SYSPREP_TEMPLATE.zmg`.
- DT Config Editor defaults:
  - `NCSDeploymentHelper.Config.cfg`: `DebugLevel="DEBUG"` (was `DBGALL`), mail subject/body name
    the tool "ot ZCMDeploymentHelper".
  - `NCSMonitorDeployment-Config.reg`: `BundleTreeLiquidMode=0`, `BundleTreeLiquidOpacity=95`.

## 1.5.2 – 2026-12-17
- DT Config Editor 0.9.44: starts with an empty window (File > New / Open), File > Reload from
  project folder (F5), "New row" for parameters that do not exist yet, balloon help for the new
  NCSMonitorDeployment parameters.
- New add-on **NCS Log Analyzer 0.5.2** (`NCSLogAnalyzer.exe`, installed to `C:\Install`).
- DT Config Editor templates:
  - `NCSMonitorDeployment-Config.reg`: ZENworks agent installation progress
    (`ZCMAgentProgress*`), `SuppressStartMenu`, new splash title.
  - `NCSMonitorDeployment-RunKey.reg`: starts `NCSMonitorDeployment.exe` with `--RestartFlag=1`.
- DT Config Editor templates and zmanLauncher are now maintained in `src\` (no longer taken from the reference ZIP).
- `info.txt`: note on the ZENworks version needed for imaging integration (Image Explorer > 26.2).

## 1.5.1 – 2026-12-09
- DT Config Editor templates updated:
  - `AuthHookNCS-Config.reg`: corrected bundle name/folder filters
    (`DenyBasedOnBundleFolderRegExp`), demo customer name.
  - `NCSMonitorDeployment-Config.reg`: log file path and bundle tree display settings
    (`BundleTreeLiquidMode`, `BundleTreeLiquidOpacity`), demo customer name.

## 1.5.0 – 2026-12-02
- Deployment Monitor 1.0.9: the NcsDeploymentReporter shows the progress of the ZENworks agent installation
  (package x of n, percent, stage, restart) read from `ZPA.status`; can be switched off in the DeployEngine settings.
- Updated Deployment Monitor reference and WinPE Script Builder function reference (PDF).
- `info.txt`: Deployment Monitor and ZCM Imaging Share listed as add-ons with their versions.
- Build: Deployment Monitor and ZCM Imaging Share versions are checked against `info.txt`.

## 1.4.9 – 2026-12-01
- DT Config Editor 0.9.39: wizard step descriptions are no longer hidden behind the header.

## 1.4.8 – 2026-11-28
- New build script `tools\Build-Dist.ps1` with config `tools\Build-Dist.cfg.psd1`: stages the files
  from the git projects' `dist\` folders, falls back to the reference ZIP, checks/updates the versions
  in `src\info.txt` and compiles the setup.
- WinPE Image Builder 1.52 now taken from the WinPE-Builder `dist\` folder.
- `info.txt`: DT Config Editor 0.9.36 → 0.9.38.
- Added readmes for DT Config Editor / WS Config Editor / Win11 Language Extractor,
  Win11LanguageExtractor `.exe.config`, WinPE sample scripts (`add-script.cmd`, `winpe-script*.ps1`).
- Fixed: desktop links for ZEN Tree Builder and Deployment Wizard were selectable but never created.
- `info.txt`: "Pre-Release Software" notice removed (release is no longer a pre-release).
- Setup file is named `OT_ZCM_DeploymentTools.exe` (no version); the ZIP keeps the version
  (`OT_ZCM_DeploymentTools_v1.4.8.zip`).
- Wizard texts are staged as UTF-8 with BOM (umlauts in the disclaimer display correctly).

## 1.4.7 – 2026-11-26
- Driver Catalog Manager: switched to Lenovo SCCM driver packages, deployed with PnPUtil.
- Driver Catalog Manager: catalog checksum checks.
- .NET 10 Desktop Runtime check, download and silent install during setup.

## 1.4.5 – 2026-11-23
- WinPE Script Builder reads the driver configuration from Driver Catalog Manager and adds it
  to the generated script (`Get_HWINFO.ps1`).

## 1.4.3 – 2026-11-20
- Stability fixes.
- Deployment Monitor: offline support.

## 1.3.5 – 2026-11-06
- WinPE Script Builder: HTTPS (`https://`) support for the Deployment Monitor.

## 1.3.3 – 2026-11-05
- Win11 ISO Builder and WinPE Script Builder support the new **Deployment Monitor**
  (located in `INSTALL\DeploymentMonitor`).
- Note: the `INSTALL` directory must be overwritten during the update.

## 1.3.0 – 2026-10-26
- .NET 10 Desktop Runtime integrated into the installer and removed from the individual applications.
- Fixes for Windows 11 26H2.
- DT Config Editor: projects.

## 1.2.5 – 2026-10-22
- ZEN Tree Builder uses zmanLauncher to export device folders directly to the zone and re-import them.

## 1.2.3 – 2026-10-08
- `custom_ostargets.xml` updated for Windows 11 26H2.
- Win11 ISO Builder: improved domain join integration (JOINDOMAIN, step 8).

## 1.2.2 – 2026-10-06
- Documentation added to all products.
- WinPE Script Builder and ZEN Tree Builder are now self-contained.
- WinPE Script Builder executable renamed to `WinPEScriptBuilder.exe` (no spaces).
- Note: save your files and uninstall the previous version first, or manually remove the old
  `.dll` files and the old `WinPE Script Builder.exe`.

## 1.2.0 – 2026-10-06
- Win11 ISO Builder: offline driver injection.
- WinPE Script Builder: admin menu, saved projects and several convenience options.

## 1.1.0 – 2026-10-02
- Fixes for the Windows 11 26H2 ADK.
- Golden image naming changed from `W11_xxxx_SYSPREP_xx_xx.x64.zmg` to `W11_xxxx_xx_xx_SYSPREP_x64.zmg`.
- Added a `custom_ostargets.xml` for Windows 11 26H2.

## 1.0.3 – 2026-10-01
- Windows 11 26H2 ADK support.
- Win11 ISO Builder: missing product key feature added.
- Additional storage profile for the preboot bundle.

## 1.0.2 – 2026-09-30
- WinPE Image Builder: icon upload.
- WinPE Script Builder: better structured PowerShell script output.

## 1.0.1 – 2026-09-28
- Win11 ISO Builder: stability enhancements.
- DT Config Editor: multiple interface languages.
