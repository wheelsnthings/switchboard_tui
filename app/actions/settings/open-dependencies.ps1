function Invoke-SettingsOpenDependencies {
    param($Context)

    Open-Menu -Menu (New-DependenciesMenu)
}
