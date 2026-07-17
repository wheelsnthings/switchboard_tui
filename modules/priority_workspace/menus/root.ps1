function New-PriorityWorkspaceRootMenu {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Module
    )

    . (Join-Path $Module.ActionsRoot 'helpers.ps1')

    Ensure-PriorityWorkspaceCoreFiles

    $workspaceRoot = Get-PriorityWorkspaceRoot
    $inboxRoot = Get-PriorityWorkspacePath -RelativePath '00_inbox'
    $meetingsRoot = Get-PriorityWorkspacePath -RelativePath '01_meetings'
    $prioritiesRoot = Get-PriorityWorkspacePath -RelativePath '02_priorities'
    $exportsRoot = Get-PriorityWorkspacePath -RelativePath '03_exports'
    $startHerePath = Get-PriorityWorkspacePath -RelativePath 'START_HERE.md'
    $operatorGuidePath = Get-PriorityWorkspacePath -RelativePath '04_system\instructions\AI_OPERATOR_GUIDE.md'
    $schemaPath = Get-PriorityWorkspacePath -RelativePath '04_system\schemas\PRIORITY_SCHEMA.md'
    $prioritiesPath = Get-PriorityWorkspacePath -RelativePath '02_priorities\priorities.json'

    $items = @(
        (New-SectionHeader -Label 'Actions')
        (New-MenuItem -Label 'Process Inbox' -ActionId 'priority_workspace.process-inbox' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Moves files dumped directly in 00_inbox into a dated meeting folder, classifying .m4a as audio and .heic as whiteboard photos.' })
        (New-MenuItem -Label 'Run Local Transcription' -ActionId 'priority_workspace.transcribe-local' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Runs the local Python transcription helper against meeting audio and video files, using faster-whisper or openai-whisper if installed.' })
        (New-MenuItem -Label 'Run AI' -ActionId 'priority_workspace.run-ai' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Launches the configured AI tool to interpret transcripts, whiteboard photos, notes, and structured priorities.' })
        (New-MenuItem -Label 'Open Priority Board' -ActionId 'priority_workspace.open-board' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Starts a local read-only web board for viewing priorities.json.' })
        (New-MenuItem -Label 'Export Delegation Tasks' -ActionId 'priority_workspace.export-delegation' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Writes JSON and Markdown exports for open or ready_to_delegate priority items.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Inbox')
        (New-MenuItem -Label 'Browse Inbox Dump Folder' -ActionId 'project.browse' -ActionContext @{ Path = $inboxRoot } -Metadata @{ InfoText = 'Drop everything here: .m4a recordings, .heic whiteboard photos, videos, PDFs, or notes.' })
        (New-MenuItem -Label 'Open Inbox In Explorer' -ActionId 'project.reveal-in-explorer' -ActionContext @{ Path = $inboxRoot } -Metadata @{ InfoText = 'Opens the single dump inbox in Windows Explorer.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Workspace')
        (New-MenuItem -Label 'Browse Meetings' -ActionId 'project.browse' -ActionContext @{ Path = $meetingsRoot } -Metadata @{ InfoText = 'Opens dated meeting folders with raw files, transcripts, whiteboard notes, summaries, actions, and decisions.' })
        (New-MenuItem -Label 'Browse Priorities' -ActionId 'project.browse' -ActionContext @{ Path = $prioritiesRoot } -Metadata @{ InfoText = 'Opens priority source files.' })
        (New-MenuItem -Label 'Open Priorities JSON' -ActionId 'browser.open-file-menu' -ActionContext @{ Path = $prioritiesPath } -Metadata @{ InfoText = 'Opens the local JSON source of truth for priority items.' })
        (New-MenuItem -Label 'Browse Exports' -ActionId 'project.browse' -ActionContext @{ Path = $exportsRoot } -Metadata @{ InfoText = 'Opens generated export files for copy/paste or import into delegation tools.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Guides')
        (New-MenuItem -Label 'Open START_HERE' -ActionId 'browser.open-file-menu' -ActionContext @{ Path = $startHerePath } -Metadata @{ InfoText = 'Opens the human entry point for this workspace.' })
        (New-MenuItem -Label 'Open AI Operator Guide' -ActionId 'browser.open-file-menu' -ActionContext @{ Path = $operatorGuidePath } -Metadata @{ InfoText = 'Opens AI operating rules for this workspace.' })
        (New-MenuItem -Label 'Open Priority Schema' -ActionId 'browser.open-file-menu' -ActionContext @{ Path = $schemaPath } -Metadata @{ InfoText = 'Opens the structured priority schema used by AI and exports.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Tools')
        (New-MenuItem -Label 'Open Terminal' -ActionId 'project.open-terminal' -ActionContext @{ Path = $workspaceRoot } -Metadata @{ InfoText = 'Opens a terminal rooted in the priority workspace.' })
        (New-MenuItem -Label 'Browse Workspace Root' -ActionId 'project.browse' -ActionContext @{ Path = $workspaceRoot } -Metadata @{ InfoText = 'Opens the full local priority workspace.' })
        (New-MenuItem -Label 'Open In Explorer' -ActionId 'project.reveal-in-explorer' -ActionContext @{ Path = $workspaceRoot } -Metadata @{ InfoText = 'Opens the priority workspace in Windows Explorer.' })
    )

    return @{
        Title = 'Priority Workspace'
        Items = $items
        Path = $workspaceRoot
        MenuType = 'PriorityWorkspaceRootMenu'
    }
}