function Invoke-MaintenanceKnowledgeSearch {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'maintenance_knowledge').ActionsRoot 'helpers.ps1')
    Ensure-MaintenanceKnowledgeCoreFiles

    $workspaceRoot = Get-MaintenanceKnowledgeWorkspaceRoot
    $searchPath = Get-MaintenanceKnowledgeZonePath -RelativePath '03_system\index\search_index.py'
    if (-not (Test-Path -LiteralPath $searchPath -PathType Leaf)) {
        Show-Message -Message "Search script not found: $searchPath"
        return
    }

    $query = (Prompt-ForInput -Title 'Search Knowledge Index' -Prompt 'Enter one or more search terms.').Trim()
    if ([string]::IsNullOrWhiteSpace($query)) {
        Show-Message -Message 'Search cancelled. Enter at least one search term.'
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
        "Write-Host 'Search Knowledge Index'; Write-Host 'Query: $query'; Write-Host ''; " +
        "python .\03_system\index\search_index.py $query --text; " +
        "Write-Host ''; Write-Host 'Press Enter to close.'; Read-Host | Out-Null }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'Search Knowledge Index' -Prompt 'Choose where to open the search terminal:'
    if (-not $opened) {
        Show-Message -Message "The search terminal could not be opened for $workspaceRoot"
    }
}
