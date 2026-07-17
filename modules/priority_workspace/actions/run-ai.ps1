function Invoke-PriorityWorkspaceRunAi {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'priority_workspace').ActionsRoot 'helpers.ps1')

    Ensure-PriorityWorkspaceCoreFiles
    $workspaceRoot = Get-PriorityWorkspaceRoot
    if (-not (Test-Path -LiteralPath $workspaceRoot -PathType Container)) {
        Show-Message -Message "Workspace not found: $workspaceRoot"
        return
    }

    $moduleSettings = Get-PriorityWorkspaceModuleSettingsData
    $aiTool = [string]$moduleSettings.aiTool
    if ([string]::IsNullOrWhiteSpace($aiTool)) { $aiTool = 'codex' }

    $startupText = 'Read START_HERE.md, then read 04_system\instructions\AI_OPERATOR_GUIDE.md and 04_system\schemas\PRIORITY_SCHEMA.md. Inspect 00_inbox and 01_meetings. Files dumped directly in 00_inbox are unprocessed; .m4a means audio and .heic means whiteboard photo. Use existing transcripts first. Do not invent transcript text; if transcription or image reading needs an external tool, say exactly what is missing. Convert usable notes into meeting summaries, actions, decisions, and priority entries using 02_priorities\priorities.json as the source of truth.'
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
        "Write-Host 'Run AI ($aiTool)'; Write-Host 'Workspace: $escapedWorkspaceRoot'; Write-Host 'Workspace Type: Priority Workspace'; Write-Host ''; " +
        "$aiLaunchLine }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'Run AI' -Prompt 'Choose where to open the AI terminal:'
    if (-not $opened) {
        Show-Message -Message ("AI terminal could not be opened.`n`nWorkspace: {0}" -f $workspaceRoot)
    }
    else {
        Set-TuiNotification -Message ("$aiTool launched for Priority Workspace") -DurationMs 3000
    }
}
