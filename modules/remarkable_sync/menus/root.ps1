function New-RemarkableSyncRootMenu {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Module
    )

    . (Join-Path $Module.ActionsRoot 'helpers.ps1')

    Ensure-RemarkableSyncCoreFiles

    $workspaceRoot = Get-RemarkableSyncRoot
    $mirrorRoot = Get-RemarkableSyncPath -RelativePath 'mirror'
    $manifestPath = Get-RemarkableSyncManifestPath
    $startHerePath = Get-RemarkableSyncPath -RelativePath 'START_HERE.md'
    $logPath = Get-RemarkableSyncPath -RelativePath 'logs\sync.log'

    $items = @(
        (New-SectionHeader -Label 'Actions')
        (New-MenuItem -Label 'Sync Then Transcribe With Codex' -ActionId 'remarkable_sync.sync-and-transcribe' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Runs the normal workflow: pull changes from the reMarkable, render updated PDFs into page images, then launch Codex for transcription.' })
        (New-MenuItem -Label 'Sync From Tablet' -ActionId 'remarkable_sync.sync-from-tablet' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Pulls the visible reMarkable folder tree into the local mirror as exported files and updates the sync manifest.' })
        (New-MenuItem -Label 'Test Tablet Connection' -ActionId 'remarkable_sync.test-connection' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Checks whether the reMarkable web interface is reachable at the configured tablet URL.' })
        (New-MenuItem -Label 'Transcribe New/Updated With Codex' -ActionId 'remarkable_sync.transcribe-with-codex' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Renders changed PDFs into page images, prepares Markdown note files, and opens Codex to transcribe handwriting and reference drawings.' })
        (New-MenuItem -Label 'Ask Codex About Notes' -ActionId 'remarkable_sync.ask-codex' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Opens Codex in the reMarkable workspace with instructions to answer questions from all transcribed notes, source PDFs, and page images.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Mirror')
        (New-MenuItem -Label 'Browse Local Mirror' -ActionId 'project.browse' -ActionContext @{ Path = $mirrorRoot } -Metadata @{ InfoText = 'Opens the local folder structure mirrored from the reMarkable tablet.' })
        (New-MenuItem -Label 'Open Mirror In Explorer' -ActionId 'project.reveal-in-explorer' -ActionContext @{ Path = $mirrorRoot } -Metadata @{ InfoText = 'Opens the mirrored exports folder in Windows Explorer.' })
        (New-MenuItem -Label 'Open Sync Manifest' -ActionId 'browser.open-file-menu' -ActionContext @{ Path = $manifestPath } -Metadata @{ InfoText = 'Opens the JSON manifest that maps reMarkable document IDs to local mirrored files.' })
        (New-MenuItem -Label 'Open Sync Log' -ActionId 'browser.open-file-menu' -ActionContext @{ Path = $logPath } -Metadata @{ InfoText = 'Opens the latest sync log.' })
        (New-MenuItem -Label 'Browse Transcribed Notes' -ActionId 'project.browse' -ActionContext @{ Path = (Get-RemarkableSyncPath -RelativePath 'notes') } -Metadata @{ InfoText = 'Opens Markdown transcriptions created from synced reMarkable exports.' })
        (New-MenuItem -Label 'Browse Page Images' -ActionId 'project.browse' -ActionContext @{ Path = (Get-RemarkableSyncPath -RelativePath 'page-images') } -Metadata @{ InfoText = 'Opens rendered page images that Markdown transcriptions can reference for drawings and diagrams.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Guide')
        (New-MenuItem -Label 'Open START_HERE' -ActionId 'browser.open-file-menu' -ActionContext @{ Path = $startHerePath } -Metadata @{ InfoText = 'Opens the reMarkable Sync workflow notes.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Tools')
        (New-MenuItem -Label 'Open Terminal' -ActionId 'project.open-terminal' -ActionContext @{ Path = $workspaceRoot } -Metadata @{ InfoText = 'Opens a terminal rooted in the reMarkable Sync workspace.' })
        (New-MenuItem -Label 'Browse Workspace Root' -ActionId 'project.browse' -ActionContext @{ Path = $workspaceRoot } -Metadata @{ InfoText = 'Opens the full reMarkable Sync workspace.' })
        (New-MenuItem -Label 'Open In Explorer' -ActionId 'project.reveal-in-explorer' -ActionContext @{ Path = $workspaceRoot } -Metadata @{ InfoText = 'Opens the reMarkable Sync workspace in Windows Explorer.' })
    )

    return @{
        Title = 'reMarkable Sync'
        Items = $items
        Path = $workspaceRoot
        MenuType = 'RemarkableSyncRootMenu'
    }
}