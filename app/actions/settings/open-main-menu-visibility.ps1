function Invoke-SettingsOpenMainMenuVisibility {
    param($Context)

    Open-Menu -Menu (New-MainMenuVisibilityMenu)
}
