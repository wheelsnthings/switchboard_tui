function Get-MachineRetrofitModuleSettingsData {
    $settingsPath = Initialize-ModuleSettingsFile -ModuleId 'machine_retrofit'
    $settings = Read-JsonFileAsHashtable -Path $settingsPath -Fallback @{
        aiTool = 'codex'
    }

    if (-not $settings.ContainsKey('aiTool')) {
        $settings.aiTool = 'codex'
    }

    return $settings
}

function Save-MachineRetrofitModuleSettingsData {
    param([Parameter(Mandatory)][hashtable]$Settings)

    $settingsPath = Initialize-ModuleSettingsFile -ModuleId 'machine_retrofit'
    Write-JsonFile -Path $settingsPath -InputObject @{
        aiTool = [string]$Settings.aiTool
    }
}

function Get-MachineRetrofitProjectSettingsData {
    param([Parameter(Mandatory)][string]$ProjectPath)

    $settingsPath = Initialize-ProjectSettingsFile -ModuleId 'machine_retrofit' -ProjectPath $ProjectPath
    $settings = Read-JsonFileAsHashtable -Path $settingsPath -Fallback @{
        mode = 'basic'
    }

    if (-not $settings.ContainsKey('mode')) {
        $settings.mode = 'basic'
    }

    return $settings
}

function Save-MachineRetrofitProjectSettingsData {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][hashtable]$Settings
    )

    $settingsPath = Initialize-ProjectSettingsFile -ModuleId 'machine_retrofit' -ProjectPath $ProjectPath
    Write-JsonFile -Path $settingsPath -InputObject @{
        mode = [string]$Settings.mode
    }
}

function Read-MachineRetrofitEffectiveSettings {
    param([Parameter(Mandatory)][string]$ProjectPath)

    $moduleSettings = Get-MachineRetrofitModuleSettingsData
    $projectSettings = Get-MachineRetrofitProjectSettingsData -ProjectPath $ProjectPath

    return @{
        mode = [string]$projectSettings.mode
        project = $projectSettings
        module = $moduleSettings
    }
}

function Format-MachineRetrofitSettingValue {
    param(
        [string]$Value,
        [string]$EmptyLabel = '(not set)'
    )

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return $EmptyLabel
    }

    return $Value
}

function Read-MachineRetrofitStringSetting {
    param(
        [Parameter(Mandatory)][string]$Title,
        [Parameter(Mandatory)][string]$Prompt,
        [string]$CurrentValue = ''
    )

    $raw = (Prompt-ForInput -Title $Title -Prompt ("{0}`nCurrent value: {1}`nLeave blank to cancel. Enter - to clear." -f $Prompt, (Format-MachineRetrofitSettingValue -Value $CurrentValue -EmptyLabel '(not set)'))).Trim()

    if ([string]::IsNullOrWhiteSpace($raw)) {
        return [pscustomobject]@{ Cancelled = $true; Value = $CurrentValue }
    }

    if ($raw -eq '-') {
        return [pscustomobject]@{ Cancelled = $false; Value = '' }
    }

    return [pscustomobject]@{ Cancelled = $false; Value = $raw }
}

function Get-MachineRetrofitInboxPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path $ProjectPath 'inbox' }
function Get-MachineRetrofitRawDataPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path $ProjectPath 'data\raw' }
function Get-MachineRetrofitExtractedDataPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path $ProjectPath 'data\extracted' }
function Get-MachineRetrofitCuratedDataPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path $ProjectPath 'data\curated' }
function Get-MachineRetrofitChunksPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path $ProjectPath 'data\chunks' }
function Get-MachineRetrofitExtractionBatchesPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path (Get-MachineRetrofitExtractedDataPath -ProjectPath $ProjectPath) 'batches' }
function Get-MachineRetrofitFindingsPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path $ProjectPath 'research\findings' }
function Get-MachineRetrofitHypothesesPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path $ProjectPath 'research\hypotheses' }
function Get-MachineRetrofitExperimentsPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path $ProjectPath 'research\experiments' }
function Get-MachineRetrofitArchitecturePath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path $ProjectPath 'system\architecture' }
function Get-MachineRetrofitInterfacesPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path $ProjectPath 'system\interfaces' }
function Get-MachineRetrofitReplacementDesignPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path $ProjectPath 'replacement\design' }
function Get-MachineRetrofitOutputContextPacketsPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path $ProjectPath 'output\context-packets' }
function Get-MachineRetrofitValidationReportsPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path $ProjectPath 'output\validation' }
function Get-MachineRetrofitPlansPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path $ProjectPath 'replacement\plans' }
function Get-MachineRetrofitContextPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path $ProjectPath 'context.md' }
function Get-MachineRetrofitSourcesManifestPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path $ProjectPath 'data\sources.json' }
function Get-MachineRetrofitMetadataPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path $ProjectPath 'data\metadata' }
function Get-MachineRetrofitSubsystemRegistryPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path (Get-MachineRetrofitMetadataPath -ProjectPath $ProjectPath) 'subsystems.json' }
function Get-MachineRetrofitComponentsRegistryPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path (Get-MachineRetrofitMetadataPath -ProjectPath $ProjectPath) 'components.json' }
function Get-MachineRetrofitBoardsRegistryPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path (Get-MachineRetrofitMetadataPath -ProjectPath $ProjectPath) 'boards.json' }
function Get-MachineRetrofitProtocolsRegistryPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path (Get-MachineRetrofitMetadataPath -ProjectPath $ProjectPath) 'protocols.json' }
function Get-MachineRetrofitSignalsRegistryPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path (Get-MachineRetrofitMetadataPath -ProjectPath $ProjectPath) 'signals.json' }
function Get-MachineRetrofitMachinePlatformsRegistryPath { param([Parameter(Mandatory)][string]$ProjectPath) return Join-Path (Get-MachineRetrofitMetadataPath -ProjectPath $ProjectPath) 'machine-platforms.json' }

function Initialize-MachineRetrofitWorkflowPaths {
    param([Parameter(Mandatory)][string]$ProjectPath)

    Ensure-DirectoryExists -Path (Get-MachineRetrofitInboxPath -ProjectPath $ProjectPath)
    Ensure-DirectoryExists -Path (Get-MachineRetrofitRawDataPath -ProjectPath $ProjectPath)
    Ensure-DirectoryExists -Path (Get-MachineRetrofitExtractedDataPath -ProjectPath $ProjectPath)
    Ensure-DirectoryExists -Path (Get-MachineRetrofitCuratedDataPath -ProjectPath $ProjectPath)
    Ensure-DirectoryExists -Path (Get-MachineRetrofitChunksPath -ProjectPath $ProjectPath)
    Ensure-DirectoryExists -Path (Get-MachineRetrofitExtractionBatchesPath -ProjectPath $ProjectPath)
    Ensure-DirectoryExists -Path (Get-MachineRetrofitFindingsPath -ProjectPath $ProjectPath)
    Ensure-DirectoryExists -Path (Get-MachineRetrofitHypothesesPath -ProjectPath $ProjectPath)
    Ensure-DirectoryExists -Path (Get-MachineRetrofitExperimentsPath -ProjectPath $ProjectPath)
    Ensure-DirectoryExists -Path (Get-MachineRetrofitArchitecturePath -ProjectPath $ProjectPath)
    Ensure-DirectoryExists -Path (Get-MachineRetrofitInterfacesPath -ProjectPath $ProjectPath)
    Ensure-DirectoryExists -Path (Get-MachineRetrofitReplacementDesignPath -ProjectPath $ProjectPath)
    Ensure-DirectoryExists -Path (Get-MachineRetrofitOutputContextPacketsPath -ProjectPath $ProjectPath)
    Ensure-DirectoryExists -Path (Get-MachineRetrofitValidationReportsPath -ProjectPath $ProjectPath)
    Ensure-DirectoryExists -Path (Get-MachineRetrofitPlansPath -ProjectPath $ProjectPath)
    Ensure-DirectoryExists -Path (Get-MachineRetrofitMetadataPath -ProjectPath $ProjectPath)
    Ensure-FileExists -Path (Get-MachineRetrofitSourcesManifestPath -ProjectPath $ProjectPath) -DefaultContent '[]'
    Ensure-FileExists -Path (Get-MachineRetrofitSubsystemRegistryPath -ProjectPath $ProjectPath) -DefaultContent '[]'
    Ensure-FileExists -Path (Get-MachineRetrofitComponentsRegistryPath -ProjectPath $ProjectPath) -DefaultContent '[]'
    Ensure-FileExists -Path (Get-MachineRetrofitBoardsRegistryPath -ProjectPath $ProjectPath) -DefaultContent '[]'
    Ensure-FileExists -Path (Get-MachineRetrofitProtocolsRegistryPath -ProjectPath $ProjectPath) -DefaultContent '[]'
    Ensure-FileExists -Path (Get-MachineRetrofitSignalsRegistryPath -ProjectPath $ProjectPath) -DefaultContent '[]'
    Ensure-FileExists -Path (Get-MachineRetrofitMachinePlatformsRegistryPath -ProjectPath $ProjectPath) -DefaultContent '[]'
}

