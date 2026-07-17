function Invoke-RemarkableSyncAskCodex {
    param([hashtable]$Context = @{})

    . (Join-Path (Split-Path -Parent $PSCommandPath) 'helpers.ps1')

    Ensure-RemarkableSyncCoreFiles
    Update-RemarkableNotesIndex

    $workspaceRoot = Get-RemarkableSyncRoot
    $settings = Get-RemarkableSyncModuleSettingsData
    $aiTool = if ($settings.ContainsKey('aiTool') -and -not [string]::IsNullOrWhiteSpace([string]$settings.aiTool)) { [string]$settings.aiTool } else { 'codex' }

    $askPromptPath = Get-RemarkableSyncPath -RelativePath '04_system\codex-notes-qa-prompt.md'
    Ensure-DirectoryExists -Path (Split-Path -Parent $askPromptPath)

    $prompt = @(
        '# Codex reMarkable Notes Q&A',
        '',
        'You are answering questions using this local reMarkable notes archive. Start with the index. Do not read every note by default.',
        '',
        'Index files:',
        '- `04_system/index/notes-index.json` is the machine-readable catalog of notes, source paths, statuses, summaries, PDFs, and page image folders.',
        '- `04_system/index/note-summaries.md` is the human-readable catalog. Read this first.',
        '',
        'Primary sources when needed:',
        '- `notes/` contains Markdown transcriptions of synced reMarkable notebooks.',
        '- `mirror/` contains exported source PDFs.',
        '- `page-images/` contains rendered page images for drawings, diagrams, sketches, and handwritten context.',
        '- `.sync/manifest.json` maps reMarkable document IDs to source paths and tablet modified timestamps.',
        '- `.sync/transcriptions.json` records prepared/completed transcription state.',
        '',
        'Rules:',
        '- Use the index to identify likely relevant notes first.',
        '- Open only the note files, PDFs, or page image folders that are relevant to the user question.',
        '- Cite local file paths in answers so the user can open the source note or image.',
        '- If a note has `[unclear]`, `Pending Codex transcription`, or status is not `completed`, say that directly and inspect page images before guessing.',
        '- Do not treat local Markdown as perfect if the source image contradicts it.',
        '',
        'Start by saying the index is loaded and ask what the user wants to know. Do not list every note unless asked.'
    ) -join [Environment]::NewLine
    Write-TextFile -Path $askPromptPath -Value $prompt

    $startupText = 'Read 04_system\codex-notes-qa-prompt.md, then read 04_system\index\note-summaries.md. Use the index first and only open relevant notes/images/PDFs to answer my questions.'
    $aiLaunchLine = switch ($aiTool.ToLowerInvariant()) {
        'codex'  { "& codex --dangerously-bypass-approvals-and-sandbox `"$startupText`"" }
        default  { "& $aiTool `"$startupText`"" }
    }

    $escapedWorkspaceRoot = $workspaceRoot.Replace("'", "''")
    $startupCommand = "& { " +
        "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; " +
        '$host.UI.RawUI.ForegroundColor = ''Green''; ' +
        '$host.UI.RawUI.BackgroundColor = ''Black''; ' +
        "[Console]::ForegroundColor = [System.ConsoleColor]::Green; " +
        "[Console]::BackgroundColor = [System.ConsoleColor]::Black; " +
        "Clear-Host; " +
        "Set-Location -LiteralPath '$escapedWorkspaceRoot'; " +
        "Write-Host 'Ask Codex About reMarkable Notes'; Write-Host 'Workspace: $escapedWorkspaceRoot'; Write-Host 'Index: 04_system\\index\\note-summaries.md'; Write-Host ''; " +
        "$aiLaunchLine }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'Ask Codex About Notes' -Prompt 'Choose where to open the notes Q&A Codex terminal:'
    if (-not $opened) {
        Show-Message -Message "Codex notes terminal could not be opened.`n`nWorkspace: $workspaceRoot"
    }
    else {
        Set-TuiNotification -Message 'Codex launched for reMarkable notes Q&A' -DurationMs 4000
    }
}