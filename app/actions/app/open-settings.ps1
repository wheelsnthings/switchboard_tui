function Invoke-AppOpenSettings {
    param($Context)

    Open-Menu -Menu (Get-GlobalSettingsMenu)
}
