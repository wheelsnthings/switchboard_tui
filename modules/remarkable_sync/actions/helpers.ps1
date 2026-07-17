function Get-RemarkableSyncRoot {
    $module = Get-ModuleInfo -ModuleId 'remarkable_sync'
    return [string]$module.WorkspaceRoot
}

function Get-RemarkableSyncPath {
    param([Parameter(Mandatory)][string]$RelativePath)
    return (Join-Path (Get-RemarkableSyncRoot) $RelativePath)
}

function Get-RemarkableSyncManifestPath {
    return (Get-RemarkableSyncPath -RelativePath '.sync\manifest.json')
}

function Get-RemarkableSyncModuleSettingsData {
    $settingsPath = Initialize-ModuleSettingsFile -ModuleId 'remarkable_sync'
    $settings = Read-JsonFileAsHashtable -Path $settingsPath -Fallback @{
        tabletBaseUrl = 'http://10.11.99.1'
        exportFormat = 'pdf'
        timeoutSeconds = 30
        archiveRemoved = $true
        ignoredFolderNames = @('local')
    }

    if (-not $settings.ContainsKey('tabletBaseUrl')) { $settings.tabletBaseUrl = 'http://10.11.99.1' }
    if (-not $settings.ContainsKey('exportFormat')) { $settings.exportFormat = 'pdf' }
    if (-not $settings.ContainsKey('timeoutSeconds')) { $settings.timeoutSeconds = 30 }
    if (-not $settings.ContainsKey('archiveRemoved')) { $settings.archiveRemoved = $true }
    if (-not $settings.ContainsKey('ignoredFolderNames')) { $settings.ignoredFolderNames = @('local') }
    if (-not $settings.ContainsKey('aiTool')) { $settings.aiTool = 'codex' }
    if (-not $settings.ContainsKey('transcriptionPythonPath')) { $settings.transcriptionPythonPath = '' }
    if (-not $settings.ContainsKey('renderDpi')) { $settings.renderDpi = 180 }

    $settings.tabletBaseUrl = ([string]$settings.tabletBaseUrl).TrimEnd('/')
    $settings.exportFormat = ([string]$settings.exportFormat).Trim().TrimStart('.').ToLowerInvariant()
    $settings.timeoutSeconds = [int]$settings.timeoutSeconds
    $settings.archiveRemoved = [bool]$settings.archiveRemoved
    if ($settings.ignoredFolderNames -is [string]) { $settings.ignoredFolderNames = @([string]$settings.ignoredFolderNames) }
    else { $settings.ignoredFolderNames = @($settings.ignoredFolderNames) }
    $settings.ignoredFolderNames = @($settings.ignoredFolderNames | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) } | ForEach-Object { ([string]$_).Trim() })
    return $settings
}

function Ensure-RemarkableSyncCoreFiles {
    $module = Get-ModuleInfo -ModuleId 'remarkable_sync'
    Sync-DirectoryTemplateMissingItems -Source ([string]$module.WorkspaceTemplateRoot) -Destination (Get-RemarkableSyncRoot)

    foreach ($relativePath in @('mirror', '.sync', 'archive', 'logs')) {
        Ensure-DirectoryExists -Path (Get-RemarkableSyncPath -RelativePath $relativePath)
    }

    $manifestPath = Get-RemarkableSyncManifestPath
    if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
        Write-JsonFile -Path $manifestPath -InputObject @{ generatedAt = ''; baseUrl = ''; exportFormat = 'pdf'; documents = @{} } -Depth 20
    }

    Write-TextFileIfMissing -Path (Get-RemarkableSyncPath -RelativePath 'logs\sync.log') -Value ''

    $startHere = @(
        '# reMarkable Sync',
        '',
        'This workspace mirrors files exported from the reMarkable tablet.',
        '',
        '- `mirror/` is the local folder structure that should match the tablet.',
        '- `.sync/manifest.json` stores reMarkable document IDs, paths, and modified timestamps.',
        '- `archive/` receives old local exports when a tablet document is moved, renamed, or removed.',
        '- `logs/sync.log` records each sync run.',
        '',
        'The first workflow is intentionally tablet-to-computer. Treat files in `mirror/` as exports from the tablet, not the editable source of truth.'
    ) -join [Environment]::NewLine
    Write-TextFileIfMissing -Path (Get-RemarkableSyncPath -RelativePath 'START_HERE.md') -Value $startHere
}