function Get-MachineRetrofitSourcesManifest {
    param([Parameter(Mandatory)][string]$ProjectPath)

    Initialize-MachineRetrofitWorkflowPaths -ProjectPath $ProjectPath
    $manifestPath = Get-MachineRetrofitSourcesManifestPath -ProjectPath $ProjectPath
    $raw = Get-Content -LiteralPath $manifestPath -Raw
    if ([string]::IsNullOrWhiteSpace($raw)) { return @() }

    try { $parsed = $raw | ConvertFrom-Json } catch { return @() }
    if ($null -eq $parsed) { return @() }
    if ($parsed -is [System.Array]) { return @($parsed) }
    return @($parsed)
}

function Save-MachineRetrofitSourcesManifest {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][object[]]$Entries
    )

    $manifestPath = Get-MachineRetrofitSourcesManifestPath -ProjectPath $ProjectPath
    Write-JsonFile -Path $manifestPath -InputObject @($Entries)
}

function ConvertTo-MachineRetrofitSlug {
    param(
        [Parameter(Mandatory)][string]$Value,
        [string]$Fallback = 'item'
    )

    $normalizedValue = $Value.Normalize([Text.NormalizationForm]::FormD)
    $builder = New-Object System.Text.StringBuilder
    foreach ($character in $normalizedValue.ToCharArray()) {
        if ([Globalization.CharUnicodeInfo]::GetUnicodeCategory($character) -ne [Globalization.UnicodeCategory]::NonSpacingMark) {
            [void]$builder.Append($character)
        }
    }

    $slug = $builder.ToString().Normalize([Text.NormalizationForm]::FormC).ToLowerInvariant()
    $slug = [regex]::Replace($slug, '[^a-z0-9]+', '-')
    $slug = $slug.Trim('-')
    if ([string]::IsNullOrWhiteSpace($slug)) { return $Fallback }
    return $slug
}

function Normalize-MachineRetrofitMetadataValue {
    param(
        [string]$Value,
        [string]$Fallback = ''
    )

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return $Fallback
    }

    return ConvertTo-MachineRetrofitSlug -Value $Value -Fallback $(if ([string]::IsNullOrWhiteSpace($Fallback)) { 'item' } else { $Fallback })
}

function Normalize-MachineRetrofitMetadataList {
    param(
        [string[]]$Values,
        [string]$Fallback = 'item'
    )

    $normalized = New-Object System.Collections.Generic.List[string]
    $seen = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($value in @($Values)) {
        if ([string]::IsNullOrWhiteSpace($value)) {
            continue
        }

        $candidate = Normalize-MachineRetrofitMetadataValue -Value $value -Fallback $Fallback
        if ([string]::IsNullOrWhiteSpace($candidate)) {
            continue
        }

        if ($seen.Add($candidate)) {
            $normalized.Add($candidate)
        }
    }

    return @($normalized)
}

function Normalize-MachineRetrofitRecordReferenceList {
    param([string[]]$Values)

    $normalized = @()
    foreach ($value in @($Values)) {
        if ([string]::IsNullOrWhiteSpace($value)) {
            continue
        }

        $candidate = $value.Trim()
        if ($candidate.EndsWith('.md', [System.StringComparison]::OrdinalIgnoreCase)) {
            $candidate = [System.IO.Path]::GetFileNameWithoutExtension($candidate)
        }

        $normalized += $candidate
    }

    return @(Normalize-MachineRetrofitMetadataList -Values $normalized -Fallback 'record')
}

function Normalize-MachineRetrofitSourceIdList {
    param([string[]]$Values)

    return @(Normalize-MachineRetrofitMetadataList -Values $Values -Fallback 'source')
}

function Get-MachineRetrofitUniqueSourceId {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][string]$BaseName
    )

    $baseSlug = ConvertTo-MachineRetrofitSlug -Value $BaseName -Fallback 'source'
    $timestamp = Get-Date -Format 'yyyyMMddHHmmss'
    $candidate = '{0}-{1}' -f $timestamp, $baseSlug
    $existingIds = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($entry in @(Get-MachineRetrofitSourcesManifest -ProjectPath $ProjectPath)) {
        $entryId = [string]$entry.id
        if (-not [string]::IsNullOrWhiteSpace($entryId)) {
            [void]$existingIds.Add($entryId)
        }
    }

    $suffix = 2
    while ($existingIds.Contains($candidate)) {
        $candidate = '{0}-{1}-{2}' -f $timestamp, $baseSlug, $suffix
        $suffix++
    }

    return $candidate
}

function Get-MachineRetrofitRegistryConfig {
    param([Parameter(Mandatory)][string]$RegistryKind)

    switch ($RegistryKind) {
        'subsystems' { return @{ PathGetter = ${function:Get-MachineRetrofitSubsystemRegistryPath}; Singular = 'subsystem'; Display = 'Subsystem' } }
        'components' { return @{ PathGetter = ${function:Get-MachineRetrofitComponentsRegistryPath}; Singular = 'component'; Display = 'Component' } }
        'boards' { return @{ PathGetter = ${function:Get-MachineRetrofitBoardsRegistryPath}; Singular = 'board'; Display = 'Board' } }
        'protocols' { return @{ PathGetter = ${function:Get-MachineRetrofitProtocolsRegistryPath}; Singular = 'protocol'; Display = 'Protocol' } }
        'signals' { return @{ PathGetter = ${function:Get-MachineRetrofitSignalsRegistryPath}; Singular = 'signal'; Display = 'Signal' } }
        'machine-platforms' { return @{ PathGetter = ${function:Get-MachineRetrofitMachinePlatformsRegistryPath}; Singular = 'machine platform'; Display = 'Machine Platform' } }
        default { throw "Unknown machine retrofit registry kind: $RegistryKind" }
    }
}

function Get-MachineRetrofitRegistryKinds {
    return @('subsystems', 'components', 'boards', 'protocols', 'signals', 'machine-platforms')
}

function Get-MachineRetrofitRegistryEntries {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][string]$RegistryKind
    )

    Initialize-MachineRetrofitWorkflowPaths -ProjectPath $ProjectPath
    $config = Get-MachineRetrofitRegistryConfig -RegistryKind $RegistryKind
    $registryPath = & $config.PathGetter $ProjectPath
    $raw = Get-Content -LiteralPath $registryPath -Raw
    if ([string]::IsNullOrWhiteSpace($raw)) { return @() }

    try { $parsed = $raw | ConvertFrom-Json } catch { return @() }
    if ($null -eq $parsed) { return @() }
    if ($parsed -is [System.Array]) { return @($parsed) }
    return @($parsed)
}

function Save-MachineRetrofitRegistryEntries {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][string]$RegistryKind,
        [Parameter(Mandatory)][object[]]$Entries
    )

    $config = Get-MachineRetrofitRegistryConfig -RegistryKind $RegistryKind
    $registryPath = & $config.PathGetter $ProjectPath
    Write-JsonFile -Path $registryPath -InputObject @($Entries)
}

function Get-MachineRetrofitRegistryDisplayText {
    param([AllowNull()]$Entry)

    if ($null -eq $Entry) {
        return ''
    }

    $id = [string]$Entry.id
    $label = [string]$Entry.label
    if ([string]::IsNullOrWhiteSpace($label)) {
        return $id
    }

    return '{0} ({1})' -f $label, $id
}

function Resolve-MachineRetrofitRegistryEntry {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][string]$RegistryKind,
        [string]$Value
    )

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return $null
    }

    $normalizedValue = Normalize-MachineRetrofitMetadataValue -Value $Value
    $entries = @(Get-MachineRetrofitRegistryEntries -ProjectPath $ProjectPath -RegistryKind $RegistryKind)
    foreach ($entry in $entries) {
        if ($normalizedValue -eq ([string]$entry.id)) {
            return $entry
        }

        $entryLabelSlug = Normalize-MachineRetrofitMetadataValue -Value ([string]$entry.label)
        if (-not [string]::IsNullOrWhiteSpace($entryLabelSlug) -and $normalizedValue -eq $entryLabelSlug) {
            return $entry
        }
    }

    return $null
}

