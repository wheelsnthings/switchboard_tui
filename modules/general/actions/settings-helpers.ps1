function Get-GeneralModuleSettingsData {
    $settingsPath = Initialize-ModuleSettingsFile -ModuleId 'general'
    $settings = Read-JsonFileAsHashtable -Path $settingsPath -Fallback @{
        aiTool = 'codex'
    }

    if (-not $settings.ContainsKey('aiTool')) {
        $settings.aiTool = 'codex'
    }

    return $settings
}

function Save-GeneralModuleSettingsData {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Settings
    )

    $settingsPath = Initialize-ModuleSettingsFile -ModuleId 'general'
    Write-JsonFile -Path $settingsPath -InputObject @{
        aiTool = [string]$Settings.aiTool
    }
}

function Get-GeneralProjectSettingsData {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    $settingsPath = Initialize-ProjectSettingsFile -ModuleId 'general' -ProjectPath $ProjectPath
    $settings = Read-JsonFileAsHashtable -Path $settingsPath -Fallback @{
        mode = 'basic'
    }

    if (-not $settings.ContainsKey('mode')) {
        $settings.mode = 'basic'
    }

    return $settings
}

function Save-GeneralProjectSettingsData {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath,

        [Parameter(Mandatory)]
        [hashtable]$Settings
    )

    $settingsPath = Initialize-ProjectSettingsFile -ModuleId 'general' -ProjectPath $ProjectPath
    Write-JsonFile -Path $settingsPath -InputObject @{
        mode = [string]$Settings.mode
    }
}

function Read-GeneralEffectiveSettings {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    $moduleSettings = Get-GeneralModuleSettingsData
    $projectSettings = Get-GeneralProjectSettingsData -ProjectPath $ProjectPath

    return @{
        mode = [string]$projectSettings.mode
        project = $projectSettings
        module = $moduleSettings
    }
}

function Format-GeneralSettingValue {
    param(
        [string]$Value,
        [string]$EmptyLabel = '(not set)'
    )

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return $EmptyLabel
    }

    return $Value
}

function Read-GeneralStringSetting {
    param(
        [Parameter(Mandatory)]
        [string]$Title,

        [Parameter(Mandatory)]
        [string]$Prompt,

        [string]$CurrentValue = ''
    )

    $raw = (Prompt-ForInput -Title $Title -Prompt ("{0}`nCurrent value: {1}`nLeave blank to cancel. Enter - to clear." -f $Prompt, (Format-GeneralSettingValue -Value $CurrentValue -EmptyLabel '(not set)'))).Trim()

    if ([string]::IsNullOrWhiteSpace($raw)) {
        return [pscustomobject]@{ Cancelled = $true; Value = $CurrentValue }
    }

    if ($raw -eq '-') {
        return [pscustomobject]@{ Cancelled = $false; Value = '' }
    }

    return [pscustomobject]@{ Cancelled = $false; Value = $raw }
}

function Get-GeneralInboxPath {
    param([Parameter(Mandatory)][string]$ProjectPath)
    return Join-Path $ProjectPath 'inbox'
}

function Get-GeneralRawDataPath {
    param([Parameter(Mandatory)][string]$ProjectPath)
    return Join-Path $ProjectPath 'data\raw'
}

function Get-GeneralExtractedDataPath {
    param([Parameter(Mandatory)][string]$ProjectPath)
    return Join-Path $ProjectPath 'data\extracted'
}

function Get-GeneralCuratedDataPath {
    param([Parameter(Mandatory)][string]$ProjectPath)
    return Join-Path $ProjectPath 'data\curated'
}

function Get-GeneralExtractionBatchesPath {
    param([Parameter(Mandatory)][string]$ProjectPath)
    return Join-Path (Get-GeneralExtractedDataPath -ProjectPath $ProjectPath) 'batches'
}

function Get-GeneralPlansPath {
    param([Parameter(Mandatory)][string]$ProjectPath)
    return Join-Path $ProjectPath 'docs\plans'
}

