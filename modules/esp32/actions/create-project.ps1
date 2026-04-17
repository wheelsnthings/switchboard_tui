function Invoke-Esp32CreateProject {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')

    $agentsOrchestratorPath = Join-Path $Context.ProjectPath 'agents-orchestrator.md'
    if (Test-Path -LiteralPath $agentsOrchestratorPath -PathType Leaf) {
        Remove-Item -LiteralPath $agentsOrchestratorPath -Force
    }

    $orchestratorPath = Join-Path $Context.ProjectPath 'orchestrator'
    if (Test-Path -LiteralPath $orchestratorPath -PathType Container) {
        Remove-Item -LiteralPath $orchestratorPath -Recurse -Force
    }

    $readmePath = Join-Path $Context.ProjectPath 'README.md'
    if (-not (Test-Path -LiteralPath $readmePath -PathType Leaf)) {
        $content = @"
# $($Context.ProjectName)

ESP32 project created by the TUI platform.
"@
        Write-TextFileIfMissing -Path $readmePath -Value $content.TrimStart()
    }

    $moduleSettings = Get-Esp32ModuleSettingsData
    $projectSettings = Get-Esp32ProjectSettingsData -ProjectPath $Context.ProjectPath

    $projectSettings.mode = 'basic'

    if ([string]::IsNullOrWhiteSpace($projectSettings.board) -and -not [string]::IsNullOrWhiteSpace($moduleSettings.defaultBoard)) {
        $projectSettings.board = [string]$moduleSettings.defaultBoard
    }

    if ((-not $projectSettings.baud) -and $moduleSettings.defaultBaud) {
        $projectSettings.baud = [int]$moduleSettings.defaultBaud
    }

    if ([string]::IsNullOrWhiteSpace($projectSettings.environment) -and -not [string]::IsNullOrWhiteSpace($moduleSettings.defaultEnvironment)) {
        $projectSettings.environment = [string]$moduleSettings.defaultEnvironment
    }

    Save-Esp32ProjectSettingsData -ProjectPath $Context.ProjectPath -Settings $projectSettings
}
