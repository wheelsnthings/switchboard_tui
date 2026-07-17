function Register-ModuleActionsForCurrentModule {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Module
    )

    . (Join-Path $Module.ActionsRoot 'helpers.ps1')
    . (Join-Path $Module.ActionsRoot 'sync-from-tablet.ps1')
    . (Join-Path $Module.ActionsRoot 'test-connection.ps1')
    . (Join-Path $Module.ActionsRoot 'transcribe-with-codex.ps1')
    . (Join-Path $Module.ActionsRoot 'sync-and-transcribe.ps1')
    . (Join-Path $Module.ActionsRoot 'ask-codex.ps1')

    Register-ModuleAction -ModuleId $Module.Id -Id 'remarkable_sync.sync-from-tablet' -Handler ${function:Invoke-RemarkableSyncFromTablet}
    Register-ModuleAction -ModuleId $Module.Id -Id 'remarkable_sync.test-connection' -Handler ${function:Invoke-RemarkableSyncTestConnection}
    Register-ModuleAction -ModuleId $Module.Id -Id 'remarkable_sync.transcribe-with-codex' -Handler ${function:Invoke-RemarkableSyncTranscribeWithCodex}
    Register-ModuleAction -ModuleId $Module.Id -Id 'remarkable_sync.sync-and-transcribe' -Handler ${function:Invoke-RemarkableSyncAndTranscribe}
    Register-ModuleAction -ModuleId $Module.Id -Id 'remarkable_sync.ask-codex' -Handler ${function:Invoke-RemarkableSyncAskCodex}
}