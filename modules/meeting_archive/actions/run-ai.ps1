function Invoke-MeetingArchiveRunAi {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'meeting_archive').ActionsRoot 'helpers.ps1')
    Ensure-MeetingArchiveCoreFiles
    $workspaceRoot = Get-MeetingArchiveRoot
    $settings = Get-MeetingArchiveModuleSettingsData
    $aiTool = [string]$settings.aiTool
    if ([string]::IsNullOrWhiteSpace($aiTool)) { $aiTool = 'codex' }

    $startupText = 'Read START_HERE.md and 04_system\instructions\AI_OPERATOR_GUIDE.md. Inspect 01_meetings for meetings with transcripts but missing summary.md. For each meeting, create summary.md with date, source materials, major topics, decisions, action mentions if any, open questions, and a concise searchable narrative. Also create topics.json with topic keywords. Do not create priority tasks; this module is for searchable meeting memory.'
    $aiLaunchLine = switch ($aiTool.ToLowerInvariant()) {
        'codex'  { "& codex --dangerously-bypass-approvals-and-sandbox `"$startupText`"" }
        'claude' { "& claude --permission-mode dontAsk `"$startupText`"" }
        'gemini' { "& gemini --yolo `"$startupText`"" }
        default  { "& $aiTool `"$startupText`"" }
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
        "Write-Host 'Run AI Summary ($aiTool)'; Write-Host 'Workspace: $escapedWorkspaceRoot'; Write-Host 'Workspace Type: Meeting Archive'; Write-Host ''; " +
        "$aiLaunchLine }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'Run AI Summary' -Prompt 'Choose where to open the AI terminal:'
    if (-not $opened) { Show-Message -Message "AI terminal could not be opened.`n`nWorkspace: $workspaceRoot" }
    else { Set-TuiNotification -Message ("$aiTool launched for Meeting Archive") -DurationMs 3000 }
}