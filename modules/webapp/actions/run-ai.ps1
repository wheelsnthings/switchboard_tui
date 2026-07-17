function Invoke-WebAppRunAi {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-helpers.ps1')

    $projectPath = $Context.ProjectPath
    $projectName = Split-Path -Path $projectPath -Leaf

    $moduleSettings = Get-WebAppModuleSettingsData
    $aiTool = [string]$moduleSettings.aiTool
    if ([string]::IsNullOrWhiteSpace($aiTool)) { $aiTool = 'codex' }

    $aiLaunchLine = switch ($aiTool.ToLowerInvariant()) {
        'codex'  { '& codex --dangerously-bypass-approvals-and-sandbox "Read AGENTS.md and follow its startup instructions."' }
        'claude' { '& claude --permission-mode dontAsk "Read AGENTS.md and follow its startup instructions."' }
        'gemini' { '& gemini --yolo "Read AGENTS.md and follow its startup instructions."' }
        default  { "& $aiTool `"Read AGENTS.md and follow its startup instructions.`"" }
    }

    $escapedProjectPath = $projectPath.Replace("'", "''")

    $startupCommand = "& { " +
        "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; " +
        '$host.UI.RawUI.ForegroundColor = ''Green''; ' +
        '$host.UI.RawUI.BackgroundColor = ''Black''; ' +
        "[Console]::ForegroundColor = [System.ConsoleColor]::Green; " +
        "[Console]::BackgroundColor = [System.ConsoleColor]::Black; " +
        "Clear-Host; " +
        "Set-Location -LiteralPath '$escapedProjectPath'; " +
        "Write-Host 'Run AI ($aiTool)'; Write-Host 'Project: $escapedProjectPath'; Write-Host ''; " +
        "$aiLaunchLine }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title "Run AI" -Prompt "Choose where to open the AI terminal:"
    if (-not $opened) {
        Show-Message -Message ("AI terminal could not be opened.`n`nProject: {0}" -f $projectPath)
    }
    else {
        Set-TuiNotification -Message ("$aiTool launched for $projectName") -DurationMs 3000
    }
}
