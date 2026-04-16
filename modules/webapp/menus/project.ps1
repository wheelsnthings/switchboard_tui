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
        (New-MenuItem -Label 'Run AI'           -ActionId 'webapp.run-ai'  -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath })
        (New-MenuItem -Label 'Run Server'       -ActionId 'webapp.run-server' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath })
        (New-MenuItem -Label 'Run Dev Workflow' -ActionId 'webapp.dev'     -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath })
        (New-MenuItem -Label 'Run Tests'        -ActionId 'webapp.test'    -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Mode')
        (New-MenuItem -Label ("{0} Normal Mode"       -f $basicIndicator)        -ActionId 'webapp.set-basic-mode'        -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath })
        (New-MenuItem -Label ("{0} Orchestrator Mode" -f $orchestratorIndicator) -ActionId 'webapp.set-orchestrator-mode' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Settings')
        (New-MenuItem -Label 'Project Settings' -ActionId 'webapp.project-settings'      -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath })
        (New-MenuItem -Label 'Module Settings'  -ActionId 'settings.open-module-settings' -ActionContext @{ ModuleId = $Module.Id })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Project Tools')
        (New-MenuItem -Label 'Open Terminal'    -ActionId 'project.open-terminal'        -ActionContext @{ Path = $ProjectPath })
        (New-MenuItem -Label 'Browse Files'     -ActionId 'project.browse'               -ActionContext @{ Path = $ProjectPath })
        (New-MenuItem -Label 'Open In Explorer' -ActionId 'project.reveal-in-explorer'   -ActionContext @{ Path = $ProjectPath })
    )

    return @{
        Title = "$projectName (Web App)"
        Items = $items
        Path  = $ProjectPath
    }
}
