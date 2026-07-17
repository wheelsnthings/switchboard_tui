function Invoke-MaintenanceKnowledgeSyncFloorLog {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'maintenance_knowledge').ActionsRoot 'helpers.ps1')
    Ensure-MaintenanceKnowledgeCoreFiles

    $moduleSettings = Get-MaintenanceKnowledgeModuleSettingsData
    $syncBatchPath = [string]$moduleSettings.floorLogSyncScriptPath
    if ([string]::IsNullOrWhiteSpace($syncBatchPath)) {
        Show-Message -Message "Mill Floor Log sync script is not configured.`n`nSet floorLogSyncScriptPath in the Maintenance Knowledge module settings JSON."
        return
    }

    if (-not (Test-Path -LiteralPath $syncBatchPath -PathType Leaf)) {
        Show-Message -Message "Mill Floor Log sync script not found: $syncBatchPath"
        return
    }

    $syncProjectRoot = Split-Path -Parent (Split-Path -Parent $syncBatchPath)
    $escapedProjectRoot = $syncProjectRoot.Replace("'", "''")
    $escapedSyncBatchPath = $syncBatchPath.Replace("'", "''")

    $startupCommand = "& { " +
        "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; " +
        '$host.UI.RawUI.ForegroundColor = ''Green''; ' +
        '$host.UI.RawUI.BackgroundColor = ''Black''; ' +
        "[Console]::ForegroundColor = [System.ConsoleColor]::Green; " +
        "[Console]::BackgroundColor = [System.ConsoleColor]::Black; " +
        "Clear-Host; " +
        "Set-Location -LiteralPath '$escapedProjectRoot'; " +
        "Write-Host 'Sync Mill Floor Log to FixFind'; Write-Host 'Project: $escapedProjectRoot'; Write-Host ''; " +
        "& '$escapedSyncBatchPath'; " +
        "Write-Host ''; Write-Host 'Press Enter to close.'; Read-Host | Out-Null }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'Sync Floor Log' -Prompt 'Choose where to open the sync terminal:'
    if (-not $opened) {
        Show-Message -Message "The Mill Floor Log sync terminal could not be opened."
    }
    else {
        Set-TuiNotification -Message 'Mill Floor Log sync launched' -DurationMs 3000
    }
}
