function Get-PriorityWorkspaceRoot {
    $module = Get-ModuleInfo -ModuleId 'priority_workspace'
    return [string]$module.WorkspaceRoot
}

function Get-PriorityWorkspacePath {
    param(
        [Parameter(Mandatory)]
        [string]$RelativePath
    )

    return (Join-Path (Get-PriorityWorkspaceRoot) $RelativePath)
}

function Get-PriorityWorkspaceModuleSettingsData {
    $settingsPath = Initialize-ModuleSettingsFile -ModuleId 'priority_workspace'
    $settings = Read-JsonFileAsHashtable -Path $settingsPath -Fallback @{
        aiTool = 'codex'
        boardPort = 8765
        transcriptionModel = 'small'
        transcriptionDevice = 'cpu'
        transcriptionComputeType = 'int8'
        transcriptionPythonPath = ''
    }

    if (-not $settings.ContainsKey('aiTool')) { $settings.aiTool = 'codex' }
    if (-not $settings.ContainsKey('boardPort')) { $settings.boardPort = 8765 }


    return $settings
}

function ConvertTo-PriorityWorkspaceSlug {
    param(
        [Parameter(Mandatory)]
        [string]$Value
    )

    $slug = $Value.Trim().ToLowerInvariant()
    $slug = [regex]::Replace($slug, '[^a-z0-9]+', '-')
    $slug = $slug.Trim('-')
    if ([string]::IsNullOrWhiteSpace($slug)) {
        return 'meeting'
    }

    return $slug
}

function Get-PriorityWorkspaceInboxFileKind {
    param(
        [Parameter(Mandatory)]
        [string]$Path
    )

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
        '.heic' { return 'whiteboard_photos' }
        '.heif' { return 'whiteboard_photos' }
        '.jpg' { return 'whiteboard_photos' }
        '.jpeg' { return 'whiteboard_photos' }
        '.png' { return 'whiteboard_photos' }
        '.webp' { return 'whiteboard_photos' }
        '.txt' { return 'notes' }
        '.md' { return 'notes' }
        '.docx' { return 'notes' }
        '.pdf' { return 'notes' }
        default { return 'other' }
    }
}

function Ensure-PriorityWorkspaceCoreFiles {
    $module = Get-ModuleInfo -ModuleId 'priority_workspace'
    Sync-DirectoryTemplateMissingItems -Source ([string]$module.WorkspaceTemplateRoot) -Destination (Get-PriorityWorkspaceRoot)

    $paths = @(
        '00_inbox',
        '01_meetings',
        '02_priorities',
        '03_exports',
        '04_system\instructions',
        '04_system\prompts',
        '04_system\schemas',
        '04_system\tools',
        '04_system\priority-board'
    )

    foreach ($relativePath in $paths) {
        Ensure-DirectoryExists -Path (Get-PriorityWorkspacePath -RelativePath $relativePath)
    }

    $prioritiesPath = Get-PriorityWorkspacePath -RelativePath '02_priorities\priorities.json'
    if (-not (Test-Path -LiteralPath $prioritiesPath -PathType Leaf)) {
        Write-JsonFile -Path $prioritiesPath -InputObject @()
    }

    $delegatedPath = Get-PriorityWorkspacePath -RelativePath '02_priorities\delegated.json'
    if (-not (Test-Path -LiteralPath $delegatedPath -PathType Leaf)) {
        Write-JsonFile -Path $delegatedPath -InputObject @()
    }
    $removedPath = Get-PriorityWorkspacePath -RelativePath '02_priorities\removed.json'
    if (-not (Test-Path -LiteralPath $removedPath -PathType Leaf)) {
        Write-JsonFile -Path $removedPath -InputObject @()
    }
}
