function New-GeneralModuleSettingsMenuDefinition {
    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-helpers.ps1')

    $settings = Get-GeneralModuleSettingsData
    $aiToolValue = Format-GeneralSettingValue -Value $settings.aiTool -EmptyLabel 'codex'

    return @{
        Title = 'General Work Module Settings'
        MenuKey = 'general-module-settings'
        Items = @(
            (New-SectionHeader -Label 'AI')
            (New-MenuItem -Label ("AI Tool: {0}" -f $aiToolValue) -ActionId 'general.module-settings.set-ai-tool')
            (New-SeparatorItem)
            (New-SectionHeader -Label 'Support')
            (New-MenuItem -Label 'Dependencies' -ActionId 'settings.open-dependencies' -ActionContext @{ ModuleId = 'general' })
            (New-SeparatorItem)
            (New-SectionHeader -Label 'Advanced')
            (New-MenuItem -Label 'Open Raw JSON' -ActionId 'general.module-settings.open-json')
        )
        Path = (Get-ModuleSettingsPath -ModuleId 'general')
    }
}

function New-GeneralProjectSettingsMenuDefinition {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-helpers.ps1')

    $effective = Read-GeneralEffectiveSettings -ProjectPath $ProjectPath
    $projectName = Split-Path -Path $ProjectPath -Leaf
    $modeValue = Format-GeneralSettingValue -Value $effective.mode -EmptyLabel 'basic'

    return @{
        Title = ("General Work Project Settings: {0}" -f $projectName)
        MenuKey = ("general-project-settings|{0}" -f $ProjectPath.ToLowerInvariant())
        Items = @(
            (New-SectionHeader -Label 'Mode')
            (New-MenuItem -Label ("Active Mode: {0}" -f $modeValue) -ActionId 'general.project-settings.switch-mode' -ActionContext @{ ProjectPath = $ProjectPath })
            (New-SeparatorItem)
            (New-SectionHeader -Label 'Advanced')
            (New-MenuItem -Label 'Open Raw JSON' -ActionId 'general.project-settings.open-json' -ActionContext @{ ProjectPath = $ProjectPath })
        )
        Path = (Get-ProjectSettingsPath -ProjectPath $ProjectPath)
    }
}
