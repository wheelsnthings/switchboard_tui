function New-DependencyDetailsMenuDefinition {
    param(
        [Parameter(Mandatory)]
        [string]$DependencyId
    )

    $status = Get-DependencyStatus -DependencyId $DependencyId
    $resolutionSource = [string]$status.ResolutionSource
    if ([string]::IsNullOrWhiteSpace($resolutionSource)) {
        $resolutionSource = 'not-found'
    }

    $resolvedPath = [string]$status.ResolvedPath
    if ([string]::IsNullOrWhiteSpace($resolvedPath)) {
        $resolvedPath = '(not found)'
    }

    $notes = [string]$status.Notes
    if ([string]::IsNullOrWhiteSpace($notes)) {
        $notes = '(none)'
    }

    $items = @(
        (New-SectionHeader -Label 'Status')
        (New-MenuItem -Label ("Detected: {0}" -f ($(if ($status.Found) { 'yes' } else { 'no' }))) -ItemType 'separator')
        (New-MenuItem -Label ("Resolved Path: {0}" -f $resolvedPath) -ItemType 'separator')
        (New-MenuItem -Label ("Resolution Source: {0}" -f $resolutionSource) -ItemType 'separator')
        (New-MenuItem -Label ("Used By: {0}" -f [string]$status.UsageNote) -ItemType 'separator')
        (New-MenuItem -Label ("Notes: {0}" -f $notes) -ItemType 'separator')
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Actions')
        (New-MenuItem -Label 'Check Again' -ActionId 'settings.refresh-dependency-details' -ActionContext @{ DependencyId = $DependencyId })
    )

    if ($DependencyId -eq 'platformio') {
        $items += New-MenuItem -Label 'Set Explicit Path' -ActionId 'settings.set-platformio-explicit-path'

        if (-not [string]::IsNullOrWhiteSpace([string]$status.ExplicitPathValue)) {
            $items += New-MenuItem -Label 'Clear Explicit Path' -ActionId 'settings.clear-platformio-explicit-path'
        }

        $items += New-MenuItem -Label 'Open ESP32 Module Settings' -ActionId 'settings.open-module-settings' -ActionContext @{ ModuleId = 'esp32' }

        if (-not $status.Found) {
            $items += New-MenuItem -Label 'Install PlatformIO' -ActionId 'settings.install-platformio'
        }
    }
    elseif ($DependencyId -eq 'esp32-platform-support') {
        $items += New-MenuItem -Label 'Open ESP32 Module Settings' -ActionId 'settings.open-module-settings' -ActionContext @{ ModuleId = 'esp32' }

        if (-not $status.Found -and (Get-DependencyStatus -DependencyId 'platformio').Found) {
            $items += New-MenuItem -Label 'Install ESP32 Platform Support' -ActionId 'esp32.install-platform-support'
        }
    }
    elseif ($DependencyId -eq 'micro') {
        if (-not $status.Found -and (Get-DependencyInstallCapability -DependencyId 'micro')) {
            $items += New-MenuItem -Label 'Install micro' -ActionId 'settings.install-micro'
        }
    }
    elseif ($DependencyId -eq 'git') {
        if (-not $status.Found -and (Get-DependencyInstallCapability -DependencyId 'git')) {
            $items += New-MenuItem -Label 'Install Git' -ActionId 'settings.install-git'
        }
    }

    return @{
        Title = ("Dependency: {0}" -f $status.Label)
        Items = $items
        MenuType = 'DependencyDetailsMenu'
        MenuKey = ("dependency-details|{0}" -f $DependencyId)
    }
}
