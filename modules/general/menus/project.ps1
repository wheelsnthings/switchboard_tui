function New-GeneralProjectMenu {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Module,

        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    . (Join-Path $Module.ActionsRoot 'settings-helpers.ps1')

    $projectName = Split-Path -Path $ProjectPath -Leaf
    $projectSettings = Get-GeneralProjectSettingsData -ProjectPath $ProjectPath
    $mode = [string]$projectSettings.mode
    if ([string]::IsNullOrWhiteSpace($mode)) { $mode = 'basic' }

    $basicIndicator = if ($mode -eq 'basic') { [char]0x2588 } else { [char]0x2591 }
    $orchestratorIndicator = if ($mode -eq 'orchestrator') { [char]0x2588 } else { [char]0x2591 }

    $items = @(
        (New-SectionHeader -Label 'Actions')
        (New-MenuItem -Label 'Run AI' -ActionId 'general.run-ai' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Launches your configured AI tool in this project folder and tells it to read AGENTS.md plus the project startup files before doing work.' })
        (New-MenuItem -Label 'Register Source' -ActionId 'general.register-source' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Intake step for source material. This moves or copies a file into data/raw/, records it in data/sources.json, and updates context.md so the project knows that source now exists.' })
        (New-MenuItem -Label 'Create Extraction Batch' -ActionId 'general.create-extraction-batch' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Creates a structured extraction task for one or more registered sources. It makes a batch plan in docs/plans/ and a matching output folder under data/extracted/batches/.' })
        (New-MenuItem -Label 'Curate Extracted Data' -ActionId 'general.curate-extracted-data' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Promotes cleaned extraction output into data/curated/. You can copy or move extracted files or folders there and optionally mark related source ids as curated in the manifest.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Folders')
        (New-MenuItem -Label 'Open Inbox' -ActionId 'general.open-inbox' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Opens the inbox folder. This is the landing area for newly dropped source files before you formally register them into data/raw/.' })
        (New-MenuItem -Label 'Open Raw Data' -ActionId 'general.open-raw-data' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Opens data/raw/, the canonical storage location for ingested source material after registration.' })
        (New-MenuItem -Label 'Open Extracted Data' -ActionId 'general.open-extracted-data' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Opens data/extracted/, which is where intermediate extraction notes, machine outputs, and batch work products should go.' })
        (New-MenuItem -Label 'Open Curated Data' -ActionId 'general.open-curated-data' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Opens data/curated/, the clean reusable corpus area meant for later Q/A, summaries, and deliverables.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Mode')
        (New-MenuItem -Label ("{0} Basic Mode" -f $basicIndicator) -ActionId 'general.set-basic-mode' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Basic mode is for directly working inside the project yourself with one AI agent. It ignores orchestrator files even if they exist.' })
        (New-MenuItem -Label ("{0} Orchestrator Mode" -f $orchestratorIndicator) -ActionId 'general.set-orchestrator-mode' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Orchestrator mode swaps in the orchestrator startup rules and project files so an AI can coordinate document-heavy work with a routing mindset instead of acting as a direct worker.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Settings')
        (New-MenuItem -Label 'Project Settings' -ActionId 'general.project-settings' -ActionContext @{ ModuleId = $Module.Id; ProjectPath = $ProjectPath } -Metadata @{ InfoText = 'Opens the general project settings menu. Right now this mainly exposes mode switching and raw project settings access.' })
        (New-MenuItem -Label 'Module Settings' -ActionId 'settings.open-module-settings' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Opens general module-wide settings such as which AI command Run AI should launch by default.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Project Tools')
        (New-MenuItem -Label 'Open Terminal' -ActionId 'project.open-terminal' -ActionContext @{ Path = $ProjectPath } -Metadata @{ InfoText = 'Opens a terminal already rooted in this project folder.' })
        (New-MenuItem -Label 'Browse Files' -ActionId 'project.browse' -ActionContext @{ Path = $ProjectPath } -Metadata @{ InfoText = 'Opens the file browser for this project so you can inspect, create, copy, paste, and delete files and folders.' })
        (New-MenuItem -Label 'Open In Explorer' -ActionId 'project.reveal-in-explorer' -ActionContext @{ Path = $ProjectPath } -Metadata @{ InfoText = 'Opens this project in Windows Explorer.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Project Info')
        (New-MenuItem -Label ("Active Mode: {0}" -f $mode) -ItemType 'separator')
    )

    return @{
        Title = "$projectName (General Work)"
        Items = $items
        Path = $ProjectPath
    }
}