function Get-GeneralContextPath {
    param([Parameter(Mandatory)][string]$ProjectPath)
    return Join-Path $ProjectPath 'context.md'
}

function Get-GeneralSourcesManifestPath {
    param([Parameter(Mandatory)][string]$ProjectPath)
    return Join-Path $ProjectPath 'data\sources.json'
}

function Initialize-GeneralWorkflowPaths {
    param([Parameter(Mandatory)][string]$ProjectPath)

    Ensure-DirectoryExists -Path (Get-GeneralInboxPath -ProjectPath $ProjectPath)
    Ensure-DirectoryExists -Path (Get-GeneralRawDataPath -ProjectPath $ProjectPath)
    Ensure-DirectoryExists -Path (Get-GeneralExtractedDataPath -ProjectPath $ProjectPath)
    Ensure-DirectoryExists -Path (Get-GeneralCuratedDataPath -ProjectPath $ProjectPath)
    Ensure-DirectoryExists -Path (Get-GeneralExtractionBatchesPath -ProjectPath $ProjectPath)
    Ensure-DirectoryExists -Path (Get-GeneralPlansPath -ProjectPath $ProjectPath)
    Ensure-FileExists -Path (Get-GeneralSourcesManifestPath -ProjectPath $ProjectPath) -DefaultContent '[]'
}

function Get-GeneralSourcesManifest {
    param([Parameter(Mandatory)][string]$ProjectPath)

    Initialize-GeneralWorkflowPaths -ProjectPath $ProjectPath
    $manifestPath = Get-GeneralSourcesManifestPath -ProjectPath $ProjectPath
    $raw = Get-Content -LiteralPath $manifestPath -Raw
    if ([string]::IsNullOrWhiteSpace($raw)) {
        return ,@()
    }

    try {
        $parsed = $raw | ConvertFrom-Json
    }
    catch {
        return ,@()
    }

    if ($null -eq $parsed) { return ,@() }
    if ($parsed -is [System.Array]) { return ,@($parsed) }
    return ,@($parsed)
}

function Save-GeneralSourcesManifest {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][object[]]$Entries
    )

    $manifestPath = Get-GeneralSourcesManifestPath -ProjectPath $ProjectPath
    Write-JsonFile -Path $manifestPath -InputObject @($Entries)
}

function ConvertTo-GeneralSlug {
    param(
        [Parameter(Mandatory)][string]$Value,
        [string]$Fallback = 'item'
    )

    $slug = $Value.ToLowerInvariant()
    $slug = [regex]::Replace($slug, '[^a-z0-9]+', '-')
    $slug = $slug.Trim('-')
    if ([string]::IsNullOrWhiteSpace($slug)) {
        return $Fallback
    }

    return $slug
}

function Get-GeneralUniqueDestinationPath {
    param(
        [Parameter(Mandatory)][string]$DirectoryPath,
        [Parameter(Mandatory)][string]$FileName
    )

    Ensure-DirectoryExists -Path $DirectoryPath

    $candidateName = $FileName
    $candidatePath = Join-Path $DirectoryPath $candidateName
    if (-not (Test-Path -LiteralPath $candidatePath)) {
        return $candidatePath
    }

    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($FileName)
    $extension = [System.IO.Path]::GetExtension($FileName)
    $counter = 2
    do {
        $candidateName = '{0}-{1}{2}' -f $baseName, $counter, $extension
        $candidatePath = Join-Path $DirectoryPath $candidateName
        $counter++
    } while (Test-Path -LiteralPath $candidatePath)

    return $candidatePath
}

function Get-GeneralRelativeProjectPath {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][string]$TargetPath
    )

    try {
        $projectFull = [System.IO.Path]::GetFullPath($ProjectPath)
        $targetFull = [System.IO.Path]::GetFullPath($TargetPath)
        return [System.IO.Path]::GetRelativePath($projectFull, $targetFull).Replace('\', '/')
    }
    catch {
        return $TargetPath
    }
}

