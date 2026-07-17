function Invoke-RemarkableSyncTranscribeWithCodex {
    param([hashtable]$Context = @{})

    . (Join-Path (Split-Path -Parent $PSCommandPath) 'helpers.ps1')

    Ensure-RemarkableSyncCoreFiles
    foreach ($relativePath in @('notes', 'page-images', '04_system', '04_system\index')) {
        Ensure-DirectoryExists -Path (Get-RemarkableSyncPath -RelativePath $relativePath)
    }

    $settings = Get-RemarkableSyncModuleSettingsData
    $workspaceRoot = Get-RemarkableSyncRoot
    $mirrorRoot = Get-RemarkableSyncPath -RelativePath 'mirror'
    $notesRoot = Get-RemarkableSyncPath -RelativePath 'notes'
    $imagesRoot = Get-RemarkableSyncPath -RelativePath 'page-images'
    $jobsPath = Get-RemarkableSyncPath -RelativePath '04_system\transcription-jobs.json'
    $promptPath = Get-RemarkableSyncPath -RelativePath '04_system\codex-transcription-prompt.md'
    $rendererPath = Get-RemarkableSyncPath -RelativePath '04_system\tools\render_pdf_pages.py'
    $pythonPath = if ($settings.ContainsKey('transcriptionPythonPath') -and -not [string]::IsNullOrWhiteSpace([string]$settings.transcriptionPythonPath)) { [string]$settings.transcriptionPythonPath } else { 'python' }
    $renderDpi = if ($settings.ContainsKey('renderDpi')) { [int]$settings.renderDpi } else { 180 }
    $aiTool = if ($settings.ContainsKey('aiTool') -and -not [string]::IsNullOrWhiteSpace([string]$settings.aiTool)) { [string]$settings.aiTool } else { 'codex' }

    $manifest = Read-RemarkableSyncManifest
    $transcriptionState = Read-RemarkableTranscriptionState
    $jobs = @()

    foreach ($id in @($manifest.documents.Keys)) {
        $document = $manifest.documents[$id]
        $sourcePath = [string]$document.path
        $modifiedClient = [string]$document.modifiedClient
        $sourcePdfPath = Join-Path $mirrorRoot $sourcePath
        if (-not (Test-Path -LiteralPath $sourcePdfPath -PathType Leaf)) { continue }

        $noteRelativePath = [System.IO.Path]::ChangeExtension($sourcePath, '.md')
        $notePath = Join-Path $notesRoot $noteRelativePath
        $noteFileRelative = ConvertTo-RemarkableMarkdownRelativePath -Path (Get-RemarkableRelativePath -FromPath $workspaceRoot -ToPath $notePath)
        $sourcePdfRelative = ConvertTo-RemarkableMarkdownRelativePath -Path (Get-RemarkableRelativePath -FromPath $workspaceRoot -ToPath $sourcePdfPath)
        $imageRelativeDir = Join-Path $id 'pages'
        $imageDir = Join-Path $imagesRoot $imageRelativeDir
        $pageImagesRelative = ConvertTo-RemarkableMarkdownRelativePath -Path (Get-RemarkableRelativePath -FromPath $workspaceRoot -ToPath $imageDir)

        $previous = $null
        if ($transcriptionState.documents.ContainsKey($id)) { $previous = $transcriptionState.documents[$id] }
        $previousModified = if ($previous -and $previous.ContainsKey('modifiedClient')) { [string]$previous.modifiedClient } else { '' }
        $previousSourcePdf = if ($previous -and $previous.ContainsKey('sourcePdf')) { [string]$previous.sourcePdf } else { '' }
        $noteExists = Test-Path -LiteralPath $notePath -PathType Leaf
        if ($previousModified -eq $modifiedClient -and $previousSourcePdf -eq $sourcePdfRelative -and $noteExists) {
            continue
        }

        Ensure-DirectoryExists -Path (Split-Path -Parent $notePath)
        Ensure-DirectoryExists -Path $imageDir

        $renderOutput = & $pythonPath $rendererPath $sourcePdfPath $imageDir --dpi $renderDpi
        $pageCount = [int]($renderOutput | Select-Object -Last 1)

        $shouldWriteStub = -not (Test-Path -LiteralPath $notePath -PathType Leaf)
        if (-not $shouldWriteStub) {
            $existingNote = Get-Content -LiteralPath $notePath -Raw
            if ($existingNote -match '(?m)^Source PDF: ``$' -or $existingNote -match '(?m)^Page images are in ``\. Reference') {
                $shouldWriteStub = $true
            }
        }
        if ($shouldWriteStub) {
            $assetPath = ConvertTo-RemarkableMarkdownRelativePath -Path (Get-RemarkableRelativePath -FromPath (Split-Path -Parent $notePath) -ToPath $imageDir)
            $stub = @(
                "# $($document.name)",
                '',
                "Source PDF: ``$(ConvertTo-RemarkableMarkdownRelativePath -Path (Get-RemarkableRelativePath -FromPath (Split-Path -Parent $notePath) -ToPath $sourcePdfPath))``",
                "Source path: $($document.sourcePath)",
                "reMarkable ID: $id",
                "Modified on tablet: $modifiedClient",
                '',
                '## Transcription',
                '',
                '',
                '## Drawings And Figures',
                '',
                "Page images are in ``$assetPath``. Reference relevant drawings with Markdown image links such as:",
                '',
                "![drawing detail]($assetPath/page-001.png)",
                '',
                '## Review Notes',
                '',
                '- Pending Codex transcription.'
            ) -join [Environment]::NewLine
            Write-TextFile -Path $notePath -Value $stub
        }

        $job = [ordered]@{
            id = $id
            name = [string]$document.name
            sourcePath = [string]$document.sourcePath
            modifiedClient = $modifiedClient
            sourcePdf = $sourcePdfRelative
            noteFile = $noteFileRelative
            pageImages = $pageImagesRelative
            pageCount = $pageCount
        }
        $jobs += $job

        $transcriptionState.documents[$id] = @{
            id = $id
            name = [string]$document.name
            sourcePath = [string]$document.sourcePath
            modifiedClient = $modifiedClient
            sourcePdf = $sourcePdfRelative
            noteFile = $noteFileRelative
            pageImages = $pageImagesRelative
            pageCount = $pageCount
            status = 'prepared'
            preparedAt = (Get-Date).ToString('o')
            completedAt = if ($previous -and $previous.ContainsKey('completedAt')) { [string]$previous.completedAt } else { '' }
        }
    }

    Write-JsonFile -Path $jobsPath -InputObject @{ generatedAt = (Get-Date).ToString('o'); jobs = @($jobs) } -Depth 20
    Save-RemarkableTranscriptionState -State $transcriptionState
    Update-RemarkableNotesIndex

    $prompt = @(
        '# Codex reMarkable Transcription Job',
        '',
        'Read `04_system/transcription-jobs.json`. It contains only new or changed documents prepared by the TUI. Do not scan every old note unless it is needed for context.',
        '',
        'For each job:',
        '- Inspect the listed `sourcePdf` and rendered `pageImages`.',
        '- Update the listed `noteFile` only.',
        '- Transcribe the handwritten notes into clean Markdown.',
        '- Preserve useful structure: headings, bullets, numbered steps, labels, part names, measurements, and dates.',
        '- When a drawing, diagram, layout, sketch, or visual relationship is important, include a Markdown image link to the relevant page image and briefly describe what the drawing shows.',
        '- Do not invent unreadable words. Use `[unclear]` for uncertain text and add a short note if a page needs human review.',
        '- Keep the source metadata already present in the file.',
        '',
        'After finishing a note:',
        '- Add or update `## Review Notes` with uncertainty or drawing references that deserve follow-up.',
        '- Update `.sync/transcriptions.json` for that document ID: set `status` to `completed`, keep the same `modifiedClient`, `sourcePdf`, `noteFile`, and `pageImages`, and set `completedAt` to the current time.',
        '- Update `04_system/index/notes-index.json` and `04_system/index/note-summaries.md` if your answer materially changes note content. If that is tedious, say so at the end so the TUI can refresh the index later.'
    ) -join [Environment]::NewLine
    Write-TextFile -Path $promptPath -Value $prompt

    if ($jobs.Count -eq 0) {
        $script:AppState.Notification = 'No new or updated reMarkable notes need transcription.'
        $script:AppState.NotificationDirty = $true
        return
    }

    if ($Context.ContainsKey('PrepareOnly') -and [bool]$Context.PrepareOnly) {
        $script:AppState.Notification = "Prepared $($jobs.Count) reMarkable transcription job(s)."
        $script:AppState.NotificationDirty = $true
        return
    }

    $startupText = 'Read 04_system\codex-transcription-prompt.md and complete the reMarkable transcription jobs it describes.'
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
        "Write-Host 'Transcribe reMarkable Notes ($aiTool)'; Write-Host 'Workspace: $escapedWorkspaceRoot'; Write-Host 'Jobs: $($jobs.Count)'; Write-Host ''; " +
        "$aiLaunchLine }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'Transcribe reMarkable Notes' -Prompt 'Choose where to open the Codex transcription terminal:'
    if (-not $opened) {
        Show-Message -Message "Codex transcription terminal could not be opened.`n`nJobs prepared: $($jobs.Count)`nPrompt: $promptPath"
    }
    else {
        Set-TuiNotification -Message ("Codex launched for $($jobs.Count) reMarkable transcription job(s)") -DurationMs 4000
    }
}