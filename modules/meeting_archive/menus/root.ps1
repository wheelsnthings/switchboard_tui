function New-MeetingArchiveRootMenu {
    param([Parameter(Mandatory)][hashtable]$Module)

    . (Join-Path $Module.ActionsRoot 'helpers.ps1')
    Ensure-MeetingArchiveCoreFiles

    $workspaceRoot = Get-MeetingArchiveRoot
    $inboxRoot = Get-MeetingArchivePath -RelativePath '00_inbox'
    $meetingsRoot = Get-MeetingArchivePath -RelativePath '01_meetings'
    $indexPath = Get-MeetingArchivePath -RelativePath '02_index\meetings.json'
    $startHerePath = Get-MeetingArchivePath -RelativePath 'START_HERE.md'
    $guidePath = Get-MeetingArchivePath -RelativePath '04_system\instructions\AI_OPERATOR_GUIDE.md'

    $items = @(
        (New-SectionHeader -Label 'Actions')
        (New-MenuItem -Label 'Process Inbox' -ActionId 'meeting_archive.process-inbox' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Moves recordings and notes dumped into 00_inbox into a dated production meeting folder.' })
        (New-MenuItem -Label 'Run Local Transcription' -ActionId 'meeting_archive.transcribe-local' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Runs local Faster-Whisper transcription against meeting audio and video files.' })
        (New-MenuItem -Label 'Run AI Summary' -ActionId 'meeting_archive.run-ai' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Launches AI to create meeting summaries, topics, decisions, and open questions from transcripts and notes.' })
        (New-MenuItem -Label 'Refresh Meeting Index' -ActionId 'meeting_archive.refresh-index' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Rebuilds the searchable meeting index from meeting summary files.' })
        (New-MenuItem -Label 'Open Meeting Browser' -ActionId 'meeting_archive.open-browser' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Starts the local web app for browsing and searching meeting summaries.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Workspace')
        (New-MenuItem -Label 'Browse Inbox Dump Folder' -ActionId 'project.browse' -ActionContext @{ Path = $inboxRoot } -Metadata @{ InfoText = 'Drop production meeting recordings, transcripts, PDFs, and notes here.' })
        (New-MenuItem -Label 'Open Inbox In Explorer' -ActionId 'project.reveal-in-explorer' -ActionContext @{ Path = $inboxRoot } -Metadata @{ InfoText = 'Opens the Meeting Archive inbox in Windows Explorer.' })
        (New-MenuItem -Label 'Browse Meetings' -ActionId 'project.browse' -ActionContext @{ Path = $meetingsRoot } -Metadata @{ InfoText = 'Opens dated meeting folders.' })
        (New-MenuItem -Label 'Open Meeting Index JSON' -ActionId 'browser.open-file-menu' -ActionContext @{ Path = $indexPath } -Metadata @{ InfoText = 'Opens the searchable meeting index data.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Guides')
        (New-MenuItem -Label 'Open START_HERE' -ActionId 'browser.open-file-menu' -ActionContext @{ Path = $startHerePath } -Metadata @{ InfoText = 'Opens the Meeting Archive workflow guide.' })
        (New-MenuItem -Label 'Open AI Operator Guide' -ActionId 'browser.open-file-menu' -ActionContext @{ Path = $guidePath } -Metadata @{ InfoText = 'Opens AI rules for summarizing production meetings.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Tools')
        (New-MenuItem -Label 'Open Terminal' -ActionId 'project.open-terminal' -ActionContext @{ Path = $workspaceRoot } -Metadata @{ InfoText = 'Opens a terminal rooted in the Meeting Archive workspace.' })
        (New-MenuItem -Label 'Browse Workspace Root' -ActionId 'project.browse' -ActionContext @{ Path = $workspaceRoot } -Metadata @{ InfoText = 'Opens the full Meeting Archive workspace.' })
        (New-MenuItem -Label 'Open In Explorer' -ActionId 'project.reveal-in-explorer' -ActionContext @{ Path = $workspaceRoot } -Metadata @{ InfoText = 'Opens the Meeting Archive workspace in Windows Explorer.' })
    )

    return @{
        Title = 'Meeting Archive'
        Items = $items
        Path = $workspaceRoot
        MenuType = 'MeetingArchiveRootMenu'
    }
}