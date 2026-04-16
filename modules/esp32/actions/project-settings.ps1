function Invoke-Esp32ProjectSettings {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')

    $projectPath = $Context.ProjectPath
    if ([string]::IsNullOrWhiteSpace($projectPath) -or -not (Test-Path -LiteralPath $projectPath -PathType Container)) {
        Show-Message -Message 'ESP32 project settings could not be opened because the project path was missing.'
        return
    }
    Open-Esp32ProjectSettingsMenu -ProjectPath $projectPath
}
