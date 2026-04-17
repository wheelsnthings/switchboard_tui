function Invoke-SettingsOpenDependencies {
    param($Context)

    $moduleId = [string]$Context.ModuleId
    Open-Menu -Menu (New-DependenciesMenu -ModuleId $moduleId)
}
