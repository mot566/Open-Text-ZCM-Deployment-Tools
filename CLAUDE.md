# Open Text ZCM Deployment Tools – Installer

## Project Rules
Use .\ENTWICKLUNGSSTANDARDS.md as a reference.

## Project Description
Inno Setup installer that bundles the OpenText ZENworks Deployment Tools Suite
(WinPE Image Builder, Win11 ISO Builder, WinPE Script Builder, ZEN Tree Builder,
DT Config Editor, Driver Catalog Manager, Deployment Wizard and add-ons) into one setup.

## Layout
- `src\otdeploymenttools_with_.net10.iss` – Inno Setup script (incl. .NET 10 Desktop Runtime check/download)
- `src\info.txt`, `src\disclaimer.txt`, `src\*.png|jpg|ico` – wizard texts and images
- `src\DTConfigEditor\` – DT Config Editor templates (.reg, .cfg, unattend.xml, .zmg); maintained here, not in the ZIP
- `src\INSTALL\` – ZCM imaging examples and `ZmanLauncher-v*.zip` (version read from the file name) (installed to C:\Install by default)
- `tools\Build-Dist.ps1` + `tools\Build-Dist.cfg.psd1` – stages the files and compiles the setup
- `build\` (staging, ignored), `releases\` (setup output, ignored)

## Build facts
- Program files come from the `dist\` folders of the sibling git projects under `C:\Data\GitHub`
  (mapping in `Build-Dist.cfg.psd1`). The reference ZIP `C:\Data\otdeploymenttools\OpenText_ZCM_Deployment.zip`
  is only the fallback for stale dist folders
  (newer FileVersion / LastWriteTime wins, identical SHA256 keeps the dist file).
- WinPE Script Builder, Deployment Monitor and Imaging Share come from `origin/main` of the WinPE project
  (`GitExports` in the cfg, exported to `build\git-export`), not from its working folder (often a test branch).
- `-UpdateInfo` writes the detected program versions into `src\info.txt`.
- Installer version: `InstallerVersion` in the cfg (passed to ISCC as `/DMyAppVersion`); keep the default
  in the .iss and the changelog in the .iss header in sync.
- Text files are staged as UTF-8 with BOM so Inno Setup shows umlauts.
- Training PDFs and the ZEN Tree Builder flyer are intentionally NOT shipped.
- Output names: setup `OT_ZCM_DeploymentTools.exe` (no version), ZIP `OT_ZCM_DeploymentTools_v<version>.zip`.