function Ensure-MachineRetrofitRegistryEntry {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][string]$RegistryKind,
        [Parameter(Mandatory)][string]$Label,
        [string]$Notes = ''
    )

    $normalizedId = Normalize-MachineRetrofitMetadataValue -Value $Label
    if ([string]::IsNullOrWhiteSpace($normalizedId)) {
        return $null
    }

    $existingEntry = Resolve-MachineRetrofitRegistryEntry -ProjectPath $ProjectPath -RegistryKind $RegistryKind -Value $normalizedId
    if ($null -ne $existingEntry) {
        return $existingEntry
    }

    $entries = @(Get-MachineRetrofitRegistryEntries -ProjectPath $ProjectPath -RegistryKind $RegistryKind)
    $newEntry = [pscustomobject]@{
        id = $normalizedId
        label = $Label.Trim()
        notes = $Notes.Trim()
    }

    $entries += $newEntry
    $entries = @($entries | Sort-Object label, id)
    Save-MachineRetrofitRegistryEntries -ProjectPath $ProjectPath -RegistryKind $RegistryKind -Entries $entries
    return $newEntry
}

function Read-MachineRetrofitRegistryValue {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][string]$RegistryKind,
        [Parameter(Mandatory)][string]$Title,
        [Parameter(Mandatory)][string]$Prompt,
        [string]$DefaultValue = '',
        [bool]$AllowBlank = $false,
        [bool]$CreateWhenMissing = $true
    )

    $config = Get-MachineRetrofitRegistryConfig -RegistryKind $RegistryKind
    $entries = @(Get-MachineRetrofitRegistryEntries -ProjectPath $ProjectPath -RegistryKind $RegistryKind)
    $entryLines = @()
    if ($entries.Count -gt 0) {
        $entryLines = @($entries | Select-Object -First 8 | ForEach-Object { '- ' + (Get-MachineRetrofitRegistryDisplayText -Entry $_) })
    }

    $fullPrompt = $Prompt
    if (-not [string]::IsNullOrWhiteSpace($DefaultValue)) {
        $defaultEntry = Resolve-MachineRetrofitRegistryEntry -ProjectPath $ProjectPath -RegistryKind $RegistryKind -Value $DefaultValue
        $defaultDisplay = if ($null -ne $defaultEntry) { Get-MachineRetrofitRegistryDisplayText -Entry $defaultEntry } else { $DefaultValue }
        $fullPrompt += "`nLeave blank for default: $defaultDisplay"
    }
    elseif ($AllowBlank) {
        $fullPrompt += "`nLeave blank for none."
    }

    if ($entryLines.Count -gt 0) {
        $fullPrompt += "`nExisting $($config.Singular)s:`n" + ($entryLines -join "`n")
        $fullPrompt += "`nEnter an existing id/label or a new $($config.Singular) name."
    }
    else {
        $fullPrompt += "`nNo $($config.Singular)s registered yet. Enter a $($config.Singular) name to create one."
    }

    $rawValue = (Prompt-ForInput -Title $Title -Prompt $fullPrompt).Trim()
    if ([string]::IsNullOrWhiteSpace($rawValue)) {
        if (-not [string]::IsNullOrWhiteSpace($DefaultValue)) {
            return $DefaultValue
        }

        if ($AllowBlank) {
            return ''
        }

        Show-Message -Message ("{0} cancelled. Enter an existing {1} or create a new one." -f $Title, $config.Singular)
        return ''
    }

    $existingEntry = Resolve-MachineRetrofitRegistryEntry -ProjectPath $ProjectPath -RegistryKind $RegistryKind -Value $rawValue
    if ($null -ne $existingEntry) {
        return [string]$existingEntry.id
    }

    if (-not $CreateWhenMissing) {
        Show-Message -Message ("{0} cancelled. Choose an existing {1} or leave the filter blank." -f $Title, $config.Singular)
        return ''
    }

    $confirmation = (Prompt-ForInput -Title $Title -Prompt ("Create new {0} '{1}'? Type yes to create it. Leave blank to cancel." -f $config.Singular, $rawValue)).Trim()
    if ($confirmation.ToLowerInvariant() -ne 'yes') {
        Show-Message -Message ("{0} cancelled. {1} was not created." -f $Title, $config.Display)
        return ''
    }

    $notes = (Prompt-ForInput -Title $Title -Prompt ("Optional notes for {0} '{1}'. Leave blank for none." -f $config.Singular, $rawValue)).Trim()
    $createdEntry = Ensure-MachineRetrofitRegistryEntry -ProjectPath $ProjectPath -RegistryKind $RegistryKind -Label $rawValue -Notes $notes
    if ($null -eq $createdEntry) {
        Show-Message -Message ("{0} cancelled. Could not create {1}." -f $Title, $config.Singular)
        return ''
    }

    return [string]$createdEntry.id
}

function Read-MachineRetrofitTechnicalMetadata {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][string]$Title,
        [bool]$CreateWhenMissing = $true,
        [bool]$AllowBlank = $true
    )

    return @{
        component = (Read-MachineRetrofitRegistryValue -ProjectPath $ProjectPath -RegistryKind 'components' -Title $Title -Prompt 'Optional component for this record.' -AllowBlank $AllowBlank -CreateWhenMissing $CreateWhenMissing)
        board = (Read-MachineRetrofitRegistryValue -ProjectPath $ProjectPath -RegistryKind 'boards' -Title $Title -Prompt 'Optional board for this record.' -AllowBlank $AllowBlank -CreateWhenMissing $CreateWhenMissing)
        protocol = (Read-MachineRetrofitRegistryValue -ProjectPath $ProjectPath -RegistryKind 'protocols' -Title $Title -Prompt 'Optional protocol for this record.' -AllowBlank $AllowBlank -CreateWhenMissing $CreateWhenMissing)
        signal = (Read-MachineRetrofitRegistryValue -ProjectPath $ProjectPath -RegistryKind 'signals' -Title $Title -Prompt 'Optional signal for this record.' -AllowBlank $AllowBlank -CreateWhenMissing $CreateWhenMissing)
        machinePlatform = (Read-MachineRetrofitRegistryValue -ProjectPath $ProjectPath -RegistryKind 'machine-platforms' -Title $Title -Prompt 'Optional machine platform for this record.' -AllowBlank $AllowBlank -CreateWhenMissing $CreateWhenMissing)
    }
}

function Test-MachineRetrofitRegistryContainsId {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][string]$RegistryKind,
        [string]$Id
    )

    if ([string]::IsNullOrWhiteSpace($Id)) {
        return $true
    }

    $entry = Resolve-MachineRetrofitRegistryEntry -ProjectPath $ProjectPath -RegistryKind $RegistryKind -Value $Id
    return ($null -ne $entry)
}

function New-MachineRetrofitValidationIssue {
    param(
        [Parameter(Mandatory)][string]$Severity,
        [Parameter(Mandatory)][string]$Category,
        [Parameter(Mandatory)][string]$Message,
        [string]$Path = ''
    )

    return [pscustomobject]@{
        Severity = $Severity
        Category = $Category
        Message = $Message
        Path = $Path
    }
}

function Get-MachineRetrofitAllRecordEntries {
    param([Parameter(Mandatory)][string]$ProjectPath)

    $entries = @()
    $entries += @(Get-MachineRetrofitRecordEntries -DirectoryPath (Get-MachineRetrofitFindingsPath -ProjectPath $ProjectPath) -FallbackRecordType 'finding')
    $entries += @(Get-MachineRetrofitRecordEntries -DirectoryPath (Get-MachineRetrofitHypothesesPath -ProjectPath $ProjectPath) -FallbackRecordType 'hypothesis')
    $entries += @(Get-MachineRetrofitRecordEntries -DirectoryPath (Get-MachineRetrofitExperimentsPath -ProjectPath $ProjectPath) -FallbackRecordType 'experiment')
    $entries += @(Get-MachineRetrofitRecordEntries -DirectoryPath (Get-MachineRetrofitCuratedDataPath -ProjectPath $ProjectPath) -FallbackRecordType 'curated-note')
    return @($entries)
}

function Test-MachineRetrofitRecordExists {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [string]$RecordId
    )

    if ([string]::IsNullOrWhiteSpace($RecordId)) {
        return $false
    }

    foreach ($record in @(Get-MachineRetrofitAllRecordEntries -ProjectPath $ProjectPath)) {
        if ([string]$record.Id -eq [string]$RecordId) {
            return $true
        }
    }

    return $false
}

function Get-MachineRetrofitRecordIdIndex {
    param([Parameter(Mandatory)][string]$ProjectPath)

    $recordIds = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($record in @(Get-MachineRetrofitAllRecordEntries -ProjectPath $ProjectPath)) {
        $recordId = [string]$record.Id
        if (-not [string]::IsNullOrWhiteSpace($recordId)) {
            [void]$recordIds.Add($recordId)
        }
    }

    return $recordIds
}