function Resolve-GeneralProjectFileInput {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][string]$InputPath,
        [string]$DefaultDirectory = ''
    )

    $candidate = $InputPath.Trim()
    if ([string]::IsNullOrWhiteSpace($candidate)) {
        return ''
    }

    if ([System.IO.Path]::IsPathRooted($candidate)) {
        return [System.IO.Path]::GetFullPath($candidate)
    }

    if (-not [string]::IsNullOrWhiteSpace($DefaultDirectory)) {
        $defaultCandidate = Join-Path $DefaultDirectory $candidate
        if (Test-Path -LiteralPath $defaultCandidate) {
            return [System.IO.Path]::GetFullPath($defaultCandidate)
        }
    }

    return [System.IO.Path]::GetFullPath((Join-Path $ProjectPath $candidate))
}

function Get-GeneralManifestStatusSummary {
    param([AllowNull()][object[]]$Entries)

    if ($null -eq $Entries) {
        $Entries = @()
    }

    $counts = @{
        raw = 0
        extracted = 0
        curated = 0
        'review-needed' = 0
    }

    foreach ($entry in $Entries) {
        $status = [string]$entry.status
        if ($counts.ContainsKey($status)) {
            $counts[$status]++
        }
    }

    return $counts
}

function Update-GeneralProjectContextSummary {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [string]$Activity = ''
    )

    $contextPath = Get-GeneralContextPath -ProjectPath $ProjectPath
    if (-not (Test-Path -LiteralPath $contextPath -PathType Leaf)) {
        return
    }

    $entries = Get-GeneralSourcesManifest -ProjectPath $ProjectPath
    $counts = Get-GeneralManifestStatusSummary -Entries $entries
    $totalSources = $entries.Count
    $curatedCount = $counts['curated']
    $pendingCount = $counts['raw'] + $counts['review-needed']
    $lastUpdated = Get-Date -Format 'yyyy-MM-dd'

    $sourcesLine = if ($totalSources -eq 0) {
        'Sources loaded: [Empty]'
    }
    else {
        'Sources loaded: {0} total (raw: {1}, extracted: {2}, curated: {3}, review-needed: {4})' -f $totalSources, $counts['raw'], $counts['extracted'], $counts['curated'], $counts['review-needed']
    }

    $curatedLine = if ($curatedCount -eq 0) {
        'Curated outputs: [Empty]'
    }
    else {
        'Curated outputs: {0} source entries marked curated' -f $curatedCount
    }

    $pendingLine = if ($pendingCount -eq 0) {
        'Pending: [Empty]'
    }
    else {
        'Pending: {0} source entries still need extraction or review' -f $pendingCount
    }

    $content = Get-Content -LiteralPath $contextPath -Raw
    $content = [regex]::Replace($content, '(?m)^Last updated: .*$', ('Last updated: {0}' -f $lastUpdated))
    $content = [regex]::Replace($content, '(?m)^Sources loaded: .*$', $sourcesLine)
    $content = [regex]::Replace($content, '(?m)^Curated outputs: .*$', $curatedLine)
    $content = [regex]::Replace($content, '(?m)^Pending: .*$', $pendingLine)

    if (-not [string]::IsNullOrWhiteSpace($Activity)) {
        $logEntry = '- {0}: {1}' -f $lastUpdated, $Activity
        if ($content -match '(?ms)^## Log\s*\r?\n\[Empty\]\s*$') {
            $content = [regex]::Replace($content, '(?ms)^## Log\s*\r?\n\[Empty\]\s*$', ("## Log`r`n`r`n{0}" -f $logEntry))
        }
        else {
            $content = $content.TrimEnd() + "`r`n" + $logEntry + "`r`n"
        }
    }

    Write-TextFile -Path $contextPath -Value $content.TrimEnd()
}
