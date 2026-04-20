function Invoke-MachineRetrofitProjectSettings {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-menu-actions.ps1')

    $projectPath = $Context.ProjectPath
    if ([string]::IsNullOrWhiteSpace($projectPath) -or -not (Test-Path -LiteralPath $projectPath -PathType Container)) {
        Show-Message -Message 'Machine Retrofit project settings could not be opened because the project path was missing.'
        return
    }

    Open-MachineRetrofitProjectSettingsMenu -ProjectPath $projectPath
}
