function New-Esp32ModuleSettingsMenuDefinition {
    $settings = Get-Esp32ModuleSettingsData
    $resolvedPlatformIoCommand = Get-Esp32PlatformIoCommand
    $aiToolValue = Format-Esp32SettingValue -Value $settings.aiTool -EmptyLabel 'codex'
    $platformIoPathValue = ''
    if (-not [string]::IsNullOrWhiteSpace($settings.platformIoExePath)) {
        $platformIoPathValue = [string]$settings.platformIoExePath
    }
    elseif (-not [string]::IsNullOrWhiteSpace($resolvedPlatformIoCommand)) {
        $platformIoPathValue = ("(auto) {0}" -f $resolvedPlatformIoCommand)
    }
    else {
        $platformIoPathValue = '(auto/PATH not found)'
    }
    $boardValue = Format-Esp32SettingValue -Value $settings.defaultBoard -EmptyLabel '(not set)'
    $baudValue = [string]([int]$settings.defaultBaud)
    $environmentValue = Format-Esp32SettingValue -Value $settings.defaultEnvironment -EmptyLabel '(auto/infer)'
    $portValue = Format-Esp32SettingValue -Value $settings.defaultPort -EmptyLabel '(not set)'

    return @{
        Title = 'ESP32 Module Settings'
        MenuKey = 'esp32-module-settings'
        Items = @(
            (New-SectionHeader -Label 'AI')
            (New-MenuItem -Label ("AI Tool: {0}" -f $aiToolValue) -ActionId 'esp32.module-settings.set-ai-tool')
            (New-SeparatorItem)
            (New-SectionHeader -Label 'Tooling')
            (New-MenuItem -Label ("PlatformIO Executable: {0}" -f $platformIoPathValue) -ActionId 'esp32.module-settings.set-pio-exe-path')
            (New-MenuItem -Label 'Dependencies' -ActionId 'settings.open-dependencies' -ActionContext @{ ModuleId = 'esp32' })
            (New-SeparatorItem)
            (New-SectionHeader -Label 'ESP32 Defaults')
            (New-MenuItem -Label ("Default Board: {0}" -f $boardValue) -ActionId 'esp32.module-settings.set-default-board')
            (New-MenuItem -Label ("Default Port: {0}" -f $portValue) -ActionId 'esp32.module-settings.set-default-port')
            (New-MenuItem -Label ("Default Baud: {0}" -f $baudValue) -ActionId 'esp32.module-settings.set-default-baud')
            (New-MenuItem -Label ("Default Environment: {0}" -f $environmentValue) -ActionId 'esp32.module-settings.set-default-environment')
            (New-SeparatorItem)
            (New-SectionHeader -Label 'Advanced')
            (New-MenuItem -Label 'Open Raw JSON' -ActionId 'esp32.module-settings.open-json')
        )
        Path = (Get-ModuleSettingsPath -ModuleId 'esp32')
    }
}

function New-Esp32ProjectSettingsMenuDefinition {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    $effective = Read-Esp32EffectiveSettings -ProjectPath $ProjectPath
    $projectSettings = $effective.project
    $modeValue = Format-Esp32SettingValue -Value $effective.mode -EmptyLabel 'basic'

    $projectBoard = Format-Esp32SettingValue -Value $projectSettings.board -EmptyLabel '(inherit module default)'
    $projectPort = Format-Esp32SettingValue -Value $projectSettings.port -EmptyLabel '(prompt/tool default)'
    $projectBaud = [string]([int]$projectSettings.baud)
    $projectEnvironment = Format-Esp32SettingValue -Value $projectSettings.environment -EmptyLabel '(inherit or infer)'
    $effectiveBoard = Format-Esp32SettingValue -Value $effective.board -EmptyLabel '(not set)'
    $effectiveEnvironment = Format-Esp32SettingValue -Value $effective.environment -EmptyLabel '(not set)'
    $availableEnvironments = if ($effective.availableEnvironments.Count -gt 0) { $effective.availableEnvironments -join ', ' } else { '(none detected)' }

    return @{
        Title = ("ESP32 Project Settings: {0}" -f (Split-Path -Path $ProjectPath -Leaf))
        MenuKey = ("esp32-project-settings|{0}" -f $ProjectPath.ToLowerInvariant())
        Items = @(
            (New-SectionHeader -Label 'Project Overrides')
            (New-MenuItem -Label ("Board Override: {0}" -f $projectBoard) -ActionId 'esp32.project-settings.set-board' -ActionContext @{ ProjectPath = $ProjectPath })
            (New-MenuItem -Label ("Port Override: {0}" -f $projectPort) -ActionId 'esp32.project-settings.set-port' -ActionContext @{ ProjectPath = $ProjectPath })
            (New-MenuItem -Label ("Baud Override: {0}" -f $projectBaud) -ActionId 'esp32.project-settings.set-baud' -ActionContext @{ ProjectPath = $ProjectPath })
            (New-MenuItem -Label ("Environment Override: {0}" -f $projectEnvironment) -ActionId 'esp32.project-settings.set-environment' -ActionContext @{ ProjectPath = $ProjectPath })
            (New-SeparatorItem)
            (New-SectionHeader -Label 'Effective Values')
            (New-MenuItem -Label ("Effective Board: {0}" -f $effectiveBoard) -ItemType 'separator')
            (New-MenuItem -Label ("Effective Port: {0}" -f (Format-Esp32SettingValue -Value $effective.port -EmptyLabel '(not set)')) -ItemType 'separator')
            (New-MenuItem -Label ("Effective Baud: {0}" -f ([string]([int]$effective.baud))) -ItemType 'separator')
            (New-MenuItem -Label ("Effective Environment: {0}" -f $effectiveEnvironment) -ItemType 'separator')
            (New-MenuItem -Label ("Detected Environments: {0}" -f $availableEnvironments) -ItemType 'separator')
            (New-SeparatorItem)
            (New-SectionHeader -Label 'Mode')
            (New-MenuItem -Label ("Active Mode: {0}" -f $modeValue) -ActionId 'esp32.project-settings.switch-mode' -ActionContext @{ ProjectPath = $ProjectPath })
            (New-SeparatorItem)
            (New-SectionHeader -Label 'Advanced')
            (New-MenuItem -Label 'Open Raw JSON' -ActionId 'esp32.project-settings.open-json' -ActionContext @{ ProjectPath = $ProjectPath })
        )
        Path = (Get-ProjectSettingsPath -ProjectPath $ProjectPath)
    }
}