function Assert-MachineRetrofitReferencesValid {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][string]$Title,
        [string[]]$SourceIds = @(),
        [string[]]$RelatedRecords = @(),
        [bool]$RequireSourceIds = $false,
        [string]$RequireSourceMessage = 'At least one source id is required for this record.'
    )

    $SourceIds = @($SourceIds | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) })
    $RelatedRecords = @($RelatedRecords | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) })

    if ($RequireSourceIds -and $SourceIds.Count -eq 0) {
        Show-Message -Message ("{0} cancelled. {1}" -f $Title, $RequireSourceMessage)
        return $false
    }

    $sources = @(Get-MachineRetrofitSourcesManifest -ProjectPath $ProjectPath)
    $sourceIdsIndex = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($source in $sources) {
        $sourceId = [string]$source.id
        if (-not [string]::IsNullOrWhiteSpace($sourceId)) {
            [void]$sourceIdsIndex.Add($sourceId)
        }
    }

    $missingSourceIds = @($SourceIds | Where-Object { -not $sourceIdsIndex.Contains([string]$_) })
    if ($missingSourceIds.Count -gt 0) {
        Show-Message -Message ("{0} cancelled. Unknown source ids: {1}" -f $Title, ($missingSourceIds -join ', '))
        return $false
    }

    $recordIdsIndex = Get-MachineRetrofitRecordIdIndex -ProjectPath $ProjectPath
    $missingRelatedRecords = @($RelatedRecords | Where-Object { -not $recordIdsIndex.Contains([string]$_) })
    if ($missingRelatedRecords.Count -gt 0) {
        Show-Message -Message ("{0} cancelled. Unknown related records: {1}" -f $Title, ($missingRelatedRecords -join ', '))
        return $false
    }

    return $true
}

function Get-MachineRetrofitMetadataValidationIssues {
    param([Parameter(Mandatory)][string]$ProjectPath)

    $issues = New-Object System.Collections.Generic.List[object]
    $sources = @(Get-MachineRetrofitSourcesManifest -ProjectPath $ProjectPath)
    $sourceIds = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    $sourceIdCounts = @{}
    foreach ($source in $sources) {
        $sourceId = [string]$source.id
        if (-not [string]::IsNullOrWhiteSpace($sourceId)) {
            [void]$sourceIds.Add($sourceId)
            if (-not $sourceIdCounts.ContainsKey($sourceId)) { $sourceIdCounts[$sourceId] = 0 }
            $sourceIdCounts[$sourceId]++
        }
    }

    foreach ($source in $sources) {
        $sourcePath = [string]$source.sourcePath
        $displayPath = if ([string]::IsNullOrWhiteSpace($sourcePath)) { 'data/sources.json' } else { $sourcePath }
        $sourceId = [string]$source.id
        if ([string]::IsNullOrWhiteSpace($sourceId)) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'error' -Category 'source-manifest' -Message 'Source entry is missing id.' -Path $displayPath))
        }
        elseif ($sourceIdCounts[$sourceId] -gt 1) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'error' -Category 'source-manifest' -Message ("Source manifest contains duplicate id '{0}'." -f $sourceId) -Path $displayPath))
        }
        if (-not [string]::IsNullOrWhiteSpace($sourcePath)) {
            $absoluteSourcePath = Join-Path $ProjectPath $sourcePath
            if (-not (Test-Path -LiteralPath $absoluteSourcePath -PathType Leaf)) {
                $issues.Add((New-MachineRetrofitValidationIssue -Severity 'error' -Category 'source-manifest' -Message ("Source file is missing on disk: '{0}'." -f $sourcePath) -Path $displayPath))
            }
        }
        if (-not (Test-MachineRetrofitRegistryContainsId -ProjectPath $ProjectPath -RegistryKind 'subsystems' -Id ([string]$source.subsystem))) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'warning' -Category 'source-manifest' -Message ("Source references unknown subsystem '{0}'." -f [string]$source.subsystem) -Path $displayPath))
        }
        if (-not (Test-MachineRetrofitRegistryContainsId -ProjectPath $ProjectPath -RegistryKind 'components' -Id ([string]$source.component))) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'warning' -Category 'source-manifest' -Message ("Source references unknown component '{0}'." -f [string]$source.component) -Path $displayPath))
        }
        if (-not (Test-MachineRetrofitRegistryContainsId -ProjectPath $ProjectPath -RegistryKind 'boards' -Id ([string]$source.board))) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'warning' -Category 'source-manifest' -Message ("Source references unknown board '{0}'." -f [string]$source.board) -Path $displayPath))
        }
        if (-not (Test-MachineRetrofitRegistryContainsId -ProjectPath $ProjectPath -RegistryKind 'protocols' -Id ([string]$source.protocol))) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'warning' -Category 'source-manifest' -Message ("Source references unknown protocol '{0}'." -f [string]$source.protocol) -Path $displayPath))
        }
        if (-not (Test-MachineRetrofitRegistryContainsId -ProjectPath $ProjectPath -RegistryKind 'signals' -Id ([string]$source.signal))) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'warning' -Category 'source-manifest' -Message ("Source references unknown signal '{0}'." -f [string]$source.signal) -Path $displayPath))
        }
        if (-not (Test-MachineRetrofitRegistryContainsId -ProjectPath $ProjectPath -RegistryKind 'machine-platforms' -Id ([string]$source.machinePlatform))) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'warning' -Category 'source-manifest' -Message ("Source references unknown machine platform '{0}'." -f [string]$source.machinePlatform) -Path $displayPath))
        }
    }

    $allRecords = @(Get-MachineRetrofitAllRecordEntries -ProjectPath $ProjectPath)
    $recordIds = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    $recordIdCounts = @{}
    foreach ($record in $allRecords) {
        $recordId = [string]$record.Id
        if (-not [string]::IsNullOrWhiteSpace($recordId)) {
            [void]$recordIds.Add($recordId)
            if (-not $recordIdCounts.ContainsKey($recordId)) { $recordIdCounts[$recordId] = 0 }
            $recordIdCounts[$recordId]++
        }
    }

    foreach ($record in $allRecords) {
        $relativePath = Get-MachineRetrofitRelativeProjectPath -ProjectPath $ProjectPath -TargetPath $record.FullName
        if ($null -eq $record.Metadata -or $record.Metadata.Count -eq 0) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'error' -Category 'record' -Message 'Record is missing frontmatter metadata.' -Path $relativePath))
            continue
        }

        if ([string]::IsNullOrWhiteSpace([string]$record.RecordType)) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'error' -Category 'record' -Message 'Record is missing recordType.' -Path $relativePath))
        }
        elseif ((Get-MachineRetrofitAllowedRecordTypes) -notcontains [string]$record.RecordType) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'error' -Category 'record' -Message ("Record has unsupported recordType '{0}'." -f [string]$record.RecordType) -Path $relativePath))
        }

        if ([string]::IsNullOrWhiteSpace([string]$record.Id)) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'error' -Category 'record' -Message 'Record is missing id.' -Path $relativePath))
        }
        elseif ($recordIdCounts[[string]$record.Id] -gt 1) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'error' -Category 'record' -Message ("Record id '{0}' is duplicated." -f [string]$record.Id) -Path $relativePath))
        }

        if ([string]::IsNullOrWhiteSpace([string]$record.Status)) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'error' -Category 'record' -Message 'Record is missing status.' -Path $relativePath))
        }
        elseif ((Get-MachineRetrofitAllowedStatuses) -notcontains [string]$record.Status) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'error' -Category 'record' -Message ("Record has unsupported status '{0}'." -f [string]$record.Status) -Path $relativePath))
        }

        if ([string]$record.RecordType -eq 'finding') {
            if ([string]::IsNullOrWhiteSpace([string]$record.Confidence)) {
                $issues.Add((New-MachineRetrofitValidationIssue -Severity 'warning' -Category 'record' -Message 'Finding is missing confidence.' -Path $relativePath))
            }
            elseif ((Get-MachineRetrofitAllowedConfidenceLevels) -notcontains [string]$record.Confidence) {
                $issues.Add((New-MachineRetrofitValidationIssue -Severity 'error' -Category 'record' -Message ("Finding has unsupported confidence '{0}'." -f [string]$record.Confidence) -Path $relativePath))
            }
        }

        if (-not (Test-MachineRetrofitRegistryContainsId -ProjectPath $ProjectPath -RegistryKind 'subsystems' -Id ([string]$record.Subsystem))) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'warning' -Category 'record' -Message ("Record references unknown subsystem '{0}'." -f [string]$record.Subsystem) -Path $relativePath))
        }
        if (-not (Test-MachineRetrofitRegistryContainsId -ProjectPath $ProjectPath -RegistryKind 'components' -Id ([string]$record.Component))) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'warning' -Category 'record' -Message ("Record references unknown component '{0}'." -f [string]$record.Component) -Path $relativePath))
        }
        if (-not (Test-MachineRetrofitRegistryContainsId -ProjectPath $ProjectPath -RegistryKind 'boards' -Id ([string]$record.Board))) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'warning' -Category 'record' -Message ("Record references unknown board '{0}'." -f [string]$record.Board) -Path $relativePath))
        }
        if (-not (Test-MachineRetrofitRegistryContainsId -ProjectPath $ProjectPath -RegistryKind 'protocols' -Id ([string]$record.Protocol))) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'warning' -Category 'record' -Message ("Record references unknown protocol '{0}'." -f [string]$record.Protocol) -Path $relativePath))
        }
        if (-not (Test-MachineRetrofitRegistryContainsId -ProjectPath $ProjectPath -RegistryKind 'signals' -Id ([string]$record.Signal))) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'warning' -Category 'record' -Message ("Record references unknown signal '{0}'." -f [string]$record.Signal) -Path $relativePath))
        }
        if (-not (Test-MachineRetrofitRegistryContainsId -ProjectPath $ProjectPath -RegistryKind 'machine-platforms' -Id ([string]$record.MachinePlatform))) {
            $issues.Add((New-MachineRetrofitValidationIssue -Severity 'warning' -Category 'record' -Message ("Record references unknown machine platform '{0}'." -f [string]$record.MachinePlatform) -Path $relativePath))
        }

        foreach ($sourceId in @($record.SourceIds)) {
            if (-not $sourceIds.Contains([string]$sourceId)) {
                $issues.Add((New-MachineRetrofitValidationIssue -Severity 'warning' -Category 'record' -Message ("Record references unknown source id '{0}'." -f [string]$sourceId) -Path $relativePath))
            }
        }
        foreach ($relatedRecordId in @($record.RelatedRecords)) {
            if (-not $recordIds.Contains([string]$relatedRecordId)) {
                $issues.Add((New-MachineRetrofitValidationIssue -Severity 'warning' -Category 'record' -Message ("Record references unknown related record '{0}'." -f [string]$relatedRecordId) -Path $relativePath))
            }
        }
    }

    return $issues.ToArray()
}

