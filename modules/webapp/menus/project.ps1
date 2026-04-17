function New-WebAppProjectMenu {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Module,

        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    . (Join-Path $Module.ActionsRoot 'settings-helpers.ps1')

    $projectName     = Split-Path -Path $ProjectPath -Leaf
    $projectSettings = Get-WebAppProjectSettingsData -ProjectPath $ProjectPath
    $mode            = [string]$projectSettings.mode
    if ([string]::IsNullOrWhiteSpace($mode)) { $mode = 'basic' }

    $basicIndicator        = if ($mode -eq 'basic')        { [char]0x2588 } else { [char]0x2591 }
    $orchestratorIndicator = if ($mode -eq 'orchestrator') { [char]0x2588 } else { [char]0x2591 }

    $items = @(
        (New-SectionHeader -Label 'Actions')
        (New-MenuItem -Label 'Run AI'           -ActionId 'webapp.run-ai'  -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Launches your configured AI tool in this web app project and tells it to follow the project startup instructions in AGENTS.md.' })
        (New-MenuItem -Label 'Run Server'       -ActionId 'webapp.run-server' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Starts the configured static or local server workflow for this web app project.' })
        (New-MenuItem -Label 'Run Dev Workflow' -ActionId 'webapp.dev'     -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Runs the project’s main development workflow, typically the fastest way to start active web app work.' })
        (New-MenuItem -Label 'Run Tests'        -ActionId 'webapp.test'    -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Runs the configured test workflow for this web app project.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Mode')
        (New-MenuItem -Label ("{0} Normal Mode"       -f $basicIndicator)        -ActionId 'webapp.set-basic-mode'        -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Normal mode is for direct work inside the project with one AI agent and the standard AGENTS.md behavior.' })
        (New-MenuItem -Label ("{0} Orchestrator Mode" -f $orchestratorIndicator) -ActionId 'webapp.set-orchestrator-mode' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Orchestrator mode swaps in orchestration-focused instructions and helper files for delegated or coordinated web app workflows.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Settings')
        (New-MenuItem -Label 'Project Settings' -ActionId 'webapp.project-settings'      -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Opens project-specific web app settings for this project.' })
        (New-MenuItem -Label 'Module Settings'  -ActionId 'settings.open-module-settings' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Opens shared web app module settings that affect defaults across web app projects.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Project Tools')
        (New-MenuItem -Label 'Open Terminal'    -ActionId 'project.open-terminal'        -ActionContext @{ Path = $ProjectPath } -Metadata @{ InfoText = 'Opens a terminal already rooted in this web app project folder.' })
        (New-MenuItem -Label 'Browse Files'     -ActionId 'project.browse'               -ActionContext @{ Path = $ProjectPath } -Metadata @{ InfoText = 'Opens the built-in file browser for this project.' })
        (New-MenuItem -Label 'Open In Explorer' -ActionId 'project.reveal-in-explorer'   -ActionContext @{ Path = $ProjectPath } -Metadata @{ InfoText = 'Opens this web app project in Windows Explorer.' })
    )

    return @{
        Title = "$projectName (Web App)"
        Items = $items
        Path  = $ProjectPath
    }
}
