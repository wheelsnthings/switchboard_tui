function Invoke-MaintenanceKnowledgeRunAi {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'maintenance_knowledge').ActionsRoot 'helpers.ps1')
    Ensure-MaintenanceKnowledgeCoreFiles

    $workspaceRoot = Get-MaintenanceKnowledgeWorkspaceRoot
    if (-not (Test-Path -LiteralPath $workspaceRoot -PathType Container)) {
        Show-Message -Message "Workspace not found: $workspaceRoot"
        return
    }

    $moduleSettings = Get-MaintenanceKnowledgeModuleSettingsData
    $aiTool = [string]$moduleSettings.aiTool
    if ([string]::IsNullOrWhiteSpace($aiTool)) { $aiTool = 'codex' }

    $startupText = 'Read START_HERE.md, then read 03_system\instructions\DIRECTORY_RULES.md and 03_system\instructions\AI_OPERATOR_GUIDE.md. Check 04_inbox\to_classify\mill-floor-log-imports for pending Mill Floor Log imports and report any matched or unmatched imports before asking what the user wants to do next. Use the templates in 03_system\templates for any new profile or log.'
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
        "Write-Host 'Run AI ($aiTool)'; Write-Host 'Workspace: $escapedWorkspaceRoot'; Write-Host 'Workspace Type: Maintenance Knowledge'; Write-Host ''; " +
        "$aiLaunchLine }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'Run AI' -Prompt 'Choose where to open the AI terminal:'
    if (-not $opened) {
        Show-Message -Message ("AI terminal could not be opened.`n`nWorkspace: {0}" -f $workspaceRoot)
    }
    else {
        Set-TuiNotification -Message ("$aiTool launched for Maintenance Knowledge") -DurationMs 3000
    }
}
