function Invoke-GeneralModuleSettings {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-menu-actions.ps1')
    Open-GeneralModuleSettingsMenu
}
