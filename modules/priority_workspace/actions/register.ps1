function Register-ModuleActionsForCurrentModule {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Module
    )

    . (Join-Path $Module.ActionsRoot 'helpers.ps1')
    . (Join-Path $Module.ActionsRoot 'run-ai.ps1')
    . (Join-Path $Module.ActionsRoot 'process-inbox.ps1')
    . (Join-Path $Module.ActionsRoot 'transcribe-local.ps1')
    . (Join-Path $Module.ActionsRoot 'export-delegation.ps1')
    . (Join-Path $Module.ActionsRoot 'open-board.ps1')

    Register-ModuleAction -ModuleId $Module.Id -Id 'priority_workspace.run-ai' -Handler ${function:Invoke-PriorityWorkspaceRunAi}
    Register-ModuleAction -ModuleId $Module.Id -Id 'priority_workspace.process-inbox' -Handler ${function:Invoke-PriorityWorkspaceProcessInbox}
    Register-ModuleAction -ModuleId $Module.Id -Id 'priority_workspace.transcribe-local' -Handler ${function:Invoke-PriorityWorkspaceTranscribeLocal}
    Register-ModuleAction -ModuleId $Module.Id -Id 'priority_workspace.export-delegation' -Handler ${function:Invoke-PriorityWorkspaceExportDelegation}
    Register-ModuleAction -ModuleId $Module.Id -Id 'priority_workspace.open-board' -Handler ${function:Invoke-PriorityWorkspaceOpenBoard}
}