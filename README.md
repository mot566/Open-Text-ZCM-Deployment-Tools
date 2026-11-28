# Open Text ZCM Deployment Tools

Installer for the **OpenText ZENworks Deployment Tools Suite** – a community toolset that prepares
Windows deployment environments for OpenText ZENworks Configuration Management (ZCM) and NCS
as a modern replacement for the retired Microsoft Deployment Toolkit (MDT).

> Community project – not officially supported by OpenText. Pre-release software.

## Included components

| Component | Purpose |
|---|---|
| WinPE Image Builder | Build and maintain WinPE boot images |
| Win11 ISO Builder (+ Win11 Language Extractor) | Golden image ISO creation |
| WinPE Script Builder (+ WS Config Editor) | Generate WinPE deployment scripts |
| ZEN Tree Builder | Design ZENworks device folder layouts offline |
| DT Config Editor | Manage NCS deployment configuration files |
| Driver Catalog Manager | Download, classify and package drivers |
| Deployment Wizard | Run the tools in the right order |
| Additional examples | ZCM imaging scripts, bundles, Deployment Monitor, Imaging Share setup |

Current versions are listed in [`src/info.txt`](src/info.txt).

## Requirements

- Windows x64, administrator rights
- Microsoft .NET 10 Desktop Runtime (downloaded and installed automatically by the setup if missing)

Build machine:
- [Inno Setup 6](https://jrsoftware.org/isinfo.php)
- Windows PowerShell 5.1
- The tool projects checked out under `C:\Data\GitHub` with built `dist\` folders
  (paths are configured in [`tools/Build-Dist.cfg.psd1`](tools/Build-Dist.cfg.psd1))

## Build

```powershell
.\tools\Build-Dist.ps1 -UpdateInfo
```

The script
1. stages all program files from the projects' `dist\` folders into `build\staging\`,
2. checks the versions in `src\info.txt` against the executables (`-UpdateInfo` fixes them),
3. compiles the setup into `releases\OT_ZCM_DeploymentTools.exe` and packs it as
   `releases\OT_ZCM_DeploymentTools_v<version>.zip` (+ SHA256SUMS.txt).

`-NoCompile` stops after staging and the version check.

## Install

Run `OT_ZCM_DeploymentTools.exe` (inside `OT_ZCM_DeploymentTools_v<version>.zip`). Programs are installed to
`C:\Program Files\OpenText\Deployment`; data locations for WinPE Builder, Win11 ISO Builder,
DT Config Editor and the ZCM examples can be chosen in the wizard.

## Feedback

okoelsch@opentext.com or ovormwalde@opentext.com

© OpenText 2026, Oliver Kölsch & Oliver vorm Walde