function Get-MachineRetrofitDuplicateVocabularyIssues {
    param([Parameter(Mandatory)][string]$ProjectPath)

    $issues = New-Object System.Collections.Generic.List[object]
    foreach ($registryKind in (Get-MachineRetrofitRegistryKinds)) {
        $entries = @(Get-MachineRetrofitRegistryEntries -ProjectPath $ProjectPath -RegistryKind $registryKind)
        $byId = @{}
        $byLabelSlug = @{}
        foreach ($entry in $entries) {
            $id = [string]$entry.id
            $label = [string]$entry.label
            if (-not [string]::IsNullOrWhiteSpace($id)) {
                if (-not $byId.ContainsKey($id)) { $byId[$id] = @() }
                $byId[$id] += $label
            }

            $labelSlug = Normalize-MachineRetrofitMetadataValue -Value $label
            if (-not [string]::IsNullOrWhiteSpace($labelSlug)) {
                if (-not $byLabelSlug.ContainsKey($labelSlug)) { $byLabelSlug[$labelSlug] = @() }
                $byLabelSlug[$labelSlug] += ('{0} ({1})' -f $label, $id)
            }
        }

        foreach ($key in $byId.Keys) {
            if (@($byId[$key]).Count -gt 1) {
                $issues.Add((New-MachineRetrofitValidationIssue -Severity 'warning' -Category 'duplicate-vocabulary' -Message ("Registry '{0}' contains duplicate id '{1}'." -f $registryKind, $key) -Path ("data/metadata/{0}.json" -f $registryKind)))
            }
        }
        foreach ($key in $byLabelSlug.Keys) {
            if (@($byLabelSlug[$key]).Count -gt 1) {
                $issues.Add((New-MachineRetrofitValidationIssue -Severity 'warning' -Category 'duplicate-vocabulary' -Message ("Registry '{0}' contains labels that normalize to '{1}': {2}" -f $registryKind, $key, (@($byLabelSlug[$key]) -join ', ')) -Path ("data/metadata/{0}.json" -f $registryKind)))
            }
        }
    }

    return $issues.ToArray()
}

function Get-MachineRetrofitSubsystemRegistry {
    param([Parameter(Mandatory)][string]$ProjectPath)

    Initialize-MachineRetrofitWorkflowPaths -ProjectPath $ProjectPath
    $registryPath = Get-MachineRetrofitSubsystemRegistryPath -ProjectPath $ProjectPath
    $raw = Get-Content -LiteralPath $registryPath -Raw
    if ([string]::IsNullOrWhiteSpace($raw)) { return @() }

    try { $parsed = $raw | ConvertFrom-Json } catch { return @() }
    if ($null -eq $parsed) { return @() }
    if ($parsed -is [System.Array]) { return @($parsed) }
    return @($parsed)
}

function Save-MachineRetrofitSubsystemRegistry {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][object[]]$Entries
    )

    $registryPath = Get-MachineRetrofitSubsystemRegistryPath -ProjectPath $ProjectPath
    Write-JsonFile -Path $registryPath -InputObject @($Entries)
}

function Get-MachineRetrofitSubsystemDisplayText {
    param([AllowNull()]$Entry)

    if ($null -eq $Entry) {
        return ''
    }

    $id = [string]$Entry.id
    $label = [string]$Entry.label
    if ([string]::IsNullOrWhiteSpace($label)) {
        return $id
    }

    return '{0} ({1})' -f $label, $id
}

function Resolve-MachineRetrofitSubsystemEntry {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [string]$Value
    )

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return $null
    }

    $normalizedValue = Normalize-MachineRetrofitMetadataValue -Value $Value
    $entries = @(Get-MachineRetrofitSubsystemRegistry -ProjectPath $ProjectPath)
    foreach ($entry in $entries) {
        if ($normalizedValue -eq ([string]$entry.id)) {
            return $entry
        }

        $entryLabelSlug = Normalize-MachineRetrofitMetadataValue -Value ([string]$entry.label)
        if (-not [string]::IsNullOrWhiteSpace($entryLabelSlug) -and $normalizedValue -eq $entryLabelSlug) {
            return $entry
        }
    }

    return $null
}

function Ensure-MachineRetrofitSubsystemEntry {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][string]$Label,
        [string]$Notes = ''
    )

    $normalizedId = Normalize-MachineRetrofitMetadataValue -Value $Label
    if ([string]::IsNullOrWhiteSpace($normalizedId)) {
        return $null
    }

    $existingEntry = Resolve-MachineRetrofitSubsystemEntry -ProjectPath $ProjectPath -Value $normalizedId
    if ($null -ne $existingEntry) {
        return $existingEntry
    }

    $entries = @(Get-MachineRetrofitSubsystemRegistry -ProjectPath $ProjectPath)
    $newEntry = [pscustomobject]@{
        id = $normalizedId
        label = $Label.Trim()
        notes = $Notes.Trim()
    }

    $entries += $newEntry
    $entries = @($entries | Sort-Object label, id)
    Save-MachineRetrofitSubsystemRegistry -ProjectPath $ProjectPath -Entries $entries
    return $newEntry
}

