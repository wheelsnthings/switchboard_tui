function Invoke-MeetingArchiveRefreshIndex {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'meeting_archive').ActionsRoot 'helpers.ps1')
    Ensure-MeetingArchiveCoreFiles
    $workspaceRoot = Get-MeetingArchiveRoot
    $scriptPath = Get-MeetingArchivePath -RelativePath '04_system\tools\refresh_meeting_index.py'
    if (-not (Test-Path -LiteralPath $scriptPath -PathType Leaf)) {
        Show-Message -Message "Meeting index script not found: $scriptPath"
        return
    }

    $escapedWorkspaceRoot = $workspaceRoot.Replace("'", "''")
    $startupCommand = "& { " +
        "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; Clear-Host; " +
        "Set-Location -LiteralPath '$escapedWorkspaceRoot'; " +
        "Write-Host 'Refresh Meeting Index'; Write-Host ''; " +
        "python .\04_system\tools\refresh_meeting_index.py --workspace .; " +
        "Write-Host ''; Write-Host 'Press Enter to close.'; Read-Host | Out-Null }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'Refresh Meeting Index' -Prompt 'Choose where to open the index terminal:'
    if (-not $opened) { Show-Message -Message "The index terminal could not be opened for $workspaceRoot" }
}