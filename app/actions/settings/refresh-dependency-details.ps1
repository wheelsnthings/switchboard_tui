function Invoke-SettingsRefreshDependencyDetails {
    param($Context)

    $dependencyId = [string]$Context.DependencyId
    if ([string]::IsNullOrWhiteSpace($dependencyId)) {
        Show-Message -Message 'Dependency id was missing.'
        return
    }

    Replace-CurrentMenu -Menu (New-DependencyDetailsMenu -DependencyId $dependencyId)
}