function Read-MachineRetrofitSubsystemValue {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][string]$Title,
        [Parameter(Mandatory)][string]$Prompt,
        [string]$DefaultValue = '',
        [bool]$AllowBlank = $false,
        [bool]$CreateWhenMissing = $true
    )

    $entries = @(Get-MachineRetrofitSubsystemRegistry -ProjectPath $ProjectPath)
    $entryLines = @()
    if ($entries.Count -gt 0) {
        $entryLines = @($entries | Select-Object -First 8 | ForEach-Object { '- ' + (Get-MachineRetrofitSubsystemDisplayText -Entry $_) })
    }

    $fullPrompt = $Prompt
    if (-not [string]::IsNullOrWhiteSpace($DefaultValue)) {
        $defaultEntry = Resolve-MachineRetrofitSubsystemEntry -ProjectPath $ProjectPath -Value $DefaultValue
        $defaultDisplay = if ($null -ne $defaultEntry) { Get-MachineRetrofitSubsystemDisplayText -Entry $defaultEntry } else { $DefaultValue }
        $fullPrompt += "`nLeave blank for default: $defaultDisplay"
    }
    elseif ($AllowBlank) {
        $fullPrompt += "`nLeave blank for none."
    }

    if ($entryLines.Count -gt 0) {
        $fullPrompt += "`nExisting subsystems:`n" + ($entryLines -join "`n")
        $fullPrompt += "`nEnter an existing id/label or a new subsystem name."
    }
    else {
        $fullPrompt += "`nNo subsystems registered yet. Enter a subsystem name to create one."
    }

    $rawValue = (Prompt-ForInput -Title $Title -Prompt $fullPrompt).Trim()
    if ([string]::IsNullOrWhiteSpace($rawValue)) {
        if (-not [string]::IsNullOrWhiteSpace($DefaultValue)) {
            return $DefaultValue
        }

        if ($AllowBlank) {
            return ''
        }

        Show-Message -Message ("{0} cancelled. Enter an existing subsystem or create a new one." -f $Title)
        return ''
    }

    $existingEntry = Resolve-MachineRetrofitSubsystemEntry -ProjectPath $ProjectPath -Value $rawValue
    if ($null -ne $existingEntry) {
        return [string]$existingEntry.id
    }

    if (-not $CreateWhenMissing) {
        Show-Message -Message ("{0} cancelled. Choose an existing subsystem or leave the filter blank." -f $Title)
        return ''
    }

    $confirmation = (Prompt-ForInput -Title $Title -Prompt ("Create new subsystem '{0}'? Type yes to create it. Leave blank to cancel." -f $rawValue)).Trim()
    if ($confirmation.ToLowerInvariant() -ne 'yes') {
        Show-Message -Message ("{0} cancelled. Subsystem was not created." -f $Title)
        return ''
    }

    $notes = (Prompt-ForInput -Title $Title -Prompt ("Optional notes for subsystem '{0}'. Leave blank for none." -f $rawValue)).Trim()
    $createdEntry = Ensure-MachineRetrofitSubsystemEntry -ProjectPath $ProjectPath -Label $rawValue -Notes $notes
    if ($null -eq $createdEntry) {
        Show-Message -Message ("{0} cancelled. Could not create subsystem." -f $Title)
        return ''
    }

    return [string]$createdEntry.id
}

function Get-MachineRetrofitAllowedRecordTypes {
    return @('finding', 'hypothesis', 'experiment', 'curated-note')
}

function Get-MachineRetrofitAllowedStatuses {
    return @('active', 'open', 'superseded', 'archived')
}

function Get-MachineRetrofitAllowedConfidenceLevels {
    return @('low', 'medium', 'high')
}

function Resolve-MachineRetrofitControlledValue {
    param(
        [string]$Value,
        [string[]]$AllowedValues,
        [string]$Fallback = ''
    )

    $normalizedValue = Normalize-MachineRetrofitMetadataValue -Value $Value -Fallback $Fallback
    if ([string]::IsNullOrWhiteSpace($normalizedValue)) {
        return ''
    }

    if ($AllowedValues -contains $normalizedValue) {
        return $normalizedValue
    }

    return ''
}

function Read-MachineRetrofitControlledValue {
    param(
        [Parameter(Mandatory)][string]$Title,
        [Parameter(Mandatory)][string]$Prompt,
        [Parameter(Mandatory)][string[]]$AllowedValues,
        [string]$DefaultValue = ''
    )

    $allowedDisplay = $AllowedValues -join ', '
    $fullPrompt = "{0}`nAllowed values: {1}" -f $Prompt, $allowedDisplay
    if (-not [string]::IsNullOrWhiteSpace($DefaultValue)) {
        $fullPrompt += "`nLeave blank for default: $DefaultValue"
    }

    $rawValue = (Prompt-ForInput -Title $Title -Prompt $fullPrompt).Trim()
    if ([string]::IsNullOrWhiteSpace($rawValue)) {
        if ([string]::IsNullOrWhiteSpace($DefaultValue)) {
            return ''
        }

        return $DefaultValue
    }

    $resolved = Resolve-MachineRetrofitControlledValue -Value $rawValue -AllowedValues $AllowedValues
    if ([string]::IsNullOrWhiteSpace($resolved)) {
        $null = Show-Message -Message ("{0} cancelled. Allowed values: {1}" -f $Title, $allowedDisplay)
        return ''
    }

    return $resolved
}

function Get-MachineRetrofitUniqueDestinationPath {
    param(
        [Parameter(Mandatory)][string]$DirectoryPath,
        [Parameter(Mandatory)][string]$FileName
    )

    Ensure-DirectoryExists -Path $DirectoryPath
    $candidatePath = Join-Path $DirectoryPath $FileName
    if (-not (Test-Path -LiteralPath $candidatePath)) { return $candidatePath }

    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($FileName)
    $extension = [System.IO.Path]::GetExtension($FileName)
    $counter = 2
    do {
        $candidatePath = Join-Path $DirectoryPath ('{0}-{1}{2}' -f $baseName, $counter, $extension)
        $counter++
    } while (Test-Path -LiteralPath $candidatePath)

    return $candidatePath
}

function New-MachineRetrofitTimestampToken {
    return Get-Date -Format 'yyyyMMddHHmmssfff'
}

function Get-MachineRetrofitRelativeProjectPath {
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

function Resolve-MachineRetrofitProjectFileInput {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][string]$InputPath,
        [string]$DefaultDirectory = ''
    )

    $candidate = $InputPath.Trim()
    if ([string]::IsNullOrWhiteSpace($candidate)) { return '' }
    if ([System.IO.Path]::IsPathRooted($candidate)) { return [System.IO.Path]::GetFullPath($candidate) }

    if (-not [string]::IsNullOrWhiteSpace($DefaultDirectory)) {
        $defaultCandidate = Join-Path $DefaultDirectory $candidate
        if (Test-Path -LiteralPath $defaultCandidate) {
            return [System.IO.Path]::GetFullPath($defaultCandidate)
        }
    }

    return [System.IO.Path]::GetFullPath((Join-Path $ProjectPath $candidate))
}

function Test-MachineRetrofitPathWithinRoot {
    param(
        [Parameter(Mandatory)][string]$RootPath,
        [Parameter(Mandatory)][string]$TargetPath
    )

    try {
        $rootFull = [System.IO.Path]::GetFullPath($RootPath)
        $targetFull = [System.IO.Path]::GetFullPath($TargetPath)
        $comparison = [System.StringComparison]::OrdinalIgnoreCase
        $rootWithSeparator = if ($rootFull.EndsWith([System.IO.Path]::DirectorySeparatorChar) -or $rootFull.EndsWith([System.IO.Path]::AltDirectorySeparatorChar)) {
            $rootFull
        }
        else {
            $rootFull + [System.IO.Path]::DirectorySeparatorChar
        }

        return ($targetFull.Equals($rootFull, $comparison) -or $targetFull.StartsWith($rootWithSeparator, $comparison))
    }
    catch {
        return $false
    }
}

function Get-MachineRetrofitManifestStatusSummary {
    param([AllowNull()][object[]]$Entries)

    if ($null -eq $Entries) { $Entries = @() }
    $counts = @{
        raw = 0
        extracted = 0
        curated = 0
        'review-needed' = 0
        chunked = 0
    }

    foreach ($entry in $Entries) {
        $status = [string]$entry.status
        if ($counts.ContainsKey($status)) { $counts[$status]++ }
    }

    return $counts
}

function Update-MachineRetrofitProjectContextSummary {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [string]$Activity = ''
    )

    $contextPath = Get-MachineRetrofitContextPath -ProjectPath $ProjectPath
    if (-not (Test-Path -LiteralPath $contextPath -PathType Leaf)) { return }

    $entries = @(Get-MachineRetrofitSourcesManifest -ProjectPath $ProjectPath)
    $counts = Get-MachineRetrofitManifestStatusSummary -Entries $entries
    $findingsCount = @(Get-ChildItem -LiteralPath (Get-MachineRetrofitFindingsPath -ProjectPath $ProjectPath) -File -ErrorAction SilentlyContinue).Count
    $hypothesesCount = @(Get-ChildItem -LiteralPath (Get-MachineRetrofitHypothesesPath -ProjectPath $ProjectPath) -File -ErrorAction SilentlyContinue).Count
    $experimentsCount = @(Get-ChildItem -LiteralPath (Get-MachineRetrofitExperimentsPath -ProjectPath $ProjectPath) -File -ErrorAction SilentlyContinue).Count
    $lastUpdated = Get-Date -Format 'yyyy-MM-dd'

    $content = Get-Content -LiteralPath $contextPath -Raw
    $content = [regex]::Replace($content, '(?m)^Last updated: .*$', ('Last updated: {0}' -f $lastUpdated))
    $content = [regex]::Replace($content, '(?m)^Sources loaded: .*$', ('Sources loaded: {0} total (raw: {1}, extracted: {2}, curated: {3}, chunked: {4}, review-needed: {5})' -f $entries.Count, $counts['raw'], $counts['extracted'], $counts['curated'], $counts['chunked'], $counts['review-needed']))
    $content = [regex]::Replace($content, '(?m)^Open hypotheses: .*$', ('Open hypotheses: {0}' -f $hypothesesCount))
    $content = [regex]::Replace($content, '(?m)^Validated findings: .*$', ('Validated findings: {0}' -f $findingsCount))
    $content = [regex]::Replace($content, '(?m)^Pending experiments: .*$', ('Pending experiments: {0}' -f $experimentsCount))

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

