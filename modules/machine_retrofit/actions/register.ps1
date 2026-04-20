function Register-ModuleActionsForCurrentModule {
    param([Parameter(Mandatory)][hashtable]$Module)

    . (Join-Path $Module.ActionsRoot 'settings-helpers.ps1')
    . (Join-Path $Module.ActionsRoot 'settings-menu-actions.ps1')
    . (Join-Path $Module.ActionsRoot 'workflow.ps1')
    . (Join-Path $Module.ActionsRoot 'run-ai.ps1')
    . (Join-Path $Module.ActionsRoot 'project-settings.ps1')
    . (Join-Path $Module.ActionsRoot 'module-settings.ps1')
    . (Join-Path $Module.ActionsRoot 'create-project.ps1')

    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.run-ai' -Handler ${function:Invoke-MachineRetrofitRunAi}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.register-source' -Handler ${function:Invoke-MachineRetrofitRegisterSource}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.open-inbox' -Handler ${function:Invoke-MachineRetrofitOpenInbox}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.open-raw-data' -Handler ${function:Invoke-MachineRetrofitOpenRawData}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.open-extracted-data' -Handler ${function:Invoke-MachineRetrofitOpenExtractedData}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.open-curated-data' -Handler ${function:Invoke-MachineRetrofitOpenCuratedData}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.open-architecture' -Handler ${function:Invoke-MachineRetrofitOpenArchitectureNotes}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.open-interfaces' -Handler ${function:Invoke-MachineRetrofitOpenInterfaceMap}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.open-replacement-design' -Handler ${function:Invoke-MachineRetrofitOpenReplacementDesign}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.create-extraction-batch' -Handler ${function:Invoke-MachineRetrofitCreateExtractionBatch}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.curate-extracted-data' -Handler ${function:Invoke-MachineRetrofitCurateExtractedData}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.chunk-large-source' -Handler ${function:Invoke-MachineRetrofitChunkLargeSource}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.record-experiment' -Handler ${function:Invoke-MachineRetrofitRecordExperiment}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.create-finding' -Handler ${function:Invoke-MachineRetrofitCreateFinding}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.create-hypothesis' -Handler ${function:Invoke-MachineRetrofitCreateHypothesis}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.create-curated-note' -Handler ${function:Invoke-MachineRetrofitCreateCuratedNote}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.build-context' -Handler ${function:Invoke-MachineRetrofitBuildReverseEngineeringContext}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.validate-metadata' -Handler ${function:Invoke-MachineRetrofitValidateMetadata}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.find-duplicate-vocabulary' -Handler ${function:Invoke-MachineRetrofitFindDuplicateVocabulary}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.set-basic-mode' -Handler ${function:Invoke-MachineRetrofitSetBasicMode}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.set-orchestrator-mode' -Handler ${function:Invoke-MachineRetrofitSetOrchestratorMode}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.project-settings' -Handler ${function:Invoke-MachineRetrofitProjectSettings}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.create-project' -Handler ${function:Invoke-MachineRetrofitCreateProject}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.module-settings' -Handler ${function:Invoke-MachineRetrofitModuleSettings}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.module-settings.set-ai-tool' -Handler ${function:Invoke-MachineRetrofitSetModuleAiTool}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.module-settings.open-json' -Handler ${function:Invoke-MachineRetrofitOpenModuleSettingsJson}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.project-settings.open-json' -Handler ${function:Invoke-MachineRetrofitOpenProjectSettingsJson}
    Register-ModuleAction -ModuleId $Module.Id -Id 'machine_retrofit.project-settings.switch-mode' -Handler ${function:Invoke-MachineRetrofitSwitchMode}
}
