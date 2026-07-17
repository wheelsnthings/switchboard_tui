function New-MaintenanceKnowledgeRootMenu {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Module
    )

    . (Join-Path $Module.ActionsRoot 'helpers.ps1')

    Ensure-MaintenanceKnowledgeCoreFiles

    $workspaceRoot = Get-MaintenanceKnowledgeWorkspaceRoot
    $knowledgeRoot = Get-MaintenanceKnowledgeZonePath -RelativePath '01_knowledge'
    $projectsRoot = Get-MaintenanceKnowledgeZonePath -RelativePath '02_projects'
    $systemRoot = Get-MaintenanceKnowledgeZonePath -RelativePath '03_system'
    $inboxRoot = Get-MaintenanceKnowledgeZonePath -RelativePath '04_inbox'
    $toClassifyRoot = Get-MaintenanceKnowledgeZonePath -RelativePath '04_inbox\to_classify'
    $archiveRoot = Get-MaintenanceKnowledgeZonePath -RelativePath '99_archive'
    $startHerePath = Get-MaintenanceKnowledgeZonePath -RelativePath 'START_HERE.md'
    $directoryRulesPath = Get-MaintenanceKnowledgeZonePath -RelativePath '03_system\instructions\DIRECTORY_RULES.md'
    $operatorGuidePath = Get-MaintenanceKnowledgeZonePath -RelativePath '03_system\instructions\AI_OPERATOR_GUIDE.md'
    $ingestionLogPath = Get-MaintenanceKnowledgeZonePath -RelativePath '03_system\logs\INGESTION_LOG.md'
    $indexSummaryPath = Get-MaintenanceKnowledgeZonePath -RelativePath '03_system\index\summary.json'

    $items = @(
        (New-SectionHeader -Label 'Actions')
        (New-MenuItem -Label 'Run AI' -ActionId 'maintenance_knowledge.run-ai' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Launches your configured AI tool in the copied ai_cli workspace and instructs it to read the startup and directory rule files first.' })
        (New-MenuItem -Label 'Sync Mill Floor Log Imports' -ActionId 'maintenance_knowledge.sync-floor-log' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Runs the pre-deployment Mill Floor Log to FixFind sync automation and writes eligible repair imports into the FixFind intake folder.' })
        (New-MenuItem -Label 'Search Knowledge Index' -ActionId 'maintenance_knowledge.search' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Prompts for search terms, then opens a terminal and runs the ai_cli search_index.py helper against governed knowledge.' })
        (New-MenuItem -Label 'Reindex Knowledge' -ActionId 'maintenance_knowledge.reindex' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Opens a terminal and runs 03_system/index/reindex.ps1 in the copied ai_cli workspace.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Zones')
        (New-MenuItem -Label 'Browse Knowledge Zone' -ActionId 'project.browse' -ActionContext @{ Path = $knowledgeRoot } -Metadata @{ InfoText = 'Opens 01_knowledge, the governed maintenance knowledge zone.' })
        (New-MenuItem -Label 'Browse Projects Zone' -ActionId 'project.browse' -ActionContext @{ Path = $projectsRoot } -Metadata @{ InfoText = 'Opens 02_projects, the working project and tool zone.' })
        (New-MenuItem -Label 'Browse System Zone' -ActionId 'project.browse' -ActionContext @{ Path = $systemRoot } -Metadata @{ InfoText = 'Opens 03_system, the rules, templates, schemas, indexing, and automation zone.' })
        (New-MenuItem -Label 'Browse Inbox Zone' -ActionId 'project.browse' -ActionContext @{ Path = $inboxRoot } -Metadata @{ InfoText = 'Opens 04_inbox, the unclassified intake zone.' })
        (New-MenuItem -Label 'Browse Archive Zone' -ActionId 'project.browse' -ActionContext @{ Path = $archiveRoot } -Metadata @{ InfoText = 'Opens 99_archive, the long-term storage zone.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Intake')
        (New-MenuItem -Label 'Browse To Classify Inbox' -ActionId 'project.browse' -ActionContext @{ Path = $toClassifyRoot } -Metadata @{ InfoText = 'Opens 04_inbox/to_classify, the exact intake folder where new raw files should be dropped before processing.' })
        (New-MenuItem -Label 'Open To Classify In Explorer' -ActionId 'project.reveal-in-explorer' -ActionContext @{ Path = $toClassifyRoot } -Metadata @{ InfoText = 'Opens 04_inbox/to_classify in Windows Explorer.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Guides')
        (New-MenuItem -Label 'Open START_HERE' -ActionId 'browser.open-file-menu' -ActionContext @{ Path = $startHerePath } -Metadata @{ InfoText = 'Opens the ai_cli startup guide and entry point.' })
        (New-MenuItem -Label 'Open Directory Rules' -ActionId 'browser.open-file-menu' -ActionContext @{ Path = $directoryRulesPath } -Metadata @{ InfoText = 'Opens the workspace directory and naming rules.' })
        (New-MenuItem -Label 'Open AI Operator Guide' -ActionId 'browser.open-file-menu' -ActionContext @{ Path = $operatorGuidePath } -Metadata @{ InfoText = 'Opens the operating rules for AI work in this workspace.' })
        (New-MenuItem -Label 'Open Ingestion Log' -ActionId 'browser.open-file-menu' -ActionContext @{ Path = $ingestionLogPath } -Metadata @{ InfoText = 'Opens the ingestion log used to track what was added and where it was placed.' })
        (New-MenuItem -Label 'Open Index Summary' -ActionId 'browser.open-file-menu' -ActionContext @{ Path = $indexSummaryPath } -Metadata @{ InfoText = 'Opens the summary output from the knowledge indexer.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Workspace Tools')
        (New-MenuItem -Label 'Open Terminal' -ActionId 'project.open-terminal' -ActionContext @{ Path = $workspaceRoot } -Metadata @{ InfoText = 'Opens a terminal already rooted in the copied ai_cli workspace.' })
        (New-MenuItem -Label 'Browse Workspace Root' -ActionId 'project.browse' -ActionContext @{ Path = $workspaceRoot } -Metadata @{ InfoText = 'Opens the file browser for the copied ai_cli workspace root.' })
        (New-MenuItem -Label 'Open In Explorer' -ActionId 'project.reveal-in-explorer' -ActionContext @{ Path = $workspaceRoot } -Metadata @{ InfoText = 'Opens the copied ai_cli workspace in Windows Explorer.' })
    )

    return @{
        Title = 'Maintenance Knowledge'
        Items = $items
        Path = $workspaceRoot
        MenuType = 'MaintenanceKnowledgeRootMenu'
    }
}
