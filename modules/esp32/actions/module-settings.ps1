function Invoke-Esp32ModuleSettings {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')
    Open-Esp32ModuleSettingsMenu
}