function ConvertTo-RemarkableSafeLeafName {
    param([Parameter(Mandatory)][string]$Name)

    $safe = $Name.Trim()
    foreach ($char in [System.IO.Path]::GetInvalidFileNameChars()) {
        $safe = $safe.Replace([string]$char, '_')
    }
    $safe = $safe.Trim().TrimEnd('.')
    if ([string]::IsNullOrWhiteSpace($safe)) { $safe = 'untitled' }
    if (Test-WindowsReservedName -Name $safe) { $safe = "${safe}_" }
    return $safe
}

function Join-RemarkableRelativePath {
    param([string[]]$Parts)

    $safeParts = @()
    foreach ($part in $Parts) {
        if (-not [string]::IsNullOrWhiteSpace($part)) {
            $safeParts += ConvertTo-RemarkableSafeLeafName -Name $part
        }
    }
    return ($safeParts -join '\')
}

function Get-RemarkableItemVisibleName {
    param([Parameter(Mandatory)][object]$Item)

    if ($Item.PSObject.Properties.Name -contains 'VisibleName' -and -not [string]::IsNullOrWhiteSpace([string]$Item.VisibleName)) {
        return [string]$Item.VisibleName
    }
    if ($Item.PSObject.Properties.Name -contains 'VissibleName' -and -not [string]::IsNullOrWhiteSpace([string]$Item.VissibleName)) {
        return [string]$Item.VissibleName
    }
    return [string]$Item.ID
}


function Test-RemarkableFolderIgnored {
    param(
        [Parameter(Mandatory)][string]$Name,
        [string[]]$IgnoredFolderNames = @()
    )

    $candidate = $Name.Trim().ToLowerInvariant()
    foreach ($ignoredName in $IgnoredFolderNames) {
        if ([string]::IsNullOrWhiteSpace($ignoredName)) { continue }
        if ($candidate -eq ([string]$ignoredName).Trim().ToLowerInvariant()) {
            return $true
        }
    }
    return $false
}
function Invoke-RemarkableDocumentsRequest {
    param(
        [Parameter(Mandatory)][string]$BaseUrl,
        [Parameter(Mandatory)][string]$FolderId,
        [Parameter(Mandatory)][int]$TimeoutSeconds
    )

    $uri = if ($FolderId -eq 'root') { "$BaseUrl/documents/" } else { "$BaseUrl/documents/$FolderId" }
    $result = Invoke-RestMethod -Uri $uri -Method Get -TimeoutSec $TimeoutSeconds
    if ($null -eq $result) { return @() }
    return @($result)
}

function Get-RemarkableDocumentTree {
    param(
        [Parameter(Mandatory)][string]$BaseUrl,
        [Parameter(Mandatory)][int]$TimeoutSeconds,
        [string]$FolderId = 'root',
        [string[]]$PathParts = @(),
        [string[]]$IgnoredFolderNames = @()
    )

    $items = Invoke-RemarkableDocumentsRequest -BaseUrl $BaseUrl -FolderId $FolderId -TimeoutSeconds $TimeoutSeconds
    $tree = @()
    foreach ($item in $items) {
        $name = Get-RemarkableItemVisibleName -Item $item
        if ([string]$item.Type -eq 'CollectionType' -and (Test-RemarkableFolderIgnored -Name $name -IgnoredFolderNames $IgnoredFolderNames)) {
            continue
        }
        $currentParts = @($PathParts + $name)
        $tree += [pscustomobject]@{
            ID = [string]$item.ID
            Type = [string]$item.Type
            FileType = if ($item.PSObject.Properties.Name -contains 'fileType') { [string]$item.fileType } else { '' }
            Name = $name
            PathParts = $currentParts
            RelativePath = (Join-RemarkableRelativePath -Parts $currentParts)
            ModifiedClient = if ($item.PSObject.Properties.Name -contains 'ModifiedClient') { [string]$item.ModifiedClient } else { '' }
            Parent = if ($item.PSObject.Properties.Name -contains 'Parent') { [string]$item.Parent } else { '' }
        }
        if ([string]$item.Type -eq 'CollectionType') {
            $tree += Get-RemarkableDocumentTree -BaseUrl $BaseUrl -TimeoutSeconds $TimeoutSeconds -FolderId ([string]$item.ID) -PathParts $currentParts -IgnoredFolderNames $IgnoredFolderNames
        }
    }
    return @($tree)
}

function Read-RemarkableSyncManifest {
    $manifest = Read-JsonFileAsHashtable -Path (Get-RemarkableSyncManifestPath) -Fallback @{ generatedAt = ''; baseUrl = ''; exportFormat = 'pdf'; documents = @{} }
    if (-not $manifest.ContainsKey('documents') -or -not ($manifest.documents -is [System.Collections.IDictionary])) {
        $manifest.documents = @{}
    }
    return $manifest
}

function Write-RemarkableSyncLog {
    param([Parameter(Mandatory)][string]$Message)

    $line = '[{0}] {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Message
    Add-Content -LiteralPath (Get-RemarkableSyncPath -RelativePath 'logs\sync.log') -Value $line
}
function ConvertTo-RemarkableMarkdownRelativePath {
    param([Parameter(Mandatory)][string]$Path)
    return $Path.Replace('\', '/')
}

function Get-RemarkableRelativePath {
    param(
        [Parameter(Mandatory)][string]$FromPath,
        [Parameter(Mandatory)][string]$ToPath
    )

    $fromFull = [System.IO.Path]::GetFullPath($FromPath)
    $toFull = [System.IO.Path]::GetFullPath($ToPath)
    if ((Test-Path -LiteralPath $fromFull -PathType Container) -and -not $fromFull.EndsWith('\')) {
        $fromFull += '\'
    }
    $fromUri = New-Object System.Uri($fromFull)
    $toUri = New-Object System.Uri($toFull)
    $relativeUri = $fromUri.MakeRelativeUri($toUri)
    return [System.Uri]::UnescapeDataString($relativeUri.ToString()).Replace('/', '\')
}
function Get-RemarkableTranscriptionStatePath {
    return (Get-RemarkableSyncPath -RelativePath '.sync\transcriptions.json')
}

function Read-RemarkableTranscriptionState {
    $state = Read-JsonFileAsHashtable -Path (Get-RemarkableTranscriptionStatePath) -Fallback @{ generatedAt = ''; documents = @{} }
    if (-not $state.ContainsKey('documents') -or -not ($state.documents -is [System.Collections.IDictionary])) {
        $state.documents = @{}
    }
    return $state
}

function Save-RemarkableTranscriptionState {
    param([Parameter(Mandatory)][hashtable]$State)

    $State.generatedAt = (Get-Date).ToString('o')
    Write-JsonFile -Path (Get-RemarkableTranscriptionStatePath) -InputObject $State -Depth 30
}

function Get-RemarkableNoteSummaryText {
    param(
        [Parameter(Mandatory)][string]$NotePath,
        [int]$MaxLines = 18
    )

    if (-not (Test-Path -LiteralPath $NotePath -PathType Leaf)) { return '' }
    $lines = Get-Content -LiteralPath $NotePath
    $summaryLines = @()
    foreach ($line in $lines) {
        $trimmed = ([string]$line).Trim()
        if ([string]::IsNullOrWhiteSpace($trimmed)) { continue }
        if ($trimmed -match '^(Source PDF|Source path|reMarkable ID|Modified on tablet):') { continue }
        $summaryLines += $trimmed
        if ($summaryLines.Count -ge $MaxLines) { break }
    }
    return ($summaryLines -join ' ')
}

function Update-RemarkableNotesIndex {
    Ensure-RemarkableSyncCoreFiles

    $workspaceRoot = Get-RemarkableSyncRoot
    $notesRoot = Get-RemarkableSyncPath -RelativePath 'notes'
    $indexRoot = Get-RemarkableSyncPath -RelativePath '04_system\index'
    Ensure-DirectoryExists -Path $indexRoot

    $manifest = Read-RemarkableSyncManifest
    $transcriptionState = Read-RemarkableTranscriptionState
    $entries = @()
    $summaryLines = @('# reMarkable Notes Index', '', ('Generated: {0}' -f (Get-Date).ToString('o')), '')

    foreach ($id in @($manifest.documents.Keys | Sort-Object)) {
        $document = $manifest.documents[$id]
        $state = $null
        if ($transcriptionState.documents.ContainsKey($id)) { $state = $transcriptionState.documents[$id] }

        $noteRelative = if ($state -and $state.ContainsKey('noteFile')) { [string]$state.noteFile } else { '' }
        if ([string]::IsNullOrWhiteSpace($noteRelative)) {
            $sourcePath = [string]$document.path
            if (-not [string]::IsNullOrWhiteSpace($sourcePath)) {
                $noteRelative = ConvertTo-RemarkableMarkdownRelativePath -Path (Join-Path 'notes' ([System.IO.Path]::ChangeExtension($sourcePath, '.md')))
            }
        }

        $notePath = if (-not [string]::IsNullOrWhiteSpace($noteRelative)) { Join-Path $workspaceRoot $noteRelative.Replace('/', '\') } else { '' }
        $noteExists = -not [string]::IsNullOrWhiteSpace($notePath) -and (Test-Path -LiteralPath $notePath -PathType Leaf)
        $summary = if ($noteExists) { Get-RemarkableNoteSummaryText -NotePath $notePath } else { '' }
        $status = if ($state -and $state.ContainsKey('status')) { [string]$state.status } elseif ($noteExists) { 'note_exists' } else { 'missing' }
        $pageImages = if ($state -and $state.ContainsKey('pageImages')) { [string]$state.pageImages } else { '' }
        $sourcePdf = if ($state -and $state.ContainsKey('sourcePdf')) { [string]$state.sourcePdf } elseif ($document.ContainsKey('path')) { ConvertTo-RemarkableMarkdownRelativePath -Path (Join-Path 'mirror' ([string]$document.path)) } else { '' }

        $entries += [ordered]@{
            id = [string]$id
            name = [string]$document.name
            sourcePath = [string]$document.sourcePath
            modifiedClient = [string]$document.modifiedClient
            status = $status
            noteFile = ConvertTo-RemarkableMarkdownRelativePath -Path $noteRelative
            sourcePdf = ConvertTo-RemarkableMarkdownRelativePath -Path $sourcePdf
            pageImages = ConvertTo-RemarkableMarkdownRelativePath -Path $pageImages
            summary = $summary
        }

        $summaryLines += ('## {0}' -f [string]$document.name)
        $summaryLines += ('- Source path: {0}' -f [string]$document.sourcePath)
        $summaryLines += ('- Status: {0}' -f $status)
        if (-not [string]::IsNullOrWhiteSpace($noteRelative)) { $summaryLines += ('- Note: `{0}`' -f (ConvertTo-RemarkableMarkdownRelativePath -Path $noteRelative)) }
        if (-not [string]::IsNullOrWhiteSpace($pageImages)) { $summaryLines += ('- Page images: `{0}`' -f (ConvertTo-RemarkableMarkdownRelativePath -Path $pageImages)) }
        if (-not [string]::IsNullOrWhiteSpace($summary)) { $summaryLines += ('- Preview: {0}' -f $summary) }
        $summaryLines += ''
    }

    Write-JsonFile -Path (Join-Path $indexRoot 'notes-index.json') -InputObject @{ generatedAt = (Get-Date).ToString('o'); entries = @($entries) } -Depth 30
    Write-TextFile -Path (Join-Path $indexRoot 'note-summaries.md') -Value ($summaryLines -join [Environment]::NewLine)
}
