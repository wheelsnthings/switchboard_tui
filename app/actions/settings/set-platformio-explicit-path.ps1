function Invoke-SettingsSetPlatformIoExplicitPath {
    param($Context)

    $module = Get-ModuleInfo -ModuleId 'esp32'
    . (Join-Path $module.ActionsRoot 'settings-helpers.ps1')

    $settings = Get-Esp32ModuleSettingsData
    $result = Read-Esp32OptionalStringSetting -Title 'PlatformIO Dependency' -Prompt 'Explicit PlatformIO executable path' -CurrentValue ([string]$settings.platformIoExePath)
    if ($result.Cancelled) {
        return
    }

    $candidate = [string]$result.Value
    if (-not [string]::IsNullOrWhiteSpace($candidate) -and -not (Test-Path -LiteralPath $candidate -PathType Leaf)) {
        Show-Message -Message ("That PlatformIO executable path was not found.`n`nPath: {0}" -f $candidate)
        return
    }

    $settings.platformIoExePath = $candidate
    Save-Esp32ModuleSettingsData -Settings $settings
    Replace-CurrentMenu -Menu (New-DependencyDetailsMenu -DependencyId 'platformio')
}
