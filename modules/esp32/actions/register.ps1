function Register-ModuleActionsForCurrentModule {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Module
    )

    . (Join-Path $Module.ActionsRoot 'settings-helpers.ps1')
    . (Join-Path $Module.ActionsRoot 'settings-menu-actions.ps1')
    . (Join-Path $Module.ActionsRoot 'import-project.ps1')
    . (Join-Path $Module.ActionsRoot 'run-ai.ps1')
    . (Join-Path $Module.ActionsRoot 'upload.ps1')
    . (Join-Path $Module.ActionsRoot 'serial-monitor.ps1')
    . (Join-Path $Module.ActionsRoot 'project-settings.ps1')
    . (Join-Path $Module.ActionsRoot 'module-settings.ps1')
    . (Join-Path $Module.ActionsRoot 'create-project.ps1')

    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.import-project' -Handler ${function:Invoke-Esp32ImportExistingProject}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.run-ai' -Handler ${function:Invoke-Esp32RunAi}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.set-basic-mode' -Handler ${function:Invoke-Esp32SetBasicMode}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.set-orchestrator-mode' -Handler ${function:Invoke-Esp32SetOrchestratorMode}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.upload' -Handler ${function:Invoke-Esp32Upload}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.serial-monitor' -Handler ${function:Invoke-Esp32SerialMonitor}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.project-settings' -Handler ${function:Invoke-Esp32ProjectSettings}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.module-settings' -Handler ${function:Invoke-Esp32ModuleSettings}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.module-settings.set-ai-tool' -Handler ${function:Invoke-Esp32SetModuleAiTool}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.module-settings.set-pio-exe-path' -Handler ${function:Invoke-Esp32SetPlatformIoExePath}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.install-platform-support' -Handler ${function:Invoke-Esp32InstallPlatformSupport}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.module-settings.set-default-board' -Handler ${function:Invoke-Esp32SetDefaultBoard}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.module-settings.search-default-board' -Handler ${function:Invoke-Esp32SearchDefaultBoard}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.module-settings.choose-default-board' -Handler ${function:Invoke-Esp32ChooseDefaultBoard}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.module-settings.manual-default-board' -Handler ${function:Invoke-Esp32ManualDefaultBoard}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.module-settings.set-default-port' -Handler ${function:Invoke-Esp32SetDefaultPort}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.module-settings.choose-default-port' -Handler ${function:Invoke-Esp32ChooseDefaultPort}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.module-settings.manual-default-port' -Handler ${function:Invoke-Esp32ManualDefaultPort}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.module-settings.set-default-baud' -Handler ${function:Invoke-Esp32SetDefaultBaud}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.module-settings.set-default-environment' -Handler ${function:Invoke-Esp32SetDefaultEnvironment}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.module-settings.open-json' -Handler ${function:Invoke-Esp32OpenModuleSettingsJson}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.project-settings.set-board' -Handler ${function:Invoke-Esp32SetProjectBoard}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.project-settings.search-board' -Handler ${function:Invoke-Esp32SearchProjectBoard}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.project-settings.choose-board' -Handler ${function:Invoke-Esp32ChooseProjectBoard}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.project-settings.manual-board' -Handler ${function:Invoke-Esp32ManualProjectBoard}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.project-settings.set-port' -Handler ${function:Invoke-Esp32SetProjectPort}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.project-settings.choose-port' -Handler ${function:Invoke-Esp32ChooseProjectPort}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.project-settings.manual-port' -Handler ${function:Invoke-Esp32ManualProjectPort}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.project-settings.set-baud' -Handler ${function:Invoke-Esp32SetProjectBaud}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.project-settings.set-environment' -Handler ${function:Invoke-Esp32SetProjectEnvironment}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.project-settings.open-json' -Handler ${function:Invoke-Esp32OpenProjectSettingsJson}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.project-settings.switch-mode' -Handler ${function:Invoke-Esp32SwitchMode}
    Register-ModuleAction -ModuleId $Module.Id -Id 'esp32.create-project' -Handler ${function:Invoke-Esp32CreateProject}
}
