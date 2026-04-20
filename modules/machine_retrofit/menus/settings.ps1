function New-MachineRetrofitModuleSettingsMenuDefinition {
    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')

    $settings = Get-MachineRetrofitModuleSettingsData
    $aiToolValue = Format-MachineRetrofitSettingValue -Value $settings.aiTool -EmptyLabel 'codex'

    return @{
        Title = 'Machine Retrofit Module Settings'
        MenuKey = 'machine-retrofit-module-settings'
        Items = @(
            (New-SectionHeader -Label 'AI')
            (New-MenuItem -Label ("AI Tool: {0}" -f $aiToolValue) -ActionId 'machine_retrofit.module-settings.set-ai-tool')
            (New-SeparatorItem)
            (New-SectionHeader -Label 'Support')
            (New-MenuItem -Label 'Dependencies' -ActionId 'settings.open-dependencies' -ActionContext @{ ModuleId = 'machine_retrofit' })
            (New-SeparatorItem)
            (New-SectionHeader -Label 'Advanced')
            (New-MenuItem -Label 'Open Raw JSON' -ActionId 'machine_retrofit.module-settings.open-json')
        )
        Path = (Get-ModuleSettingsPath -ModuleId 'machine_retrofit')
    }
}

function New-MachineRetrofitProjectSettingsMenuDefinition {
    param([Parameter(Mandatory)][string]$ProjectPath)

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')

    $effective = Read-MachineRetrofitEffectiveSettings -ProjectPath $ProjectPath
    $projectName = Split-Path -Path $ProjectPath -Leaf
    $modeValue = Format-MachineRetrofitSettingValue -Value $effective.mode -EmptyLabel 'basic'

    return @{
        Title = ("Machine Retrofit Project Settings: {0}" -f $projectName)
        MenuKey = ("machine-retrofit-project-settings|{0}" -f $ProjectPath.ToLowerInvariant())
        Items = @(
            (New-SectionHeader -Label 'Mode')
            (New-MenuItem -Label ("Active Mode: {0}" -f $modeValue) -ActionId 'machine_retrofit.project-settings.switch-mode' -ActionContext @{ ProjectPath = $ProjectPath })
            (New-SeparatorItem)
            (New-SectionHeader -Label 'Advanced')
            (New-MenuItem -Label 'Open Raw JSON' -ActionId 'machine_retrofit.project-settings.open-json' -ActionContext @{ ProjectPath = $ProjectPath })
        )
        Path = (Get-ProjectSettingsPath -ProjectPath $ProjectPath)
    }
}