function Get-MachineRetrofitMatchingRecordNames {
    param(
        [Parameter(Mandatory)][string]$DirectoryPath,
        [string]$Focus = ''
    )

    $files = @(Get-ChildItem -LiteralPath $DirectoryPath -File -ErrorAction SilentlyContinue | Sort-Object Name)
    if ([string]::IsNullOrWhiteSpace($Focus)) {
        return @($files | Select-Object -ExpandProperty Name)
    }

    $escapedFocus = [regex]::Escape($Focus)
    $matches = @()
    foreach ($file in $files) {
        $content = ''
        try {
            $content = Get-Content -LiteralPath $file.FullName -Raw
        }
        catch {
            $content = ''
        }

        if ($file.Name -match $escapedFocus -or $content -match $escapedFocus) {
            $matches += $file.Name
        }
    }

    return @($matches)
}

function Get-MachineRetrofitConfidenceRank {
    param([string]$Confidence)

    $normalized = Resolve-MachineRetrofitControlledValue -Value $Confidence -AllowedValues (Get-MachineRetrofitAllowedConfidenceLevels)
    switch ($normalized) {
        'low' { return 1 }
        'medium' { return 2 }
        'high' { return 3 }
        default { return 0 }
    }
}

function Get-MachineRetrofitRecordIdFromPath {
    param([Parameter(Mandatory)][string]$Path)

    return ConvertTo-MachineRetrofitSlug -Value ([System.IO.Path]::GetFileNameWithoutExtension($Path)) -Fallback 'record'
}

function ConvertFrom-MachineRetrofitFrontmatter {
    param([string]$Content)

    if ([string]::IsNullOrWhiteSpace($Content)) {
        return $null
    }

    $normalized = $Content -replace "`r`n", "`n"
    if (-not $normalized.StartsWith("---`n")) {
        return $null
    }

    $endMarkerIndex = $normalized.IndexOf("`n---`n", 4, [System.StringComparison]::Ordinal)
    if ($endMarkerIndex -lt 0) {
        return $null
    }

    $block = $normalized.Substring(4, $endMarkerIndex - 4)
    $result = @{}
    $currentKey = ''
    foreach ($line in ($block -split "`n")) {
        $trimmedLine = $line.Trim()
        if ([string]::IsNullOrWhiteSpace($trimmedLine) -or $trimmedLine.StartsWith('#')) {
            continue
        }

        if ($line -match '^([A-Za-z0-9]+):\s*\[\]\s*$') {
            $currentKey = $matches[1]
            $result[$currentKey] = @()
            continue
        }

        if ($line -match '^([A-Za-z0-9]+):\s*(.*)$') {
            $currentKey = $matches[1]
            $rawValue = $matches[2].Trim()
            if ([string]::IsNullOrWhiteSpace($rawValue)) {
                $result[$currentKey] = @()
            }
            else {
                if ($rawValue.StartsWith('[') -and $rawValue.EndsWith(']')) {
                    $listValues = New-Object System.Collections.Generic.List[string]
                    foreach ($segment in @($rawValue.Substring(1, $rawValue.Length - 2).Split(',') | ForEach-Object { $_.Trim() })) {
                        if ([string]::IsNullOrWhiteSpace($segment)) {
                            continue
                        }

                        $segmentValue = $segment
                        if (($segmentValue.StartsWith("'") -and $segmentValue.EndsWith("'") -and $segmentValue.Length -ge 2) -or ($segmentValue.StartsWith('"') -and $segmentValue.EndsWith('"') -and $segmentValue.Length -ge 2)) {
                            $segmentValue = $segmentValue.Substring(1, $segmentValue.Length - 2)
                        }
                        $segmentValue = $segmentValue.Replace("''", "'").Replace('\"', '"')
                        $listValues.Add($segmentValue)
                    }
                    $result[$currentKey] = $listValues.ToArray()
                }
                else {
                    if (($rawValue.StartsWith("'") -and $rawValue.EndsWith("'") -and $rawValue.Length -ge 2) -or ($rawValue.StartsWith('"') -and $rawValue.EndsWith('"') -and $rawValue.Length -ge 2)) {
                        $rawValue = $rawValue.Substring(1, $rawValue.Length - 2)
                    }
                    $rawValue = $rawValue.Replace("''", "'").Replace('\"', '"')
                    $result[$currentKey] = $rawValue
                }
            }
            continue
        }

        if ($line -match '^\s*-\s*(.*)$' -and -not [string]::IsNullOrWhiteSpace($currentKey)) {
            $rawValue = $matches[1].Trim()
            if (($rawValue.StartsWith("'") -and $rawValue.EndsWith("'") -and $rawValue.Length -ge 2) -or ($rawValue.StartsWith('"') -and $rawValue.EndsWith('"') -and $rawValue.Length -ge 2)) {
                $rawValue = $rawValue.Substring(1, $rawValue.Length - 2)
            }
            $rawValue = $rawValue.Replace("''", "'").Replace('\"', '"')

            if (-not ($result[$currentKey] -is [System.Collections.IList])) {
                $result[$currentKey] = @()
            }
            $result[$currentKey] += $rawValue
        }
    }

    return $result
}

function Get-MachineRetrofitRecordEntries {
    param(
        [Parameter(Mandatory)][string]$DirectoryPath,
        [string]$FallbackRecordType = ''
    )

    $entries = @()
    $files = @(Get-ChildItem -LiteralPath $DirectoryPath -File -Filter *.md -ErrorAction SilentlyContinue | Sort-Object Name)
    foreach ($file in $files) {
        $content = ''
        try {
            $content = Get-Content -LiteralPath $file.FullName -Raw
        }
        catch {
            $content = ''
        }

        $metadata = ConvertFrom-MachineRetrofitFrontmatter -Content $content
        if ($null -eq $metadata) {
            $metadata = @{}
        }

        $recordId = Get-MachineRetrofitRecordIdFromPath -Path $file.FullName
        $recordType = if ($metadata.ContainsKey('recordType')) { [string]$metadata.recordType } else { $FallbackRecordType }
        $subsystem = if ($metadata.ContainsKey('subsystem')) { [string]$metadata.subsystem } else { '' }
        $status = if ($metadata.ContainsKey('status')) { [string]$metadata.status } else { '' }
        $confidence = if ($metadata.ContainsKey('confidence')) { [string]$metadata.confidence } else { '' }
        $component = if ($metadata.ContainsKey('component')) { [string]$metadata.component } else { '' }
        $board = if ($metadata.ContainsKey('board')) { [string]$metadata.board } else { '' }
        $protocol = if ($metadata.ContainsKey('protocol')) { [string]$metadata.protocol } else { '' }
        $signal = if ($metadata.ContainsKey('signal')) { [string]$metadata.signal } else { '' }
        $machinePlatform = if ($metadata.ContainsKey('machinePlatform')) { [string]$metadata.machinePlatform } else { '' }
        $title = if ($metadata.ContainsKey('title')) { [string]$metadata.title } else { [System.IO.Path]::GetFileNameWithoutExtension($file.Name) }
        $tags = if ($metadata.ContainsKey('tags')) { @($metadata.tags) } else { @() }
        $sourceIds = if ($metadata.ContainsKey('sourceIds')) { @($metadata.sourceIds) } else { @() }
        $relatedRecords = if ($metadata.ContainsKey('relatedRecords')) { @($metadata.relatedRecords) } else { @() }

        $entries += [pscustomobject]@{
            Id = $recordId
            Name = $file.Name
            FullName = $file.FullName
            Title = $title
            RecordType = $recordType
            Subsystem = $subsystem
            Status = $status
            Confidence = $confidence
            Component = $component
            Board = $board
            Protocol = $protocol
            Signal = $signal
            MachinePlatform = $machinePlatform
            Tags = $tags
            SourceIds = $sourceIds
            RelatedRecords = $relatedRecords
            Metadata = $metadata
            Content = $content
        }
    }

    return @($entries)
}

