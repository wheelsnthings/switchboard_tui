function New-MachineRetrofitProjectMenu {
    param(
        [Parameter(Mandatory)][hashtable]$Module,
        [Parameter(Mandatory)][string]$ProjectPath
    )

    . (Join-Path $Module.ActionsRoot 'settings-helpers.ps1')
    . (Join-Path $Module.MenusRoot 'how-to.ps1')

    $projectName = Split-Path -Path $ProjectPath -Leaf
    $projectSettings = Get-MachineRetrofitProjectSettingsData -ProjectPath $ProjectPath
    $mode = [string]$projectSettings.mode
    if ([string]::IsNullOrWhiteSpace($mode)) { $mode = 'basic' }

    $basicIndicator = if ($mode -eq 'basic') { [char]0x2588 } else { [char]0x2591 }
    $orchestratorIndicator = if ($mode -eq 'orchestrator') { [char]0x2588 } else { [char]0x2591 }

    $items = @(
        (New-SectionHeader -Label 'Start Here')
        (New-MenuItem -Label 'How To Use This Module' -SubMenu (New-MachineRetrofitHowToMenuDefinition -ProjectPath $ProjectPath) -Metadata @{ InfoText = 'Opens a read-only guide that explains the intended order of operations for this retrofit project.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Daily Workflow')
        (New-MenuItem -Label '1. Register Source' -ActionId 'machine_retrofit.register-source' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'First step for new material. Put the file in inbox/ first if needed, then use this to bring it into data/raw/ and record it in data/sources.json.' })
        (New-MenuItem -Label '2. Create Extraction Batch' -ActionId 'machine_retrofit.create-extraction-batch' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Use this after sources are registered when you want a structured extraction pass across one or more sources.' })
        (New-MenuItem -Label '3. Run AI' -ActionId 'machine_retrofit.run-ai' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Use this when you want the AI to work directly inside the retrofit project using the current AGENTS.md rules.' })
        (New-MenuItem -Label '4. Record Experiment' -ActionId 'machine_retrofit.record-experiment' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Use this after you test something on the real machine, controller, board, or software so the result becomes part of the project memory.' })
        (New-MenuItem -Label '5. Create Finding' -ActionId 'machine_retrofit.create-finding' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Use this when you now believe something is true enough to record as a validated conclusion backed by evidence.' })
        (New-MenuItem -Label '6. Build Reverse Engineering Context' -ActionId 'machine_retrofit.build-context' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Use this to gather a focused packet of sources, findings, hypotheses, and experiments for a subsystem or question before asking AI to reason about it.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Advanced Workflow')
        (New-MenuItem -Label 'Chunk Large Source' -ActionId 'machine_retrofit.chunk-large-source' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Use this after Register Source when a manual, dump, or report is too large to work with as one piece.' })
        (New-MenuItem -Label 'Curate Extracted Data' -ActionId 'machine_retrofit.curate-extracted-data' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Use this only after you already have extracted output worth promoting into the cleaner curated area.' })
        (New-MenuItem -Label 'Create Curated Note' -ActionId 'machine_retrofit.create-curated-note' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Use this to create a structured technical summary in data/curated/ so important knowledge is preserved as a first-class metadata-driven record.' })
        (New-MenuItem -Label 'Create Hypothesis' -ActionId 'machine_retrofit.create-hypothesis' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Use this for ideas that might be true but are not yet validated. It is meant for open models, contradictions, and next-test planning.' })
        (New-MenuItem -Label 'Validate Metadata' -ActionId 'machine_retrofit.validate-metadata' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Scans sources, records, and registry references for missing fields, unsupported values, and broken metadata links, then writes a report under output/validation/.' })
        (New-MenuItem -Label 'Find Duplicate Vocabulary' -ActionId 'machine_retrofit.find-duplicate-vocabulary' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Checks the metadata registries for duplicate ids or labels that normalize to the same value before they cause filtering drift.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Folders')
        (New-MenuItem -Label 'Open Inbox' -ActionId 'machine_retrofit.open-inbox' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Opens the inbox for new raw material that has not been formally registered yet.' })
        (New-MenuItem -Label 'Open Raw Data' -ActionId 'machine_retrofit.open-raw-data' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Opens data/raw/, where ingested manuals, captures, photos, dumps, and other original sources are stored.' })
        (New-MenuItem -Label 'Open Extracted Data' -ActionId 'machine_retrofit.open-extracted-data' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Opens data/extracted/, where intermediate extraction output and batch products should live.' })
        (New-MenuItem -Label 'Open Curated Data' -ActionId 'machine_retrofit.open-curated-data' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Opens data/curated/, the validated technical corpus intended for later reasoning and design work.' })
        (New-MenuItem -Label 'Open Architecture Notes' -ActionId 'machine_retrofit.open-architecture' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Opens system/architecture/ for evolving system-overview and subsystem architecture notes.' })
        (New-MenuItem -Label 'Open Interface Map' -ActionId 'machine_retrofit.open-interfaces' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Opens system/interfaces/ where interface mapping, pinouts, and protocol-facing records should be stored.' })
        (New-MenuItem -Label 'Open Replacement Design' -ActionId 'machine_retrofit.open-replacement-design' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Opens replacement/design/ for replacement architecture, constraints, and redesign notes.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Mode')
        (New-MenuItem -Label ("{0} Basic Mode" -f $basicIndicator) -ActionId 'machine_retrofit.set-basic-mode' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Basic mode is for directly working inside the retrofit project yourself with one AI agent.' })
        (New-MenuItem -Label ("{0} Orchestrator Mode" -f $orchestratorIndicator) -ActionId 'machine_retrofit.set-orchestrator-mode' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Orchestrator mode swaps in routing-focused startup rules so large extraction and multi-step evidence work can be coordinated more deliberately.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Settings')
        (New-MenuItem -Label 'Project Settings' -ActionId 'machine_retrofit.project-settings' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Opens the machine retrofit project settings menu.' })
        (New-MenuItem -Label 'Module Settings' -ActionId 'settings.open-module-settings' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Opens module-wide settings such as which AI command Run AI should launch.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Project Tools')
        (New-MenuItem -Label 'Open Terminal' -ActionId 'project.open-terminal' -ActionContext @{ Path = $ProjectPath } -Metadata @{ InfoText = 'Opens a terminal rooted in this project folder.' })
        (New-MenuItem -Label 'Browse Files' -ActionId 'project.browse' -ActionContext @{ Path = $ProjectPath } -Metadata @{ InfoText = 'Opens the file browser for this project.' })
        (New-MenuItem -Label 'Open In Explorer' -ActionId 'project.reveal-in-explorer' -ActionContext @{ Path = $ProjectPath } -Metadata @{ InfoText = 'Opens this project in Windows Explorer.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Project Info')
        (New-MenuItem -Label ("Active Mode: {0}" -f $mode) -ItemType 'separator')
    )

    return @{
        Title = "$projectName (Machine Retrofit)"
        Items = $items
        Path = $ProjectPath
    }
}
