function New-WebAppModuleSettingsMenuDefinition {
    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-helpers.ps1')

    $settings = Get-WebAppModuleSettingsData

    $packageManagerValue = Format-WebAppSettingValue -Value $settings.packageManager -EmptyLabel '(not set)'
    $devCommandValue     = Format-WebAppSettingValue -Value $settings.devCommand     -EmptyLabel '(not set)'
    $aiToolValue         = Format-WebAppSettingValue -Value $settings.aiTool         -EmptyLabel 'codex'

    return @{
        Title   = 'Web App Module Settings'
        MenuKey = 'webapp-module-settings'
        Items   = @(
            (New-SectionHeader -Label 'AI')
            (New-MenuItem -Label ("AI Tool: {0}" -f $aiToolValue) -ActionId 'webapp.module-settings.set-ai-tool')
            (New-SeparatorItem)
            (New-SectionHeader -Label 'Support')
            (New-MenuItem -Label 'Dependencies' -ActionId 'settings.open-dependencies' -ActionContext @{ ModuleId = 'webapp' })
            (New-SeparatorItem)
            (New-SectionHeader -Label 'Defaults')
            (New-MenuItem -Label ("Package Manager: {0}" -f $packageManagerValue) -ActionId 'webapp.module-settings.set-package-manager')
            (New-MenuItem -Label ("Default Dev Command: {0}" -f $devCommandValue) -ActionId 'webapp.module-settings.set-dev-command')
            (New-SeparatorItem)
            (New-SectionHeader -Label 'Advanced')
            (New-MenuItem -Label 'Open Raw JSON' -ActionId 'webapp.module-settings.open-json')
        )
        Path = (Get-ModuleSettingsPath -ModuleId 'webapp')
    }
}

function New-WebAppProjectSettingsMenuDefinition {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-helpers.ps1')

    $effective       = Read-WebAppEffectiveSettings -ProjectPath $ProjectPath
    $projectSettings = $effective.project
    $projectName     = Split-Path -Path $ProjectPath -Leaf

    $devCommandValue   = Format-WebAppSettingValue -Value $projectSettings.devCommand   -EmptyLabel '(inherit module default)'
    $testCommandValue  = Format-WebAppSettingValue -Value $projectSettings.testCommand  -EmptyLabel '(not set)'
    $buildCommandValue = Format-WebAppSettingValue -Value $projectSettings.buildCommand -EmptyLabel '(not set)'
    $effectiveDevValue = Format-WebAppSettingValue -Value $effective.devCommand         -EmptyLabel '(not configured)'
    $modeValue         = Format-WebAppSettingValue -Value $effective.mode               -EmptyLabel 'basic'

    return @{
        Title   = ("Web App Project Settings: {0}" -f $projectName)
        MenuKey = ("webapp-project-settings|{0}" -f $ProjectPath.ToLowerInvariant())
        Items   = @(
            (New-SectionHeader -Label 'Commands')
            (New-MenuItem -Label ("Dev Command: {0}"   -f $devCommandValue)   -ActionId 'webapp.project-settings.set-dev-command'   -ActionContext @{ ProjectPath = $ProjectPath })
            (New-MenuItem -Label ("Test Command: {0}"  -f $testCommandValue)  -ActionId 'webapp.project-settings.set-test-command'  -ActionContext @{ ProjectPath = $ProjectPath })
            (New-MenuItem -Label ("Build Command: {0}" -f $buildCommandValue) -ActionId 'webapp.project-settings.set-build-command' -ActionContext @{ ProjectPath = $ProjectPath })
            (New-SeparatorItem)
            (New-SectionHeader -Label 'Effective Values')
            (New-MenuItem -Label ("Effective Dev Command: {0}" -f $effectiveDevValue) -ItemType 'separator')
            (New-SeparatorItem)
            (New-SectionHeader -Label 'Mode')
            (New-MenuItem -Label ("Active Mode: {0}" -f $modeValue) -ActionId 'webapp.project-settings.switch-mode' -ActionContext @{ ProjectPath = $ProjectPath })
            (New-SeparatorItem)
            (New-SectionHeader -Label 'Advanced')
            (New-MenuItem -Label 'Open Raw JSON' -ActionId 'webapp.project-settings.open-json' -ActionContext @{ ProjectPath = $ProjectPath })
        )
        Path = (Get-ProjectSettingsPath -ProjectPath $ProjectPath)
    }
}
