function New-DependencyDetailsMenuDefinition {
    param(
        [Parameter(Mandatory)]
        [string]$DependencyId,

        [string]$ModuleId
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
        (New-MenuItem -Label ("Detected: {0}" -f ($(if ($status.Found) { 'yes' } else { 'no' }))) -ItemType 'separator' -Metadata @{ InfoText = 'Shows whether Switchboard currently detects this dependency successfully.' })
        (New-MenuItem -Label ("Resolved Path: {0}" -f $resolvedPath) -ItemType 'separator' -Metadata @{ InfoText = 'Shows the actual executable or resolved location Switchboard found for this dependency.' })
        (New-MenuItem -Label ("Resolution Source: {0}" -f $resolutionSource) -ItemType 'separator' -Metadata @{ InfoText = 'Shows how the dependency was resolved, such as PATH lookup or explicit module setting.' })
        (New-MenuItem -Label ("Used By: {0}" -f [string]$status.UsageNote) -ItemType 'separator' -Metadata @{ InfoText = 'Explains which features or modules rely on this dependency.' })
        (New-MenuItem -Label ("Notes: {0}" -f $notes) -ItemType 'separator' -Metadata @{ InfoText = 'Additional notes about this dependency status.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Actions')
        (New-MenuItem -Label 'Check Again' -ActionId 'settings.refresh-dependency-details' -ActionContext @{ DependencyId = $DependencyId; ModuleId = $ModuleId } -Metadata @{ InfoText = 'Refreshes detection for this dependency and rebuilds the detail screen.' })
    )

    if ($DependencyId -eq 'platformio') {
        $items += New-MenuItem -Label 'Set Explicit Path' -ActionId 'settings.set-platformio-explicit-path' -Metadata @{ InfoText = 'Lets you manually point Switchboard at a specific PlatformIO executable when automatic detection is wrong or unavailable.' }

        if (-not [string]::IsNullOrWhiteSpace([string]$status.ExplicitPathValue)) {
            $items += New-MenuItem -Label 'Clear Explicit Path' -ActionId 'settings.clear-platformio-explicit-path' -Metadata @{ InfoText = 'Removes the explicit PlatformIO path override so detection falls back to normal resolution.' }
        }

        $items += New-MenuItem -Label 'Open ESP32 Module Settings' -ActionId 'settings.open-module-settings' -ActionContext @{ ModuleId = 'esp32' } -Metadata @{ InfoText = 'Opens the ESP32 module settings screen where PlatformIO-related defaults and paths can also be configured.' }

        if (-not $status.Found) {
            $items += New-MenuItem -Label 'Install PlatformIO' -ActionId 'settings.install-platformio' -Metadata @{ InfoText = 'Starts the guided install flow for PlatformIO.' }
        }
    }
    elseif ($DependencyId -eq 'esp32-platform-support') {
        $items += New-MenuItem -Label 'Open ESP32 Module Settings' -ActionId 'settings.open-module-settings' -ActionContext @{ ModuleId = 'esp32' } -Metadata @{ InfoText = 'Opens the ESP32 module settings screen related to PlatformIO support and defaults.' }

        if (-not $status.Found -and (Get-DependencyStatus -DependencyId 'platformio').Found) {
            $items += New-MenuItem -Label 'Install ESP32 Platform Support' -ActionId 'esp32.install-platform-support' -Metadata @{ InfoText = 'Installs the PlatformIO ESP32 platform support package.' }
        }
    }
    elseif ($DependencyId -eq 'micro') {
        if (-not $status.Found -and (Get-DependencyInstallCapability -DependencyId 'micro')) {
            $items += New-MenuItem -Label 'Install micro' -ActionId 'settings.install-micro' -Metadata @{ InfoText = 'Starts the install flow for the micro terminal editor used by Switchboard for in-terminal file editing.' }
        }
    }
    elseif ($DependencyId -eq 'git') {
        if (-not $status.Found -and (Get-DependencyInstallCapability -DependencyId 'git')) {
            $items += New-MenuItem -Label 'Install Git' -ActionId 'settings.install-git' -Metadata @{ InfoText = 'Starts the install flow for Git.' }
        }
    }

    return @{
        Title = ("Dependency: {0}" -f $status.Label)
        Items = $items
        MenuType = 'DependencyDetailsMenu'
        MenuKey = ("dependency-details|{0}|{1}" -f $(if ([string]::IsNullOrWhiteSpace($ModuleId)) { 'global' } else { $ModuleId }), $DependencyId)
    }
}
