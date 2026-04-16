function Invoke-SettingsOpenDependencyDetails {
    param($Context)

    $dependencyId = [string]$Context.DependencyId
    if ([string]::IsNullOrWhiteSpace($dependencyId)) {
        Show-Message -Message 'Dependency id was missing.'
        return
    }

    Open-Menu -Menu (New-DependencyDetailsMenu -DependencyId $dependencyId)
}
