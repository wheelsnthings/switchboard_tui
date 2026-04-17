function Register-ModuleActionsForCurrentModule {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Module
    )

    . (Join-Path $Module.ActionsRoot 'settings-helpers.ps1')
    . (Join-Path $Module.ActionsRoot 'settings-menu-actions.ps1')
    . (Join-Path $Module.ActionsRoot 'workflow.ps1')
    . (Join-Path $Module.ActionsRoot 'run-ai.ps1')
    . (Join-Path $Module.ActionsRoot 'project-settings.ps1')
    . (Join-Path $Module.ActionsRoot 'module-settings.ps1')
    . (Join-Path $Module.ActionsRoot 'create-project.ps1')

    Register-ModuleAction -ModuleId $Module.Id -Id 'general.run-ai' -Handler ${function:Invoke-GeneralRunAi}
    Register-ModuleAction -ModuleId $Module.Id -Id 'general.register-source' -Handler ${function:Invoke-GeneralRegisterSource}
    Register-ModuleAction -ModuleId $Module.Id -Id 'general.open-inbox' -Handler ${function:Invoke-GeneralOpenInbox}
    Register-ModuleAction -ModuleId $Module.Id -Id 'general.open-raw-data' -Handler ${function:Invoke-GeneralOpenRawData}
    Register-ModuleAction -ModuleId $Module.Id -Id 'general.open-extracted-data' -Handler ${function:Invoke-GeneralOpenExtractedData}
    Register-ModuleAction -ModuleId $Module.Id -Id 'general.open-curated-data' -Handler ${function:Invoke-GeneralOpenCuratedData}
    Register-ModuleAction -ModuleId $Module.Id -Id 'general.create-extraction-batch' -Handler ${function:Invoke-GeneralCreateExtractionBatch}
    Register-ModuleAction -ModuleId $Module.Id -Id 'general.curate-extracted-data' -Handler ${function:Invoke-GeneralCurateExtractedData}
    Register-ModuleAction -ModuleId $Module.Id -Id 'general.set-basic-mode' -Handler ${function:Invoke-GeneralSetBasicMode}
    Register-ModuleAction -ModuleId $Module.Id -Id 'general.set-orchestrator-mode' -Handler ${function:Invoke-GeneralSetOrchestratorMode}
    Register-ModuleAction -ModuleId $Module.Id -Id 'general.project-settings' -Handler ${function:Invoke-GeneralProjectSettings}
    Register-ModuleAction -ModuleId $Module.Id -Id 'general.create-project' -Handler ${function:Invoke-GeneralCreateProject}
    Register-ModuleAction -ModuleId $Module.Id -Id 'general.module-settings' -Handler ${function:Invoke-GeneralModuleSettings}
    Register-ModuleAction -ModuleId $Module.Id -Id 'general.module-settings.set-ai-tool' -Handler ${function:Invoke-GeneralSetModuleAiTool}
    Register-ModuleAction -ModuleId $Module.Id -Id 'general.module-settings.open-json' -Handler ${function:Invoke-GeneralOpenModuleSettingsJson}
    Register-ModuleAction -ModuleId $Module.Id -Id 'general.project-settings.open-json' -Handler ${function:Invoke-GeneralOpenProjectSettingsJson}
    Register-ModuleAction -ModuleId $Module.Id -Id 'general.project-settings.switch-mode' -Handler ${function:Invoke-GeneralSwitchMode}
}
