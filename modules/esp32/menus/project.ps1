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
        (New-MenuItem -Label 'Run AI' -ActionId 'esp32.run-ai' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Launches your configured AI tool in this ESP32 firmware project and tells it to read AGENTS.md before working.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Firmware')
        (New-MenuItem -Label 'Upload via PlatformIO' -ActionId 'esp32.upload' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Opens an upload terminal for this PlatformIO project using the configured board, environment, and port settings.' })
        (New-MenuItem -Label 'Open Serial Monitor' -ActionId 'esp32.serial-monitor' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Opens a serial monitor terminal for this project using the configured baud rate and selected device port.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Mode')
        (New-MenuItem -Label ("{0} Basic Mode" -f $basicIndicator) -ActionId 'esp32.set-basic-mode' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Basic mode is for direct work in this firmware project with one AI agent and the normal AGENTS.md file.' })
        (New-MenuItem -Label ("{0} Orchestrator Mode" -f $orchestratorIndicator) -ActionId 'esp32.set-orchestrator-mode' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Orchestrator mode swaps in orchestrator instructions and helper files so an AI can route or coordinate firmware work instead of acting alone.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Settings')
        (New-MenuItem -Label 'Project Settings' -ActionId 'esp32.project-settings' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Opens project-specific ESP32 settings such as board, environment, upload port, baud rate, and mode.' })
        (New-MenuItem -Label 'Module Settings' -ActionId 'settings.open-module-settings' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Opens shared ESP32 module settings that affect defaults and tool resolution across ESP32 projects.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Project Tools')
        (New-MenuItem -Label 'Open Terminal' -ActionId 'project.open-terminal' -ActionContext @{ Path = $ProjectPath } -Metadata @{ InfoText = 'Opens a terminal already rooted in this firmware project folder.' })
        (New-MenuItem -Label 'Browse Files' -ActionId 'project.browse' -ActionContext @{ Path = $ProjectPath } -Metadata @{ InfoText = 'Opens the built-in file browser for this project.' })
        (New-MenuItem -Label 'Open In Explorer' -ActionId 'project.reveal-in-explorer' -ActionContext @{ Path = $ProjectPath } -Metadata @{ InfoText = 'Opens this firmware project in Windows Explorer.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Project Info')
        (New-MenuItem -Label ("Project Source: {0}" -f $importedLabel) -ItemType 'separator' -Metadata @{ InfoText = 'Shows whether this ESP32 project is managed inside the normal Switchboard projects root or imported from another location.' })
        (New-MenuItem -Label ("Active Mode: {0}" -f $mode) -ItemType 'separator' -Metadata @{ InfoText = 'Shows which AGENTS.md mode is currently active for this ESP32 project.' })
        (New-MenuItem -Label ("Active Environment: {0}" -f $environmentSummary) -ItemType 'separator' -Metadata @{ InfoText = 'Shows the currently effective PlatformIO environment for this project.' })
    )

    return @{
        Title = "$projectName (ESP32)"
        Items = $items
        Path = $ProjectPath
    }
}
