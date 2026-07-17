function Invoke-RemarkableSyncTestConnection {
    param([hashtable]$Context = @{})

    . (Join-Path (Split-Path -Parent $PSCommandPath) 'helpers.ps1')
    Ensure-RemarkableSyncCoreFiles
    $settings = Get-RemarkableSyncModuleSettingsData

    try {
        $response = Invoke-WebRequest -Uri ($settings.tabletBaseUrl + '/') -UseBasicParsing -Method Get -TimeoutSec $settings.timeoutSeconds
        Write-RemarkableSyncLog -Message ("Connection test succeeded: {0} returned HTTP {1}" -f $settings.tabletBaseUrl, $response.StatusCode)
        $script:AppState.Notification = "reMarkable reachable at $($settings.tabletBaseUrl)"
    }
    catch {
        Write-RemarkableSyncLog -Message ("Connection test failed: {0}" -f $_.Exception.Message)
        $script:AppState.Notification = "reMarkable connection failed: $($_.Exception.Message)"
    }

    $script:AppState.NotificationDirty = $true
}
