function Invoke-PriorityWorkspaceProcessInbox {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'priority_workspace').ActionsRoot 'helpers.ps1')

    Ensure-PriorityWorkspaceCoreFiles
    $workspaceRoot = Get-PriorityWorkspaceRoot
    $meetingName = (Prompt-ForInput -Title 'Process Inbox' -Prompt 'Enter a meeting name or short topic.').Trim()
    if ([string]::IsNullOrWhiteSpace($meetingName)) {
        Show-Message -Message 'Inbox processing cancelled.'
        return
    }

    $date = Get-Date -Format 'yyyy-MM-dd'
    $slug = ConvertTo-PriorityWorkspaceSlug -Value $meetingName
    $meetingRoot = Get-PriorityWorkspacePath -RelativePath ("01_meetings\{0}__{1}" -f $date, $slug)
    Ensure-DirectoryExists -Path $meetingRoot

    $rawRoot = Join-Path $meetingRoot 'raw'
    foreach ($kind in @('audio', 'video', 'whiteboard_photos', 'notes', 'other')) {
        Ensure-DirectoryExists -Path (Join-Path $rawRoot $kind)
    }
    Ensure-DirectoryExists -Path (Join-Path $meetingRoot 'transcripts')

    $inboxRoot = Get-PriorityWorkspacePath -RelativePath '00_inbox'
    $files = @(Get-ChildItem -LiteralPath $inboxRoot -File -Force | Where-Object { $_.Name -ne '.gitkeep' } | Sort-Object Name)
    $reviewPath = Join-Path $meetingRoot 'intake-review.md'

    $movedFiles = New-Object System.Collections.Generic.List[object]
    foreach ($file in $files) {
        $kind = Get-PriorityWorkspaceInboxFileKind -Path $file.FullName
        $destination = Join-Path (Join-Path $rawRoot $kind) $file.Name
        if (Test-Path -LiteralPath $destination) {
            $baseName = [System.IO.Path]::GetFileNameWithoutExtension($file.Name)
            $extension = [System.IO.Path]::GetExtension($file.Name)
            $destination = Join-Path (Join-Path $rawRoot $kind) ("{0}-{1}{2}" -f $baseName, (Get-Date -Format 'HHmmss'), $extension)
        }

        Move-Item -LiteralPath $file.FullName -Destination $destination
        $movedFiles.Add([pscustomobject]@{
            Kind = $kind
            Source = $file.Name
            Destination = $destination.Substring($workspaceRoot.Length).TrimStart('\')
        })
    }

    $lines = New-Object System.Collections.Generic.List[string]
    $lines.Add("# Intake Review - $meetingName")
    $lines.Add('')
    $lines.Add("Date: $date")
    $lines.Add("Workspace: $workspaceRoot")
    $lines.Add('')
    $lines.Add('## Files Organized From 00_inbox')
    if ($movedFiles.Count -eq 0) {
        $lines.Add('')
        $lines.Add('No files were found directly inside 00_inbox.')
    }
    else {
        foreach ($file in $movedFiles) {
            $lines.Add(("- {0}: {1} -> {2}" -f $file.Kind, $file.Source, $file.Destination))
        }
    }
    $lines.Add('')
    $lines.Add('## Classification Rules')
    $lines.Add('')
    $lines.Add('- .m4a, .mp3, .wav, .aac, .flac -> raw/audio')
    $lines.Add('- .heic, .heif, .jpg, .jpeg, .png, .webp -> raw/whiteboard_photos')
    $lines.Add('- .mp4, .mov, .mkv -> raw/video')
    $lines.Add('- .txt, .md, .docx, .pdf -> raw/notes')
    $lines.Add('')
    $lines.Add('## Next Steps')
    $lines.Add('')
    $lines.Add('- Run Local Transcription to create transcript markdown files from audio/video files.')
    $lines.Add('- Run AI to interpret whiteboard photos and notes, summarize the meeting, and update priorities.json.')

    Write-TextFile -Path $reviewPath -Value ($lines -join [Environment]::NewLine)
    Set-TuiNotification -Message ("Organized {0} inbox file(s) for {1}" -f $movedFiles.Count, $meetingName) -DurationMs 3000
    Open-Menu -Menu (New-DirectoryBrowserMenu -Path $meetingRoot)
}