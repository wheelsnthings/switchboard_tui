function Invoke-WebAppProjectSettings {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-menu-actions.ps1')
    Open-WebAppProjectSettingsMenu -ProjectPath $Context.ProjectPath
}
