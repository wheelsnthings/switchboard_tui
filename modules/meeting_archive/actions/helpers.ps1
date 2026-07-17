function Get-MeetingArchiveRoot {
    $module = Get-ModuleInfo -ModuleId 'meeting_archive'
    return [string]$module.WorkspaceRoot
}

function Get-MeetingArchivePath {
    param(
        [Parameter(Mandatory)]
        [string]$RelativePath
    )
    return (Join-Path (Get-MeetingArchiveRoot) $RelativePath)
}

function Get-MeetingArchiveModuleSettingsData {
    $settingsPath = Initialize-ModuleSettingsFile -ModuleId 'meeting_archive'
    $settings = Read-JsonFileAsHashtable -Path $settingsPath -Fallback @{
        aiTool = 'codex'
        browserPort = 8775
        transcriptionModel = 'small'
        transcriptionDevice = 'cpu'
        transcriptionComputeType = 'int8'
        transcriptionPythonPath = ''
    }

    if (-not $settings.ContainsKey('aiTool')) { $settings.aiTool = 'codex' }
    if (-not $settings.ContainsKey('browserPort')) { $settings.browserPort = 8775 }
    if (-not $settings.ContainsKey('transcriptionModel')) { $settings.transcriptionModel = 'small' }
    if (-not $settings.ContainsKey('transcriptionDevice')) { $settings.transcriptionDevice = 'cpu' }
    if (-not $settings.ContainsKey('transcriptionComputeType')) { $settings.transcriptionComputeType = 'int8' }
    if (-not $settings.ContainsKey('transcriptionPythonPath')) { $settings.transcriptionPythonPath = '' }

    return $settings
}

function ConvertTo-MeetingArchiveSlug {
    param([Parameter(Mandatory)][string]$Value)
    $slug = $Value.Trim().ToLowerInvariant()
    $slug = [regex]::Replace($slug, '[^a-z0-9]+', '-')
    $slug = $slug.Trim('-')
    if ([string]::IsNullOrWhiteSpace($slug)) { return 'meeting' }
    return $slug
}

function Get-MeetingArchiveInboxFileKind {
    param([Parameter(Mandatory)][string]$Path)
    $extension = [System.IO.Path]::GetExtension($Path).ToLowerInvariant()
    switch ($extension) {
        '.m4a' { return 'audio' }
        '.mp3' { return 'audio' }
        '.wav' { return 'audio' }
        '.aac' { return 'audio' }
        '.flac' { return 'audio' }
        '.mp4' { return 'video' }
        '.mov' { return 'video' }
        '.mkv' { return 'video' }
        '.txt' { return 'notes' }
        '.md' { return 'notes' }
        '.docx' { return 'notes' }
        '.pdf' { return 'notes' }
        default { return 'other' }
    }
}

function Ensure-MeetingArchiveCoreFiles {
    $module = Get-ModuleInfo -ModuleId 'meeting_archive'
    Sync-DirectoryTemplateMissingItems -Source ([string]$module.WorkspaceTemplateRoot) -Destination (Get-MeetingArchiveRoot)

    foreach ($relativePath in @('00_inbox','01_meetings','02_index','04_system\instructions','04_system\prompts','04_system\tools','04_system\meeting-browser')) {
        Ensure-DirectoryExists -Path (Get-MeetingArchivePath -RelativePath $relativePath)
    }
    $indexPath = Get-MeetingArchivePath -RelativePath '02_index\meetings.json'
    if (-not (Test-Path -LiteralPath $indexPath -PathType Leaf)) {
        Write-JsonFile -Path $indexPath -InputObject @()
    }
}
