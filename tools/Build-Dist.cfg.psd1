# Build-Dist configuration for the OpenText ZCM Deployment Tools installer.
# Copyright by Oliver vorm Walde, Opentext 2026
#
# Path tokens used in Source / Fallback:
#   {GitHub}  -> GitHubRoot
#   {Zip}     -> folder the reference ZIP (ReferenceZip) is extracted to
#   {Src}     -> <ProjectRoot>\src
#   {<Token>} -> folder a GitExports entry is exported to (see below)
# Target paths are relative to the staging folder the .iss is compiled from.
# When Source and Fallback both exist, the newer file wins (FileVersion first,
# LastWriteTime second) - this catches a stale git dist\ folder.
@{
    InstallerVersion = '1.5.5'
    GitHubRoot       = 'C:\Data\GitHub'
    ReferenceZip     = 'C:\Data\otdeploymenttools\OpenText_ZCM_Deployment.zip'
    IsccPath         = '%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe'
    IssFile          = 'otdeploymenttools_with_.net10.iss'
    StagingDir       = 'build\staging'
    ZipExtractDir    = 'build\reference-zip'
    OutputDir        = 'releases'

    # dist\ folders taken from a git ref instead of the working folder, so the checked-out branch does not matter.
    # Token is used in Source / Fallback; the ref is fetched before the export.
    GitExports       = @(
        @{ Token = '{WinPE}'; Repo = 'C:\Data\GitHub\WinPE'; Remote = 'origin'; Ref = 'origin/main'; Path = 'dist'; Target = 'build\git-export\WinPE' }
    )

    # Root assets taken from src\ (iss, wizard images, texts, icon)
    SrcAssets        = @('otdeploymenttools_with_.net10.iss', '153.png', '55.jpg', 'disclaimer.txt', 'info.txt', 'ot.ico')

    Files = @(
        # --- WinPE Image Builder (1.52 built from branch Updates-2026-09; ZIP stays as fallback)
        @{ Target = 'WinPEBuilder\WinPEBuilder.exe';                         Source = '{GitHub}\WinPE-Builder\dist\WinPEBuilder.exe';                          Fallback = '{Zip}\winpebuilder\WinPEBuilder.exe' }
        @{ Target = 'WinPEBuilder\WinPE-Image-Builder-Documentation.pdf';    Source = '{GitHub}\WinPE-Builder\dist\WinPE-Image-Builder-Documentation.pdf';     Fallback = '{Zip}\winpebuilder\WinPE-Image-Builder-Documentation.pdf' }
        @{ Target = 'WinPEBuilder\readme.txt';                               Source = '{GitHub}\WinPE-Builder\dist\readme.txt';                                Fallback = '{Zip}\winpebuilder\readme.txt' }

        # --- Win11 ISO Builder + Win11 Language Extractor
        @{ Target = 'Win11ISOBuilder\Win11ISOBuilder.exe';                   Source = '{GitHub}\Win11-ISO-Builder\dist\Win11ISOBuilder.exe' }
        @{ Target = 'Win11ISOBuilder\Win11-ISO-Builder-Documentation.pdf';   Source = '{GitHub}\Win11-ISO-Builder\dist\Win11-ISO-Builder-Documentation.pdf' }
        @{ Target = 'Win11ISOBuilder\readme.txt';                            Source = '{GitHub}\Win11-ISO-Builder\dist\readme.txt' }
        @{ Target = 'Win11ISOBuilder\Win11LanguageExtractor.Gui.exe';        Source = '{GitHub}\Win11LanguageExtractor\dist\Win11LanguageExtractor.Gui.exe' }
        @{ Target = 'Win11ISOBuilder\Win11LanguageExtractor.Gui.exe.config'; Source = '{GitHub}\Win11LanguageExtractor\dist\Win11LanguageExtractor.Gui.exe.config' }
        @{ Target = 'Win11ISOBuilder\Win11LanguageExtractor.Gui.txt';        Source = '{GitHub}\Win11LanguageExtractor\dist\readme.txt' }

        # --- WinPE Script Builder + WS Config Editor
        @{ Target = 'WinPEScriptBuilder\WinPEScriptBuilder.exe';             Source = '{WinPE}\WinPEScriptBuilder.exe' }
        @{ Target = 'WinPEScriptBuilder\WinPEScriptBuilder-Functions.pdf';   Source = '{WinPE}\WinPEScriptBuilder-Functions.pdf' }
        @{ Target = 'WinPEScriptBuilder\readme.txt';                         Source = '{WinPE}\readme.txt' }
        @{ Target = 'WinPEScriptBuilder\WSConfigEditor.exe';                 Source = '{GitHub}\WSConfigEditor\dist\WSConfigEditor.exe' }
        @{ Target = 'WinPEScriptBuilder\WSConfigEditor-readme.txt';          Source = '{GitHub}\WSConfigEditor\dist\readme.txt' }

        # --- ZEN Tree Builder
        @{ Target = 'ZENTreeBuilder\ZENTreeBuilder.exe';                     Source = '{GitHub}\ZENTreeBuilder\dist\ZENTreeBuilder\ZENTreeBuilder.exe' }
        @{ Target = 'ZENTreeBuilder\ZENTreeBuilder_Functions.pdf';           Source = '{GitHub}\ZENTreeBuilder\dist\ZENTreeBuilder_Functions.pdf' }

        # --- Driver Catalog Manager
        @{ Target = 'DriverCatalogManager\DCManager.exe';                    Source = '{GitHub}\DriverCatalogManager\dist\DCManager.exe' }
        @{ Target = 'DriverCatalogManager\Functions.pdf';                    Source = '{GitHub}\DriverCatalogManager\dist\Functions.pdf' }
        @{ Target = 'DriverCatalogManager\README.txt';                       Source = '{GitHub}\DriverCatalogManager\dist\README.txt' }

        # --- DT Config Editor (program from git dist, templates from src\DTConfigEditor)
        @{ Target = 'DTConfigEditor\DTConfigEditor.exe';                     Source = '{GitHub}\DTConfigEditor\dist\framework-dependent\DTConfigEditor.exe' }
        @{ Target = 'DTConfigEditor\DTConfigEditor_FunctionSummary.pdf';     Source = '{GitHub}\DTConfigEditor\dist\DTConfigEditor_FunctionSummary.pdf' }
        @{ Target = 'DTConfigEditor\readme.txt';                             Source = '{GitHub}\DTConfigEditor\dist\readme.txt' }
        @{ Target = 'DTConfigEditor\AuthHookNCS-Config.reg';                 Source = '{Src}\DTConfigEditor\AuthHookNCS-Config.reg' }
        @{ Target = 'DTConfigEditor\NCSDeploymentControl.reg';               Source = '{Src}\DTConfigEditor\NCSDeploymentControl.reg' }
        @{ Target = 'DTConfigEditor\NCSDeploymentHelper.Config.cfg';         Source = '{Src}\DTConfigEditor\NCSDeploymentHelper.Config.cfg' }
        @{ Target = 'DTConfigEditor\NCSMonitorDeployment-Config.reg';        Source = '{Src}\DTConfigEditor\NCSMonitorDeployment-Config.reg' }
        @{ Target = 'DTConfigEditor\NCSMonitorDeployment-RunKey.reg';        Source = '{Src}\DTConfigEditor\NCSMonitorDeployment-RunKey.reg' }
        @{ Target = 'DTConfigEditor\unattend.xml';                           Source = '{Src}\DTConfigEditor\unattend.xml' }
        @{ Target = 'DTConfigEditor\W11_SYSPREP_TEMPLATE.zmg';               Source = '{Src}\DTConfigEditor\W11_SYSPREP_TEMPLATE.zmg' }
        @{ Target = 'DTConfigEditor\W11_SYSPREP_TEMPLATE_nG.zmg';            Source = '{Src}\DTConfigEditor\W11_SYSPREP_TEMPLATE_nG.zmg' }
        @{ Target = 'DTConfigEditor\W11-ZCMAGENT-x64_empty.zmg';             Source = '{Src}\DTConfigEditor\W11-ZCMAGENT-x64_empty.zmg' }

        # --- Deployment Wizard
        @{ Target = 'DeploymentWizard\DeploymentWizard.exe';                 Source = '{GitHub}\Deployment Wizard\dist\DeploymentWizard.exe' }
        @{ Target = 'DeploymentWizard\DeploymentWizard.cfg';                 Source = '{GitHub}\Deployment Wizard\dist\DeploymentWizard.cfg' }

        # --- ZCM content (src\INSTALL incl. ZmanLauncher-v*.zip + Deployment Monitor / Imaging Share from WinPE dist)
        @{ Target = 'install';                                               Source = '{Src}\INSTALL'; Directory = $true }
        @{ Target = 'install\DeploymentMonitor\Client';                      Source = '{WinPE}\DeploymentMonitor\Client'; Directory = $true }
        @{ Target = 'install\DeploymentMonitor\DeploymentMonitor-Reference.pdf'; Source = '{WinPE}\DeploymentMonitor\DeploymentMonitor-Reference.pdf' }
        @{ Target = 'install\DeploymentMonitor\linux\deployment_monitor.py';     Source = '{WinPE}\DeploymentMonitor\deployment_monitor.py' }
        @{ Target = 'install\DeploymentMonitor\linux\setup-monitor-service.sh';  Source = '{WinPE}\DeploymentMonitor\setup-monitor-service.sh' }
        @{ Target = 'install\DeploymentMonitor\windows\DeploymentMonitor-Setup.exe'; Source = '{WinPE}\DeploymentMonitor-Setup.exe' }
        @{ Target = 'install\ImageConfigShare\ZCMImagingShare-Setup.exe';    Source = '{WinPE}\ZCMImagingShare-Setup.exe' }
    )

    # info.txt check: product name as written in info.txt -> staged file that carries its version
    # (FileVersion; for files without one, e.g. ZIPs, the version in the name "-v1.2.3"). Wildcards allowed.
    VersionCheck = @(
        @{ Label = 'WinPE Image Builder';      Exe = 'WinPEBuilder\WinPEBuilder.exe' }
        @{ Label = 'Win11 ISO Builder';        Exe = 'Win11ISOBuilder\Win11ISOBuilder.exe' }
        @{ Label = 'WinPE Script Builder';     Exe = 'WinPEScriptBuilder\WinPEScriptBuilder.exe' }
        @{ Label = 'DT Config Editor';         Exe = 'DTConfigEditor\DTConfigEditor.exe' }
        @{ Label = 'Driver Catalog Manager';   Exe = 'DriverCatalogManager\DCManager.exe' }
        @{ Label = 'Win11 Language Extractor'; Exe = 'Win11ISOBuilder\Win11LanguageExtractor.Gui.exe' }
        @{ Label = 'WS Config Editor';         Exe = 'WinPEScriptBuilder\WSConfigEditor.exe' }
        @{ Label = 'ZEN Tree Builder';         Exe = 'ZENTreeBuilder\ZENTreeBuilder.exe' }
        @{ Label = 'Wizard';                   Exe = 'DeploymentWizard\DeploymentWizard.exe' }
        @{ Label = 'Deployment Monitor';       Exe = 'install\DeploymentMonitor\windows\DeploymentMonitor-Setup.exe' }
        @{ Label = 'ZCM Imaging Share';        Exe = 'install\ImageConfigShare\ZCMImagingShare-Setup.exe' }
        @{ Label = 'NCS Log Analyzer';         Exe = 'install\NCSLogAnalyzer.exe' }
        @{ Label = 'zmanLauncher';             Exe = 'install\ZmanLauncher-v*.zip' }
    )
}
