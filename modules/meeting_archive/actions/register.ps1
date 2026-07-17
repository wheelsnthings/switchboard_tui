function Register-ModuleActionsForCurrentModule {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Module
    )

    . (Join-Path $Module.ActionsRoot 'helpers.ps1')
    . (Join-Path $Module.ActionsRoot 'process-inbox.ps1')
    . (Join-Path $Module.ActionsRoot 'transcribe-local.ps1')
    . (Join-Path $Module.ActionsRoot 'run-ai.ps1')
    . (Join-Path $Module.ActionsRoot 'refresh-index.ps1')
    . (Join-Path $Module.ActionsRoot 'open-browser.ps1')

    Register-ModuleAction -ModuleId $Module.Id -Id 'meeting_archive.process-inbox' -Handler ${function:Invoke-MeetingArchiveProcessInbox}
    Register-ModuleAction -ModuleId $Module.Id -Id 'meeting_archive.transcribe-local' -Handler ${function:Invoke-MeetingArchiveTranscribeLocal}
    Register-ModuleAction -ModuleId $Module.Id -Id 'meeting_archive.run-ai' -Handler ${function:Invoke-MeetingArchiveRunAi}
    Register-ModuleAction -ModuleId $Module.Id -Id 'meeting_archive.refresh-index' -Handler ${function:Invoke-MeetingArchiveRefreshIndex}
    Register-ModuleAction -ModuleId $Module.Id -Id 'meeting_archive.open-browser' -Handler ${function:Invoke-MeetingArchiveOpenBrowser}
}