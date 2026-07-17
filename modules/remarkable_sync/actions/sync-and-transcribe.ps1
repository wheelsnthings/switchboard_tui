function Invoke-RemarkableSyncAndTranscribe {
    param([hashtable]$Context = @{})

    . (Join-Path (Split-Path -Parent $PSCommandPath) 'helpers.ps1')
    . (Join-Path (Split-Path -Parent $PSCommandPath) 'sync-from-tablet.ps1')
    . (Join-Path (Split-Path -Parent $PSCommandPath) 'transcribe-with-codex.ps1')

    Ensure-RemarkableSyncCoreFiles
    Write-RemarkableSyncLog -Message 'Starting combined sync and Codex transcription workflow.'

    Invoke-RemarkableSyncFromTablet -Context $Context

    $syncMessage = [string]$script:AppState.Notification
    if ($syncMessage -like 'reMarkable sync failed:*') {
        Write-RemarkableSyncLog -Message 'Combined workflow stopped because sync failed.'
        return
    }

    Invoke-RemarkableSyncTranscribeWithCodex -Context $Context
}