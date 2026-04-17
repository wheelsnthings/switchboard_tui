function Invoke-GeneralProjectSettings {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-menu-actions.ps1')

    $projectPath = $Context.ProjectPath
    if ([string]::IsNullOrWhiteSpace($projectPath) -or -not (Test-Path -LiteralPath $projectPath -PathType Container)) {
        Show-Message -Message 'General Work project settings could not be opened because the project path was missing.'
        return
    }

    Open-GeneralProjectSettingsMenu -ProjectPath $projectPath
}
