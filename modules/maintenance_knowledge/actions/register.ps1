function Register-ModuleActionsForCurrentModule {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Module
    )

    . (Join-Path $Module.ActionsRoot 'helpers.ps1')
    . (Join-Path $Module.ActionsRoot 'run-ai.ps1')
    . (Join-Path $Module.ActionsRoot 'reindex.ps1')
    . (Join-Path $Module.ActionsRoot 'search.ps1')
    . (Join-Path $Module.ActionsRoot 'sync-floor-log.ps1')

    Register-ModuleAction -ModuleId $Module.Id -Id 'maintenance_knowledge.run-ai' -Handler ${function:Invoke-MaintenanceKnowledgeRunAi}
    Register-ModuleAction -ModuleId $Module.Id -Id 'maintenance_knowledge.reindex' -Handler ${function:Invoke-MaintenanceKnowledgeReindex}
    Register-ModuleAction -ModuleId $Module.Id -Id 'maintenance_knowledge.search' -Handler ${function:Invoke-MaintenanceKnowledgeSearch}
    Register-ModuleAction -ModuleId $Module.Id -Id 'maintenance_knowledge.sync-floor-log' -Handler ${function:Invoke-MaintenanceKnowledgeSyncFloorLog}
}
