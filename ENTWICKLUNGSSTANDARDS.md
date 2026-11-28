# Entwicklungsstandards für neue Projekte

**Geltungsbereich:** Alle neuen PowerShell-/Deployment-Projekte (analog zu Win11-ISO-Builder, WinPE-Builder, ZPM Dashboard)
**Version:** 1.4
**Stand:** 2026-07-30

Diese Datei dient als Referenzdokument, auf das in jedem neuen Projekt-Repository (z. B. in dessen `README.md` oder `CLAUDE.md`) verwiesen wird.

---

## Copyright by Oliver vorm Walde, Opentext <year>

Jede Skript-/Moduldatei erhält diesen Copyright-Vermerk (im `.NOTES`-Block der Comment-based Help, siehe Abschnitt 1):


`<year>` wird beim Erstellen der Datei durch das aktuelle Jahr ersetzt und bei fortlaufenden Änderungen nicht rückwirkend geändert (Erstellungsjahr bleibt stehen, ggf. als Bereich `2026-2027` erweitern, sobald ein Jahreswechsel mit tatsächlicher Änderung zusammenfällt).

---

## 1. Coding Standards

- **PowerShell 5.1-kompatibel**, keine externen Runtimes/Module
  - Tests: **Pester 3.4** In-Box-Syntax (keine Pester 5-Syntax)
  - Windows Update: über die **WUA COM API** (`Microsoft.Update.Session`), keine externen Update-Module
- **GUI-Framework: WPF/XAML** (nicht WinForms) für alle neuen Projekte
  - XAML-Layout separat von der PowerShell-Logik halten (z. B. `.xaml`-Datei per `[System.Windows.Markup.XamlReader]` laden)
- Jedes Skript erhält Comment-based Help: `.SYNOPSIS`, `.DESCRIPTION`, `.PARAMETER`, `.NOTES` (mit Copyright, `Version:` und Changelog — siehe oben)
- **Versionierung:** `+0.01` für kleinere Änderungen, Changelog bei **jeder** Änderung aktualisieren
  - Bei GUI-Skripten zusätzlich `$script:*Version` synchron zum aktuellen Changelog-Kopf halten
- Zentrale, gemeinsam genutzte **`Write-Log`-Funktion** (Zeitstempel, Severity, Component)
- Alle konfigurierbaren Werte kommen aus einer **cfg** (Konfigurationsdatei/-objekt) — **keine hartkodierten Pfade**
- `try/catch` mit `$ErrorActionPreference = 'Stop'` in kritischen Abschnitten
- **UTF-8 mit BOM** für jede Produktivdatei: Der Copyright-Header enthält ein Nicht-ASCII-Zeichen ("ö"), und PowerShell 5.1 liest BOM-loses UTF-8 falsch ein.
  - Nach dem Erstellen/Bearbeiten einer Datei diese als **UTF-8-mit-BOM** zurückschreiben (Standard-Schreibwerkzeuge lassen das BOM häufig weg — BOM muss danach erneut gesetzt werden)

---

## 2. Mandatory Workflow (Backups)

- **Vor** dem Bearbeiten eines bestehenden Skripts: `.\tools\Backup-Scripts.ps1` ausführen
  - Legt `backup\YYYY-MM-DD\` an (einmal pro Tag, überspringt wenn bereits vorhanden)
- **Nach** dem Bearbeiten eines Skripts: Version und Changelog hochzählen
- Nach einer abgeschlossenen Arbeitseinheit: Snapshot erstellen mit `.\tools\Backup-Scripts.ps1 -Snapshot`
- Nach jeder Änderung die vollständige Testsuite laufen lassen:
  ```
  powershell.exe -STA -ExecutionPolicy Bypass -Command "Invoke-Pester .\tests"
  ```
- Zusätzlich **PSScriptAnalyzer** über jedes geänderte Skript laufen lassen (vor dem Commit):
  ```
  Invoke-ScriptAnalyzer -Path .\<Skript>.ps1 -Recurse
  ```

---

## 2a. Standard-Ordner `tools\`

Jedes Projekt (analog zu Win11-ISO-Builder, WinPE-Builder, ZPM Dashboard) besitzt einen `tools\`-Ordner mit mindestens:

| Skript | Zweck |
|---|---|
| `Backup-Scripts.ps1` | Siehe oben — Tages-Backup vor Änderungen, `-Snapshot`-Modus nach Abschluss einer Arbeitseinheit |
| `Build-Dist.ps1` | Erstellt das Distributions-/Release-Artefakt des Projekts (z. B. gepacktes Modul, ZIP, fertiges Deployment-Paket) |

Bei einem neuen Projekt werden beide Skripte aus einem der bestehenden Projekte übernommen und ggf. projektspezifisch angepasst — nicht neu geschrieben.

---

## 3. Dokumentation

Jedes Projekt-Repository enthält mindestens:

| Datei | Zweck |
|---|---|
| `README.md` | Projektüberblick, Installation, Nutzung, Voraussetzungen |
| `CLAUDE.md` | Working Agreement für KI-gestützte Entwicklung (Konventionen, Kontext) |
| `CHANGELOG.md` | Chronologische Liste aller Versionsänderungen |
| `.gitignore` | Projektspezifisch, schließt Backups/Build-Artefakte aus |

- Inline-Dokumentation über Comment-based Help (siehe Abschnitt 1) ersetzt keine README
- Screenshots/GUI-Beispiele bei GUI-Tools im README empfohlen

---

## 4. OpenText-Farbspektrum (GUI/WPF)

Für GUI-Tools (WPF/XAML), die sich optisch an OpenText orientieren sollen, folgende Farbpalette. **Hinweis:** OpenText veröffentlicht kein offizielles öffentliches Brand-Farbschema; die Werte unten stammen aus Marken-Datenbanken (Brandfetch, BrandColorCode) und sind Näherungswerte, keine verbindlichen Vorgaben.

### Primärfarben

| Farbe | Hex | RGB |
|---|---|---|
| Corporate Blue (dunkel) | `#001889` | 0, 24, 137 |
| Cerulean (helles Blau) | `#00AEED` | 0, 174, 237 |
| Big Stone (dunkler Neutralton) | `#101D30` | 16, 29, 48 |
| Weiß | `#FFFFFF` | 255, 255, 255 |

### Ergänzende UI-Funktionsfarben (nicht markenspezifisch, gängige Konventionen)

| Zweck | Hex |
|---|---|
| Hintergrund (hell) | `#F4F6F9` |
| Text (Standard) | `#101D30` |
| Erfolg | `#2E8540` |
| Warnung | `#F2A900` |
| Fehler | `#D0021B` |

**XAML-Ressourcen-Dictionary (in der `.xaml`-Datei oder als eigene `Colors.xaml`):**
```xml
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                     xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
    <SolidColorBrush x:Key="PrimaryBrush"    Color="#001889"/>
    <SolidColorBrush x:Key="AccentBrush"     Color="#00AEED"/>
    <SolidColorBrush x:Key="DarkBrush"       Color="#101D30"/>
    <SolidColorBrush x:Key="BackgroundBrush" Color="#F4F6F9"/>
    <SolidColorBrush x:Key="SuccessBrush"    Color="#2E8540"/>
    <SolidColorBrush x:Key="WarningBrush"    Color="#F2A900"/>
    <SolidColorBrush x:Key="ErrorBrush"      Color="#D0021B"/>
</ResourceDictionary>
```

Einbindung z. B. per `MergedDictionaries` in der Haupt-XAML-Datei; Zugriff aus PowerShell heraus über `$Window.FindResource('PrimaryBrush')`.

Farbschema ist final bestätigt.