function Test-MachineRetrofitRecordMatchesFocus {
    param(
        [Parameter(Mandatory)]$Record,
        [string]$Focus
    )

    if ([string]::IsNullOrWhiteSpace($Focus)) {
        return $true
    }

    $escapedFocus = [regex]::Escape($Focus)
    $normalizedFocus = Normalize-MachineRetrofitMetadataValue -Value $Focus
    if (-not [string]::IsNullOrWhiteSpace($normalizedFocus)) {
        if ($normalizedFocus -eq ([string]$Record.Subsystem)) { return $true }
        if ($normalizedFocus -eq ([string]$Record.RecordType)) { return $true }
        if ($normalizedFocus -eq ([string]$Record.Confidence)) { return $true }
        if ($normalizedFocus -eq ([string]$Record.Component)) { return $true }
        if ($normalizedFocus -eq ([string]$Record.Board)) { return $true }
        if ($normalizedFocus -eq ([string]$Record.Protocol)) { return $true }
        if ($normalizedFocus -eq ([string]$Record.Signal)) { return $true }
        if ($normalizedFocus -eq ([string]$Record.MachinePlatform)) { return $true }
        if (@($Record.Tags) -contains $normalizedFocus) { return $true }
        if (@($Record.RelatedRecords) -contains $normalizedFocus) { return $true }
        if (@($Record.SourceIds) -contains $normalizedFocus) { return $true }
    }

    if ([string]$Record.Title -match $escapedFocus) { return $true }
    if ([string]$Record.Name -match $escapedFocus) { return $true }
    if ([string]$Record.Content -match $escapedFocus) { return $true }
    return $false
}

function New-MachineRetrofitRecordFile {
    param(
        [Parameter(Mandatory)][string]$DirectoryPath,
        [Parameter(Mandatory)][string]$Title,
        [Parameter(Mandatory)][string]$Template
    )

    Ensure-DirectoryExists -Path $DirectoryPath
    $slug = ConvertTo-MachineRetrofitSlug -Value $Title -Fallback 'record'
    $path = Get-MachineRetrofitUniqueDestinationPath -DirectoryPath $DirectoryPath -FileName ("{0}.md" -f $slug)
    Write-TextFile -Path $path -Value $Template
    return $path
}

function ConvertTo-MachineRetrofitYamlScalar {
    param([string]$Value)

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return "''"
    }

    $escaped = $Value.Replace("'", "''")
    return "'$escaped'"
}

function ConvertTo-MachineRetrofitYamlListLines {
    param([string[]]$Values)

    if ($null -eq $Values -or $Values.Count -eq 0) {
        return @()
    }

    $lines = @()
    foreach ($value in $Values) {
        $lines += ('  - {0}' -f (ConvertTo-MachineRetrofitYamlScalar -Value $value))
    }

    return $lines
}

function New-MachineRetrofitMetadataBlock {
    param(
        [Parameter(Mandatory)][string]$RecordType,
        [Parameter(Mandatory)][string]$Title,
        [Parameter(Mandatory)][string]$Status,
        [Parameter(Mandatory)][string]$Subsystem,
        [string]$Updated,
        [string]$Confidence = '',
        [string]$Component = '',
        [string]$Board = '',
        [string]$Protocol = '',
        [string]$Signal = '',
        [string]$MachinePlatform = '',
        [string[]]$SourceIds = @(),
        [string[]]$RelatedRecords = @(),
        [string[]]$Tags = @()
    )

    $rawRecordType = $RecordType
    $RecordType = Resolve-MachineRetrofitControlledValue -Value $RecordType -AllowedValues (Get-MachineRetrofitAllowedRecordTypes)
    if ([string]::IsNullOrWhiteSpace($RecordType)) {
        throw "Unsupported machine retrofit recordType: $rawRecordType"
    }

    $rawStatus = $Status
    $Status = Resolve-MachineRetrofitControlledValue -Value $Status -AllowedValues (Get-MachineRetrofitAllowedStatuses)
    if ([string]::IsNullOrWhiteSpace($Status)) {
        throw "Unsupported machine retrofit status: $rawStatus"
    }

    $Subsystem = Normalize-MachineRetrofitMetadataValue -Value $Subsystem -Fallback 'general'
    if (-not [string]::IsNullOrWhiteSpace($Confidence)) {
        $rawConfidence = $Confidence
        $Confidence = Resolve-MachineRetrofitControlledValue -Value $Confidence -AllowedValues (Get-MachineRetrofitAllowedConfidenceLevels)
        if ([string]::IsNullOrWhiteSpace($Confidence)) {
            throw "Unsupported machine retrofit confidence: $rawConfidence"
        }
    }
    $Component = Normalize-MachineRetrofitMetadataValue -Value $Component
    $Board = Normalize-MachineRetrofitMetadataValue -Value $Board
    $Protocol = Normalize-MachineRetrofitMetadataValue -Value $Protocol
    $Signal = Normalize-MachineRetrofitMetadataValue -Value $Signal
    $MachinePlatform = Normalize-MachineRetrofitMetadataValue -Value $MachinePlatform
    $SourceIds = @(Normalize-MachineRetrofitSourceIdList -Values $SourceIds)
    $RelatedRecords = @(Normalize-MachineRetrofitRecordReferenceList -Values $RelatedRecords)
    $Tags = @(Normalize-MachineRetrofitMetadataList -Values $Tags -Fallback 'tag')

    if ([string]::IsNullOrWhiteSpace($Updated)) {
        $Updated = Get-Date -Format 'yyyy-MM-dd'
    }

    $lines = @(
        '---'
        ('recordType: {0}' -f (ConvertTo-MachineRetrofitYamlScalar -Value $RecordType))
        ('title: {0}' -f (ConvertTo-MachineRetrofitYamlScalar -Value $Title))
        ('status: {0}' -f (ConvertTo-MachineRetrofitYamlScalar -Value $Status))
        ('subsystem: {0}' -f (ConvertTo-MachineRetrofitYamlScalar -Value $Subsystem))
    )

    if (-not [string]::IsNullOrWhiteSpace($Confidence)) {
        $lines += ('confidence: {0}' -f (ConvertTo-MachineRetrofitYamlScalar -Value $Confidence))
    }
    if (-not [string]::IsNullOrWhiteSpace($Component)) {
        $lines += ('component: {0}' -f (ConvertTo-MachineRetrofitYamlScalar -Value $Component))
    }
    if (-not [string]::IsNullOrWhiteSpace($Board)) {
        $lines += ('board: {0}' -f (ConvertTo-MachineRetrofitYamlScalar -Value $Board))
    }
    if (-not [string]::IsNullOrWhiteSpace($Protocol)) {
        $lines += ('protocol: {0}' -f (ConvertTo-MachineRetrofitYamlScalar -Value $Protocol))
    }
    if (-not [string]::IsNullOrWhiteSpace($Signal)) {
        $lines += ('signal: {0}' -f (ConvertTo-MachineRetrofitYamlScalar -Value $Signal))
    }
    if (-not [string]::IsNullOrWhiteSpace($MachinePlatform)) {
        $lines += ('machinePlatform: {0}' -f (ConvertTo-MachineRetrofitYamlScalar -Value $MachinePlatform))
    }

    $sourceIdLines = @(ConvertTo-MachineRetrofitYamlListLines -Values $SourceIds)
    if ($sourceIdLines.Count -eq 0) {
        $lines += 'sourceIds: []'
    }
    else {
        $lines += 'sourceIds:'
        $lines += $sourceIdLines
    }

    $relatedRecordLines = @(ConvertTo-MachineRetrofitYamlListLines -Values $RelatedRecords)
    if ($relatedRecordLines.Count -eq 0) {
        $lines += 'relatedRecords: []'
    }
    else {
        $lines += 'relatedRecords:'
        $lines += $relatedRecordLines
    }

    $tagLines = @(ConvertTo-MachineRetrofitYamlListLines -Values $Tags)
    if ($tagLines.Count -eq 0) {
        $lines += 'tags: []'
    }
    else {
        $lines += 'tags:'
        $lines += $tagLines
    }

    $lines += ('updated: {0}' -f (ConvertTo-MachineRetrofitYamlScalar -Value $Updated))
    $lines += '---'

    return ($lines -join "`r`n")
}

function Read-MachineRetrofitReferenceList {
    param(
        [Parameter(Mandatory)][string]$Title,
        [Parameter(Mandatory)][string]$Prompt
    )

    $input = (Prompt-ForInput -Title $Title -Prompt $Prompt).Trim()
    if ([string]::IsNullOrWhiteSpace($input)) {
        return @()
    }

    return @($input.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
}
