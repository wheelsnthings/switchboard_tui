function New-Esp32ProjectMenu {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Module,

        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    . (Join-Path $Module.ActionsRoot 'settings-helpers.ps1')

    $projectName = Split-Path -Path $ProjectPath -Leaf
    $effective = $null
    $environmentSummary = '(unavailable)'
    $importedLabel = 'Managed'
    $mode = 'basic'

    if (Test-Esp32PlatformIoProject -ProjectPath $ProjectPath) {
        $effective = Read-Esp32EffectiveSettings -ProjectPath $ProjectPath
        $environmentSummary = Format-Esp32SettingValue -Value $effective.environment -EmptyLabel '(not set)'
        $mode = [string]$effective.mode
        if ([string]::IsNullOrWhiteSpace($mode)) {
            $mode = 'basic'
        }
    }

    $basicIndicator = if ($mode -eq 'basic') { [char]0x2588 } else { [char]0x2591 }
    $orchestratorIndicator = if ($mode -eq 'orchestrator') { [char]0x2588 } else { [char]0x2591 }

    $normalizedProjectPath = Normalize-DirectoryPath -Path $ProjectPath
    $normalizedProjectsRoot = Normalize-DirectoryPath -Path $Module.ProjectsRoot
    if (-not $normalizedProjectPath.StartsWith($normalizedProjectsRoot)) {
        $importedLabel = 'Imported'
    }

    $items = @(
        (New-SectionHeader -Label 'AI')
        (New-MenuItem -Label 'Run AI' -ActionId 'esp32.run-ai' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Firmware')
        (New-MenuItem -Label 'Upload via PlatformIO' -ActionId 'esp32.upload' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath })
        (New-MenuItem -Label 'Open Serial Monitor' -ActionId 'esp32.serial-monitor' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Mode')
        (New-MenuItem -Label ("{0} Basic Mode" -f $basicIndicator) -ActionId 'esp32.set-basic-mode' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath })
        (New-MenuItem -Label ("{0} Orchestrator Mode" -f $orchestratorIndicator) -ActionId 'esp32.set-orchestrator-mode' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Settings')
        (New-MenuItem -Label 'Project Settings' -ActionId 'esp32.project-settings' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath })
        (New-MenuItem -Label 'Module Settings' -ActionId 'settings.open-module-settings' -ActionContext @{ ModuleId = $Module.Id })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Project Tools')
        (New-MenuItem -Label 'Open Terminal' -ActionId 'project.open-terminal' -ActionContext @{ Path = $ProjectPath })
        (New-MenuItem -Label 'Browse Files' -ActionId 'project.browse' -ActionContext @{ Path = $ProjectPath })
        (New-MenuItem -Label 'Open In Explorer' -ActionId 'project.reveal-in-explorer' -ActionContext @{ Path = $ProjectPath })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Project Info')
        (New-MenuItem -Label ("Project Source: {0}" -f $importedLabel) -ItemType 'separator')
        (New-MenuItem -Label ("Active Mode: {0}" -f $mode) -ItemType 'separator')
        (New-MenuItem -Label ("Active Environment: {0}" -f $environmentSummary) -ItemType 'separator')
    )

    return @{
        Title = "$projectName (ESP32)"
        Items = $items
        Path = $ProjectPath
    }
}
