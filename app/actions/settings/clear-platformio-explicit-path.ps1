function Invoke-SettingsClearPlatformIoExplicitPath {
    param($Context)

    $module = Get-ModuleInfo -ModuleId 'esp32'
    . (Join-Path $module.ActionsRoot 'settings-helpers.ps1')

    $settings = Get-Esp32ModuleSettingsData
    $settings.platformIoExePath = ''
    Save-Esp32ModuleSettingsData -Settings $settings
    Replace-CurrentMenu -Menu (New-DependencyDetailsMenu -DependencyId 'platformio')
}
