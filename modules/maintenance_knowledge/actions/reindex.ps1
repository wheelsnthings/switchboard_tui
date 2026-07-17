function Invoke-MaintenanceKnowledgeReindex {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'maintenance_knowledge').ActionsRoot 'helpers.ps1')
    Ensure-MaintenanceKnowledgeCoreFiles

    $workspaceRoot = Get-MaintenanceKnowledgeWorkspaceRoot
    $reindexPath = Get-MaintenanceKnowledgeZonePath -RelativePath '03_system\index\reindex.ps1'
    if (-not (Test-Path -LiteralPath $reindexPath -PathType Leaf)) {
        Show-Message -Message "Reindex script not found: $reindexPath"
        return
    }

    $escapedWorkspaceRoot = $workspaceRoot.Replace("'", "''")
    $startupCommand = "& { " +
        "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; " +
        '$host.UI.RawUI.ForegroundColor = ''Green''; ' +
        '$host.UI.RawUI.BackgroundColor = ''Black''; ' +
        "[Console]::ForegroundColor = [System.ConsoleColor]::Green; " +
        "[Console]::BackgroundColor = [System.ConsoleColor]::Black; " +
        "Clear-Host; " +
        "Set-Location -LiteralPath '$escapedWorkspaceRoot'; " +
        "Write-Host 'Reindex Maintenance Knowledge'; Write-Host ''; " +
        "& powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File '.\03_system\index\reindex.ps1'; " +
        "Write-Host ''; Write-Host 'Press Enter to close.'; Read-Host | Out-Null }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'Reindex Knowledge' -Prompt 'Choose where to open the reindex terminal:'
    if (-not $opened) {
        Show-Message -Message "The reindex terminal could not be opened for $workspaceRoot"
    }
}
