# Changelog

## 1.4.8 – 2026-11-28
- New build script `tools\Build-Dist.ps1` with config `tools\Build-Dist.cfg.psd1`: stages the files
  from the git projects' `dist\` folders, falls back to the reference ZIP, checks/updates the versions
  in `src\info.txt` and compiles the setup.
- WinPE Image Builder 1.52 now taken from the WinPE-Builder `dist\` folder.
- `info.txt`: DT Config Editor 0.9.36 → 0.9.38.
- Added ZEN Tree Builder flyer, readmes for DT Config Editor / WS Config Editor / Win11 Language Extractor,
  Win11LanguageExtractor `.exe.config`, WinPE sample scripts (`add-script.cmd`, `winpe-script*.ps1`).
- Fixed: desktop links for ZEN Tree Builder and Deployment Wizard were selectable but never created.
- Training PDFs are not shipped.
- `info.txt`: "Pre-Release Software" notice removed (release is no longer a pre-release).
- Setup file is named `OT_ZCM_DeploymentTools.exe` (no version); the ZIP keeps the version
  (`OT_ZCM_DeploymentTools_v1.4.8.zip`).
- Wizard texts are staged as UTF-8 with BOM (umlauts in the disclaimer display correctly).

## 1.4.7 – 2026-11-26
- .NET 10 Desktop Runtime check, download and silent install during setup.
