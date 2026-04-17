function Invoke-SettingsRefreshDependencyDetails {
    param($Context)

    $dependencyId = [string]$Context.DependencyId
    $moduleId = [string]$Context.ModuleId
    if ([string]::IsNullOrWhiteSpace($dependencyId)) {
        Show-Message -Message 'Dependency id was missing.'
        return
    }

    Replace-CurrentMenu -Menu (New-DependencyDetailsMenu -DependencyId $dependencyId -ModuleId $moduleId)
}
