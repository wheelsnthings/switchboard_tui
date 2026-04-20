function Invoke-MachineRetrofitModuleSettings {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-menu-actions.ps1')
    Open-MachineRetrofitModuleSettingsMenu
}
