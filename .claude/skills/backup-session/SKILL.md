---
name: backup-session
description: Create the daily dated backup of all source files before a change session. Use at the start of any session that will modify source files.
disable-model-invocation: true
---

Run the project backup helper from the project root:

```powershell
.\tools\Backup-Scripts.ps1
```

It copies all source files (`*.ps1`, `*.psm1`, `*.cfg`, `*.xaml`, `*.xml`, `*.cmd`)
to `backup\<YYYY-MM-DD>\` preserving the relative folder structure, and exits
without copying if today's backup folder already exists (at most one backup set
per day). This must run BEFORE editing any existing script (see CLAUDE.md).

After completing an implementation phase, additionally create a snapshot:

```powershell
.\tools\Backup-Scripts.ps1 -Snapshot "phase-N <short description>"
```

Snapshots are zipped to `snapshots\` (src, payload, tools, tests, docs,
build-config.cfg); the newest 30 are kept (`-SnapshotRetention` to override).
