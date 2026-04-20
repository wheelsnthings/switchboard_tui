function Invoke-MachineRetrofitRegisterSource {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')

    $projectPath = [string]$Context.ProjectPath
    if ([string]::IsNullOrWhiteSpace($projectPath) -or -not (Test-Path -LiteralPath $projectPath -PathType Container)) {
        Show-Message -Message 'Register Source could not start because the project path was missing.'
        return
    }

    Initialize-MachineRetrofitWorkflowPaths -ProjectPath $projectPath
    $inboxPath = Get-MachineRetrofitInboxPath -ProjectPath $projectPath
    $inboxFiles = @()
    if (Test-Path -LiteralPath $inboxPath -PathType Container) {
        $inboxFiles = @(Get-ChildItem -LiteralPath $inboxPath -File | Sort-Object Name)
    }

    $prompt = "Enter the source file path.`nYou can enter an absolute path, a project-relative path, or a file name from inbox/."
    if ($inboxFiles.Count -gt 0) {
        $prompt += "`nInbox contains: " + (($inboxFiles | Select-Object -First 5 -ExpandProperty Name) -join ', ')
    }

    $inputPath = (Prompt-ForInput -Title 'Register Source' -Prompt $prompt).Trim()
    if ([string]::IsNullOrWhiteSpace($inputPath)) {
        if ($inboxFiles.Count -eq 1) {
            $sourcePath = $inboxFiles[0].FullName
        }
        else {
            Show-Message -Message 'Register Source cancelled. Enter a file path or a file name from inbox/.'
            return
        }
    }
    else {
        $sourcePath = Resolve-MachineRetrofitProjectFileInput -ProjectPath $projectPath -InputPath $inputPath -DefaultDirectory $inboxPath
    }

    if (-not (Test-Path -LiteralPath $sourcePath -PathType Leaf)) {
        Show-Message -Message ("Source file not found: {0}" -f $sourcePath)
        return
    }

    $sourceItem = Get-Item -LiteralPath $sourcePath
    $defaultFileName = $sourceItem.Name
    $targetFileName = (Prompt-ForInput -Title 'Register Source' -Prompt ("Destination file name in data/raw/.`nCurrent value: {0}`nLeave blank to keep current. Type normalize for a slugged name." -f $defaultFileName)).Trim()
    if ([string]::IsNullOrWhiteSpace($targetFileName)) {
        $targetFileName = $defaultFileName
    }
    elseif ($targetFileName -eq 'normalize') {
        $baseName = ConvertTo-MachineRetrofitSlug -Value ([System.IO.Path]::GetFileNameWithoutExtension($defaultFileName)) -Fallback 'source'
        $targetFileName = $baseName + [System.IO.Path]::GetExtension($defaultFileName)
    }

    if (-not (Test-ValidPathLeafName -Name $targetFileName)) {
        Show-Message -Message 'That destination file name is invalid.'
        return
    }

    $defaultOperation = if ((Normalize-DirectoryPath -Path $sourceItem.DirectoryName) -eq (Normalize-DirectoryPath -Path $inboxPath)) { 'move' } else { 'copy' }
    $operationInput = (Prompt-ForInput -Title 'Register Source' -Prompt ("Type move or copy for intake behavior.`nLeave blank for default: {0}" -f $defaultOperation)).Trim().ToLowerInvariant()
    if ([string]::IsNullOrWhiteSpace($operationInput)) {
        $operation = $defaultOperation
    }
    elseif ($operationInput -in @('move', 'copy')) {
        $operation = $operationInput
    }
    else {
        Show-Message -Message 'Register Source cancelled. Operation must be move or copy.'
        return
    }

    $sourceType = (Prompt-ForInput -Title 'Register Source' -Prompt 'Source type (manual, firmware-dump, board-photo, schematic, software-file, signal-capture, note, other). Leave blank for other.').Trim()
    $sourceType = Normalize-MachineRetrofitMetadataValue -Value $sourceType -Fallback 'other'
    $subsystem = Read-MachineRetrofitSubsystemValue `
        -ProjectPath $projectPath `
        -Title 'Register Source' `
        -Prompt 'Subsystem or focus area for this source.' `
        -AllowBlank $true
    if ($null -eq $subsystem) { $subsystem = '' }
    $technicalMetadata = Read-MachineRetrofitTechnicalMetadata -ProjectPath $projectPath -Title 'Register Source'
    $artifactKind = (Prompt-ForInput -Title 'Register Source' -Prompt 'Artifact kind (document, image, binary, capture, code, notes). Leave blank for document.').Trim()
    $artifactKind = Normalize-MachineRetrofitMetadataValue -Value $artifactKind -Fallback 'document'
    $notes = (Prompt-ForInput -Title 'Register Source' -Prompt 'Optional notes for this source record. Leave blank for none.').Trim()

    $rawDirectory = Get-MachineRetrofitRawDataPath -ProjectPath $projectPath
    $destinationPath = Get-MachineRetrofitUniqueDestinationPath -DirectoryPath $rawDirectory -FileName $targetFileName
    if ($operation -eq 'move') {
        Move-Item -LiteralPath $sourceItem.FullName -Destination $destinationPath -Force
    }
    else {
        Copy-Item -LiteralPath $sourceItem.FullName -Destination $destinationPath -Force
    }

    $entries = @(Get-MachineRetrofitSourcesManifest -ProjectPath $projectPath)
    $sourceId = Get-MachineRetrofitUniqueSourceId -ProjectPath $projectPath -BaseName ([System.IO.Path]::GetFileNameWithoutExtension($targetFileName))
    $entries += [pscustomobject]@{
        id = $sourceId
        fileName = [System.IO.Path]::GetFileName($destinationPath)
        originalLocation = $sourceItem.FullName
        sourcePath = (Get-MachineRetrofitRelativeProjectPath -ProjectPath $projectPath -TargetPath $destinationPath)
        ingestedDate = (Get-Date -Format 'yyyy-MM-dd')
        sourceType = $sourceType
        subsystem = $subsystem
        component = [string]$technicalMetadata.component
        board = [string]$technicalMetadata.board
        protocol = [string]$technicalMetadata.protocol
        signal = [string]$technicalMetadata.signal
        machinePlatform = [string]$technicalMetadata.machinePlatform
        artifactKind = $artifactKind
        status = 'raw'
        chunked = $false
        notes = $notes
    }
    Save-MachineRetrofitSourcesManifest -ProjectPath $projectPath -Entries $entries

    Update-MachineRetrofitProjectContextSummary -ProjectPath $projectPath -Activity ("Registered source {0} -> {1}" -f $sourceItem.Name, ([System.IO.Path]::GetFileName($destinationPath)))
    Show-Message -Message ("Registered source.`n`nId: {0}`nStored at: {1}`nOperation: {2}" -f $sourceId, (Get-MachineRetrofitRelativeProjectPath -ProjectPath $projectPath -TargetPath $destinationPath), $operation)
}

function Invoke-MachineRetrofitOpenInbox { param($Context) . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1'); $projectPath = [string]$Context.ProjectPath; Initialize-MachineRetrofitWorkflowPaths -ProjectPath $projectPath; Invoke-ActionById -Id 'project.browse' -Context @{ Path = (Get-MachineRetrofitInboxPath -ProjectPath $projectPath) } }
function Invoke-MachineRetrofitOpenRawData { param($Context) . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1'); $projectPath = [string]$Context.ProjectPath; Initialize-MachineRetrofitWorkflowPaths -ProjectPath $projectPath; Invoke-ActionById -Id 'project.browse' -Context @{ Path = (Get-MachineRetrofitRawDataPath -ProjectPath $projectPath) } }
function Invoke-MachineRetrofitOpenExtractedData { param($Context) . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1'); $projectPath = [string]$Context.ProjectPath; Initialize-MachineRetrofitWorkflowPaths -ProjectPath $projectPath; Invoke-ActionById -Id 'project.browse' -Context @{ Path = (Get-MachineRetrofitExtractedDataPath -ProjectPath $projectPath) } }
function Invoke-MachineRetrofitOpenCuratedData { param($Context) . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1'); $projectPath = [string]$Context.ProjectPath; Initialize-MachineRetrofitWorkflowPaths -ProjectPath $projectPath; Invoke-ActionById -Id 'project.browse' -Context @{ Path = (Get-MachineRetrofitCuratedDataPath -ProjectPath $projectPath) } }
function Invoke-MachineRetrofitOpenArchitectureNotes { param($Context) . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1'); $projectPath = [string]$Context.ProjectPath; Initialize-MachineRetrofitWorkflowPaths -ProjectPath $projectPath; Invoke-ActionById -Id 'project.browse' -Context @{ Path = (Get-MachineRetrofitArchitecturePath -ProjectPath $projectPath) } }
function Invoke-MachineRetrofitOpenInterfaceMap { param($Context) . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1'); $projectPath = [string]$Context.ProjectPath; Initialize-MachineRetrofitWorkflowPaths -ProjectPath $projectPath; Invoke-ActionById -Id 'project.browse' -Context @{ Path = (Get-MachineRetrofitInterfacesPath -ProjectPath $projectPath) } }
function Invoke-MachineRetrofitOpenReplacementDesign { param($Context) . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1'); $projectPath = [string]$Context.ProjectPath; Initialize-MachineRetrofitWorkflowPaths -ProjectPath $projectPath; Invoke-ActionById -Id 'project.browse' -Context @{ Path = (Get-MachineRetrofitReplacementDesignPath -ProjectPath $projectPath) } }

function Invoke-MachineRetrofitCurateExtractedData {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')

    $projectPath = [string]$Context.ProjectPath
    if ([string]::IsNullOrWhiteSpace($projectPath) -or -not (Test-Path -LiteralPath $projectPath -PathType Container)) {
        Show-Message -Message 'Curate Extracted Data could not start because the project path was missing.'
        return
    }

    Initialize-MachineRetrofitWorkflowPaths -ProjectPath $projectPath
    $extractedRoot = Get-MachineRetrofitExtractedDataPath -ProjectPath $projectPath
    $inputPath = (Prompt-ForInput -Title 'Curate Extracted Data' -Prompt 'Enter the extracted file or folder path. You can use a project-relative path or a path under data/extracted/.').Trim()
    if ([string]::IsNullOrWhiteSpace($inputPath)) {
        Show-Message -Message 'Curate Extracted Data cancelled.'
        return
    }

    $sourcePath = Resolve-MachineRetrofitProjectFileInput -ProjectPath $projectPath -InputPath $inputPath -DefaultDirectory $extractedRoot
    if (-not (Test-Path -LiteralPath $sourcePath)) {
        Show-Message -Message ("Extracted path not found: {0}" -f $sourcePath)
        return
    }
    if (-not (Test-MachineRetrofitPathWithinRoot -RootPath $extractedRoot -TargetPath $sourcePath)) {
        Show-Message -Message ("Curate Extracted Data only accepts files and folders from data/extracted/.`n`nSelected path: {0}" -f $sourcePath)
        return
    }

    $item = Get-Item -LiteralPath $sourcePath
    $destinationName = (Prompt-ForInput -Title 'Curate Extracted Data' -Prompt ("Destination name in data/curated/.`nCurrent value: {0}`nLeave blank to keep current." -f $item.Name)).Trim()
    if ([string]::IsNullOrWhiteSpace($destinationName)) {
        $destinationName = $item.Name
    }

    if (-not (Test-ValidPathLeafName -Name $destinationName)) {
        Show-Message -Message 'That curated destination name is invalid.'
        return
    }

    $operationInput = (Prompt-ForInput -Title 'Curate Extracted Data' -Prompt 'Type move or copy. Leave blank for default: copy.').Trim().ToLowerInvariant()
    if ([string]::IsNullOrWhiteSpace($operationInput)) {
        $operation = 'copy'
    }
    elseif ($operationInput -in @('move', 'copy')) {
        $operation = $operationInput
    }
    else {
        Show-Message -Message 'Curate Extracted Data cancelled. Operation must be move or copy.'
        return
    }

    $curatedRoot = Get-MachineRetrofitCuratedDataPath -ProjectPath $projectPath
    $destinationPath = Join-Path $curatedRoot $destinationName
    if (Test-Path -LiteralPath $destinationPath) {
        if ($item.PSIsContainer) {
            $destinationPath = Join-Path $curatedRoot ((ConvertTo-MachineRetrofitSlug -Value $destinationName -Fallback 'curated') + '-' + (Get-Date -Format 'yyyyMMddHHmmss'))
        }
        else {
            $destinationPath = Get-MachineRetrofitUniqueDestinationPath -DirectoryPath $curatedRoot -FileName $destinationName
        }
    }

    if ($item.PSIsContainer) {
        if ($operation -eq 'move') {
            Move-Item -LiteralPath $item.FullName -Destination $destinationPath -Force
        }
        else {
            Copy-Item -LiteralPath $item.FullName -Destination $destinationPath -Recurse -Force
        }
    }
    else {
        if ($operation -eq 'move') {
            Move-Item -LiteralPath $item.FullName -Destination $destinationPath -Force
        }
        else {
            Copy-Item -LiteralPath $item.FullName -Destination $destinationPath -Force
        }
    }

    $sourceIdsInput = (Prompt-ForInput -Title 'Curate Extracted Data' -Prompt 'Optional: enter source id values to mark curated (comma-separated). Leave blank to skip manifest updates.').Trim()
    if (-not [string]::IsNullOrWhiteSpace($sourceIdsInput)) {
        $targetIds = @($sourceIdsInput.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
        if ($targetIds.Count -gt 0) {
            $entries = @(Get-MachineRetrofitSourcesManifest -ProjectPath $projectPath)
            foreach ($entry in $entries) {
                if ($targetIds -contains ([string]$entry.id)) {
                    $entry.status = 'curated'
                }
            }
            Save-MachineRetrofitSourcesManifest -ProjectPath $projectPath -Entries $entries
        }
    }

    Update-MachineRetrofitProjectContextSummary -ProjectPath $projectPath -Activity ("Curated extracted data {0} -> {1}" -f $item.Name, ([System.IO.Path]::GetFileName($destinationPath)))
    Show-Message -Message ("Curated extracted data.`n`nStored at: {0}`nOperation: {1}" -f (Get-MachineRetrofitRelativeProjectPath -ProjectPath $projectPath -TargetPath $destinationPath), $operation)
}

function Invoke-MachineRetrofitCreateExtractionBatch {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')
    $projectPath = [string]$Context.ProjectPath
    if ([string]::IsNullOrWhiteSpace($projectPath) -or -not (Test-Path -LiteralPath $projectPath -PathType Container)) {
        Show-Message -Message 'Create Extraction Batch could not start because the project path was missing.'
        return
    }

    Initialize-MachineRetrofitWorkflowPaths -ProjectPath $projectPath
    $defaultBatchName = 'batch-' + (Get-Date -Format 'yyyy-MM-dd')
    $batchInput = (Prompt-ForInput -Title 'Create Extraction Batch' -Prompt ("Enter a batch name.`nLeave blank for default: {0}" -f $defaultBatchName)).Trim()
    if ([string]::IsNullOrWhiteSpace($batchInput)) { $batchInput = $defaultBatchName }

    $batchSlug = ConvertTo-MachineRetrofitSlug -Value $batchInput -Fallback 'batch'
    $batchDirectory = Join-Path (Get-MachineRetrofitExtractionBatchesPath -ProjectPath $projectPath) $batchSlug
    Ensure-DirectoryExists -Path $batchDirectory

    $entries = @(Get-MachineRetrofitSourcesManifest -ProjectPath $projectPath)
    $batchPlanPath = Join-Path (Get-MachineRetrofitPlansPath -ProjectPath $projectPath) ("extraction-batch-{0}.md" -f $batchSlug)
    $sourceLines = if ($entries.Count -eq 0) {
        '- [No sources registered yet]'
    }
    else {
        $entries | ForEach-Object {
            '- `{0}` | type: `{1}` | subsystem: `{2}` | status: `{3}` | path: `{4}`' -f ([string]$_.id), ([string]$_.sourceType), ([string]$_.subsystem), ([string]$_.status), ([string]$_.sourcePath)
        }
    }

    $content = @(
        '# Machine Retrofit Extraction Batch'
        ''
        ('Batch name: {0}' -f $batchInput)
        ('Created: {0}' -f (Get-Date -Format 'yyyy-MM-dd'))
        ('Target output folder: `{0}`' -f (Get-MachineRetrofitRelativeProjectPath -ProjectPath $projectPath -TargetPath $batchDirectory))
        ''
        '## Sources In Scope'
        ''
    ) + $sourceLines + @(
        ''
        '## Extraction Goals'
        ''
        '- Preserve source identifiers in extracted notes.'
        '- Separate direct observations from inference.'
        '- Note contradictions and unknowns explicitly.'
    )
    Write-TextFile -Path $batchPlanPath -Value ($content -join "`r`n")

    Update-MachineRetrofitProjectContextSummary -ProjectPath $projectPath -Activity ("Created extraction batch {0}" -f $batchInput)
    Show-Message -Message ("Created extraction batch.`n`nPlan: {0}`nOutput folder: {1}" -f (Get-MachineRetrofitRelativeProjectPath -ProjectPath $projectPath -TargetPath $batchPlanPath), (Get-MachineRetrofitRelativeProjectPath -ProjectPath $projectPath -TargetPath $batchDirectory))
}

function Invoke-MachineRetrofitChunkLargeSource {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')
    $projectPath = [string]$Context.ProjectPath
    Initialize-MachineRetrofitWorkflowPaths -ProjectPath $projectPath

    $sourceRef = (Prompt-ForInput -Title 'Chunk Large Source' -Prompt 'Enter a source id or source file name to prepare a chunk workspace for.').Trim()
    if ([string]::IsNullOrWhiteSpace($sourceRef)) {
        Show-Message -Message 'Chunk Large Source cancelled.'
        return
    }

    $entries = @(Get-MachineRetrofitSourcesManifest -ProjectPath $projectPath)
    $entry = $entries | Where-Object { ([string]$_.id) -eq $sourceRef -or ([string]$_.fileName) -eq $sourceRef } | Select-Object -First 1
    if ($null -eq $entry) {
        Show-Message -Message ("No source entry matched: {0}" -f $sourceRef)
        return
    }
    $registeredSourcePath = Join-Path $projectPath ([string]$entry.sourcePath)
    if ([string]::IsNullOrWhiteSpace([string]$entry.sourcePath) -or -not (Test-Path -LiteralPath $registeredSourcePath -PathType Leaf)) {
        Show-Message -Message ("Chunk Large Source could not continue because the registered source file is missing.`n`nSource id: {0}`nManifest path: {1}" -f ([string]$entry.id), ([string]$entry.sourcePath))
        return
    }

    $chunkSlug = ConvertTo-MachineRetrofitSlug -Value ([string]$entry.id) -Fallback 'chunk-workspace'
    $chunkDir = Join-Path (Get-MachineRetrofitChunksPath -ProjectPath $projectPath) $chunkSlug
    Ensure-DirectoryExists -Path $chunkDir

    $readmePath = Join-Path $chunkDir 'README.md'
    $content = @(
        '# Chunk Workspace'
        ''
        ('Source id: {0}' -f ([string]$entry.id))
        ('Source file: {0}' -f ([string]$entry.fileName))
        ('Source path: `{0}`' -f ([string]$entry.sourcePath))
        ''
        '## Purpose'
        ''
        '- Break this source into manageable chunks.'
        '- Preserve page, section, or offset references where possible.'
        '- Save chunk notes and extracted outputs in this folder.'
    ) -join "`r`n"
    Write-TextFile -Path $readmePath -Value $content

    $entry.chunked = $true
    if ([string]$entry.status -eq 'raw') {
        $entry.status = 'chunked'
    }
    Save-MachineRetrofitSourcesManifest -ProjectPath $projectPath -Entries $entries

    Update-MachineRetrofitProjectContextSummary -ProjectPath $projectPath -Activity ("Prepared chunk workspace for source {0}" -f ([string]$entry.id))
    Show-Message -Message ("Chunk workspace created at:`n`n{0}" -f (Get-MachineRetrofitRelativeProjectPath -ProjectPath $projectPath -TargetPath $chunkDir))
}

function Invoke-MachineRetrofitRecordExperiment {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')
    $projectPath = [string]$Context.ProjectPath
    Initialize-MachineRetrofitWorkflowPaths -ProjectPath $projectPath

    $title = (Prompt-ForInput -Title 'Record Experiment' -Prompt 'Experiment title.').Trim()
    if ([string]::IsNullOrWhiteSpace($title)) { Show-Message -Message 'Record Experiment cancelled.'; return }
    $subsystem = Read-MachineRetrofitSubsystemValue `
        -ProjectPath $projectPath `
        -Title 'Record Experiment' `
        -Prompt 'Subsystem or focus area for this experiment.' `
        -DefaultValue 'general'
    if ([string]::IsNullOrWhiteSpace($subsystem)) { return }
    $technicalMetadata = Read-MachineRetrofitTechnicalMetadata -ProjectPath $projectPath -Title 'Record Experiment'
    $purpose = (Prompt-ForInput -Title 'Record Experiment' -Prompt 'Purpose of this experiment.').Trim()
    $sourceIds = @(Normalize-MachineRetrofitSourceIdList -Values @(Read-MachineRetrofitReferenceList -Title 'Record Experiment' -Prompt 'Optional source ids for this experiment (comma-separated).'))
    $relatedFindingIds = @(Normalize-MachineRetrofitRecordReferenceList -Values @(Read-MachineRetrofitReferenceList -Title 'Record Experiment' -Prompt 'Optional related findings or hypotheses (file names or ids, comma-separated).'))
    $tags = @(Normalize-MachineRetrofitMetadataList -Values @(Read-MachineRetrofitReferenceList -Title 'Record Experiment' -Prompt 'Optional tags (comma-separated).') -Fallback 'tag')
    if (-not (Assert-MachineRetrofitReferencesValid -ProjectPath $projectPath -Title 'Record Experiment' -SourceIds $sourceIds -RelatedRecords $relatedFindingIds)) { return }

    $metadataBlock = New-MachineRetrofitMetadataBlock `
        -RecordType 'experiment' `
        -Title $title `
        -Status 'active' `
        -Subsystem $subsystem `
        -Component $technicalMetadata.component `
        -Board $technicalMetadata.board `
        -Protocol $technicalMetadata.protocol `
        -Signal $technicalMetadata.signal `
        -MachinePlatform $technicalMetadata.machinePlatform `
        -SourceIds $sourceIds `
        -RelatedRecords $relatedFindingIds `
        -Tags $tags

    $template = @(
        $metadataBlock
        ''
        '# Experiment'
        ''
        ('Title: {0}' -f $title)
        ('Date: {0}' -f (Get-Date -Format 'yyyy-MM-dd'))
        ('Subsystem: {0}' -f $subsystem)
        ('Component: {0}' -f $(if ([string]::IsNullOrWhiteSpace([string]$technicalMetadata.component)) { '[None]' } else { [string]$technicalMetadata.component }))
        ('Board: {0}' -f $(if ([string]::IsNullOrWhiteSpace([string]$technicalMetadata.board)) { '[None]' } else { [string]$technicalMetadata.board }))
        ('Protocol: {0}' -f $(if ([string]::IsNullOrWhiteSpace([string]$technicalMetadata.protocol)) { '[None]' } else { [string]$technicalMetadata.protocol }))
        ('Signal: {0}' -f $(if ([string]::IsNullOrWhiteSpace([string]$technicalMetadata.signal)) { '[None]' } else { [string]$technicalMetadata.signal }))
        ('Machine platform: {0}' -f $(if ([string]::IsNullOrWhiteSpace([string]$technicalMetadata.machinePlatform)) { '[None]' } else { [string]$technicalMetadata.machinePlatform }))
        ('Purpose: {0}' -f $(if ([string]::IsNullOrWhiteSpace($purpose)) { '[Not set]' } else { $purpose }))
        ('Source ids: {0}' -f $(if ($sourceIds.Count -eq 0) { '[None]' } else { $sourceIds -join ', ' }))
        ('Related records: {0}' -f $(if ($relatedFindingIds.Count -eq 0) { '[None]' } else { $relatedFindingIds -join ', ' }))
        ('Tags: {0}' -f $(if ($tags.Count -eq 0) { '[None]' } else { $tags -join ', ' }))
        ''
        '## Setup'
        ''
        '[Describe hardware, software, and evidence in use]'
        ''
        '## Steps'
        ''
        '[Record the actions taken]'
        ''
        '## Observations'
        ''
        '[Record what actually happened]'
        ''
        '## Interpretation'
        ''
        '[Separate inference from direct observation]'
        ''
        '## Follow-Up'
        ''
        '[Next actions or open questions]'
    ) -join "`r`n"

    $path = New-MachineRetrofitRecordFile -DirectoryPath (Get-MachineRetrofitExperimentsPath -ProjectPath $projectPath) -Title $title -Template $template
    Update-MachineRetrofitProjectContextSummary -ProjectPath $projectPath -Activity ("Recorded experiment {0}" -f $title)
    Show-Message -Message ("Experiment record created at:`n`n{0}" -f (Get-MachineRetrofitRelativeProjectPath -ProjectPath $projectPath -TargetPath $path))
}

function Invoke-MachineRetrofitCreateFinding {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')
    $projectPath = [string]$Context.ProjectPath
    Initialize-MachineRetrofitWorkflowPaths -ProjectPath $projectPath

    $title = (Prompt-ForInput -Title 'Create Finding' -Prompt 'Finding title.').Trim()
    if ([string]::IsNullOrWhiteSpace($title)) { Show-Message -Message 'Create Finding cancelled.'; return }
    $subsystem = Read-MachineRetrofitSubsystemValue `
        -ProjectPath $projectPath `
        -Title 'Create Finding' `
        -Prompt 'Subsystem or focus area for this finding.' `
        -DefaultValue 'general'
    if ([string]::IsNullOrWhiteSpace($subsystem)) { return }
    $technicalMetadata = Read-MachineRetrofitTechnicalMetadata -ProjectPath $projectPath -Title 'Create Finding'
    $confidence = Read-MachineRetrofitControlledValue `
        -Title 'Create Finding' `
        -Prompt 'Confidence level for this finding.' `
        -AllowedValues (Get-MachineRetrofitAllowedConfidenceLevels) `
        -DefaultValue 'medium'
    if ([string]::IsNullOrWhiteSpace($confidence)) { return }
    $sourceIds = @(Normalize-MachineRetrofitSourceIdList -Values @(Read-MachineRetrofitReferenceList -Title 'Create Finding' -Prompt 'Optional supporting source ids (comma-separated).'))
    $experimentRefs = @(Normalize-MachineRetrofitRecordReferenceList -Values @(Read-MachineRetrofitReferenceList -Title 'Create Finding' -Prompt 'Optional supporting experiments or captures (comma-separated).'))
    $tags = @(Normalize-MachineRetrofitMetadataList -Values @(Read-MachineRetrofitReferenceList -Title 'Create Finding' -Prompt 'Optional tags (comma-separated).') -Fallback 'tag')
    if (-not (Assert-MachineRetrofitReferencesValid -ProjectPath $projectPath -Title 'Create Finding' -SourceIds $sourceIds -RelatedRecords $experimentRefs -RequireSourceIds $true -RequireSourceMessage 'At least one supporting source id is required for a finding.')) { return }

    $metadataBlock = New-MachineRetrofitMetadataBlock `
        -RecordType 'finding' `
        -Title $title `
        -Status 'active' `
        -Confidence $confidence `
        -Subsystem $subsystem `
        -Component $technicalMetadata.component `
        -Board $technicalMetadata.board `
        -Protocol $technicalMetadata.protocol `
        -Signal $technicalMetadata.signal `
        -MachinePlatform $technicalMetadata.machinePlatform `
        -SourceIds $sourceIds `
        -RelatedRecords $experimentRefs `
        -Tags $tags

    $template = @(
        $metadataBlock
        ''
        '# Finding'
        ''
        ('Title: {0}' -f $title)
        ('Date: {0}' -f (Get-Date -Format 'yyyy-MM-dd'))
        ('Subsystem: {0}' -f $subsystem)
        ('Component: {0}' -f $(if ([string]::IsNullOrWhiteSpace([string]$technicalMetadata.component)) { '[None]' } else { [string]$technicalMetadata.component }))
        ('Board: {0}' -f $(if ([string]::IsNullOrWhiteSpace([string]$technicalMetadata.board)) { '[None]' } else { [string]$technicalMetadata.board }))
        ('Protocol: {0}' -f $(if ([string]::IsNullOrWhiteSpace([string]$technicalMetadata.protocol)) { '[None]' } else { [string]$technicalMetadata.protocol }))
        ('Signal: {0}' -f $(if ([string]::IsNullOrWhiteSpace([string]$technicalMetadata.signal)) { '[None]' } else { [string]$technicalMetadata.signal }))
        ('Machine platform: {0}' -f $(if ([string]::IsNullOrWhiteSpace([string]$technicalMetadata.machinePlatform)) { '[None]' } else { [string]$technicalMetadata.machinePlatform }))
        ('Confidence: {0}' -f $confidence)
        ('Source ids: {0}' -f $(if ($sourceIds.Count -eq 0) { '[None]' } else { $sourceIds -join ', ' }))
        ('Supporting records: {0}' -f $(if ($experimentRefs.Count -eq 0) { '[None]' } else { $experimentRefs -join ', ' }))
        ('Tags: {0}' -f $(if ($tags.Count -eq 0) { '[None]' } else { $tags -join ', ' }))
        ''
        '## Statement'
        ''
        '[Write the validated finding here]'
        ''
        '## Evidence'
        ''
        '- [List source ids, experiments, or captures]'
        ''
        '## Notes'
        ''
        '[Add limitations or related unknowns]'
    ) -join "`r`n"

    $path = New-MachineRetrofitRecordFile -DirectoryPath (Get-MachineRetrofitFindingsPath -ProjectPath $projectPath) -Title $title -Template $template
    Update-MachineRetrofitProjectContextSummary -ProjectPath $projectPath -Activity ("Created finding {0}" -f $title)
    Show-Message -Message ("Finding created at:`n`n{0}" -f (Get-MachineRetrofitRelativeProjectPath -ProjectPath $projectPath -TargetPath $path))
}

function Invoke-MachineRetrofitCreateHypothesis {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')
    $projectPath = [string]$Context.ProjectPath
    Initialize-MachineRetrofitWorkflowPaths -ProjectPath $projectPath

    $title = (Prompt-ForInput -Title 'Create Hypothesis' -Prompt 'Hypothesis title.').Trim()
    if ([string]::IsNullOrWhiteSpace($title)) { Show-Message -Message 'Create Hypothesis cancelled.'; return }
    $subsystem = Read-MachineRetrofitSubsystemValue `
        -ProjectPath $projectPath `
        -Title 'Create Hypothesis' `
        -Prompt 'Subsystem or focus area for this hypothesis.' `
        -DefaultValue 'general'
    if ([string]::IsNullOrWhiteSpace($subsystem)) { return }
    $technicalMetadata = Read-MachineRetrofitTechnicalMetadata -ProjectPath $projectPath -Title 'Create Hypothesis'
    $sourceIds = @(Normalize-MachineRetrofitSourceIdList -Values @(Read-MachineRetrofitReferenceList -Title 'Create Hypothesis' -Prompt 'Optional source ids connected to this hypothesis (comma-separated).'))
    $relatedRecords = @(Normalize-MachineRetrofitRecordReferenceList -Values @(Read-MachineRetrofitReferenceList -Title 'Create Hypothesis' -Prompt 'Optional related experiments or findings (comma-separated).'))
    $tags = @(Normalize-MachineRetrofitMetadataList -Values @(Read-MachineRetrofitReferenceList -Title 'Create Hypothesis' -Prompt 'Optional tags (comma-separated).') -Fallback 'tag')
    if (-not (Assert-MachineRetrofitReferencesValid -ProjectPath $projectPath -Title 'Create Hypothesis' -SourceIds $sourceIds -RelatedRecords $relatedRecords)) { return }

    $metadataBlock = New-MachineRetrofitMetadataBlock `
        -RecordType 'hypothesis' `
        -Title $title `
        -Status 'open' `
        -Subsystem $subsystem `
        -Component $technicalMetadata.component `
        -Board $technicalMetadata.board `
        -Protocol $technicalMetadata.protocol `
        -Signal $technicalMetadata.signal `
        -MachinePlatform $technicalMetadata.machinePlatform `
        -SourceIds $sourceIds `
        -RelatedRecords $relatedRecords `
        -Tags $tags

    $template = @(
        $metadataBlock
        ''
        '# Hypothesis'
        ''
        ('Title: {0}' -f $title)
        ('Date: {0}' -f (Get-Date -Format 'yyyy-MM-dd'))
        ('Subsystem: {0}' -f $subsystem)
        ('Component: {0}' -f $(if ([string]::IsNullOrWhiteSpace([string]$technicalMetadata.component)) { '[None]' } else { [string]$technicalMetadata.component }))
        ('Board: {0}' -f $(if ([string]::IsNullOrWhiteSpace([string]$technicalMetadata.board)) { '[None]' } else { [string]$technicalMetadata.board }))
        ('Protocol: {0}' -f $(if ([string]::IsNullOrWhiteSpace([string]$technicalMetadata.protocol)) { '[None]' } else { [string]$technicalMetadata.protocol }))
        ('Signal: {0}' -f $(if ([string]::IsNullOrWhiteSpace([string]$technicalMetadata.signal)) { '[None]' } else { [string]$technicalMetadata.signal }))
        ('Machine platform: {0}' -f $(if ([string]::IsNullOrWhiteSpace([string]$technicalMetadata.machinePlatform)) { '[None]' } else { [string]$technicalMetadata.machinePlatform }))
        ('Source ids: {0}' -f $(if ($sourceIds.Count -eq 0) { '[None]' } else { $sourceIds -join ', ' }))
        ('Related records: {0}' -f $(if ($relatedRecords.Count -eq 0) { '[None]' } else { $relatedRecords -join ', ' }))
        ('Tags: {0}' -f $(if ($tags.Count -eq 0) { '[None]' } else { $tags -join ', ' }))
        ''
        '## Hypothesis'
        ''
        '[Describe the current model or suspicion]'
        ''
        '## Evidence Supporting This'
        ''
        '- [List supporting references]'
        ''
        '## Evidence Missing Or Conflicting'
        ''
        '- [List gaps or contradictions]'
        ''
        '## Next Test'
        ''
        '[Describe the best next validation step]'
    ) -join "`r`n"

    $path = New-MachineRetrofitRecordFile -DirectoryPath (Get-MachineRetrofitHypothesesPath -ProjectPath $projectPath) -Title $title -Template $template
    Update-MachineRetrofitProjectContextSummary -ProjectPath $projectPath -Activity ("Created hypothesis {0}" -f $title)
    Show-Message -Message ("Hypothesis created at:`n`n{0}" -f (Get-MachineRetrofitRelativeProjectPath -ProjectPath $projectPath -TargetPath $path))
}

function Invoke-MachineRetrofitCreateCuratedNote {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')
    $projectPath = [string]$Context.ProjectPath
    Initialize-MachineRetrofitWorkflowPaths -ProjectPath $projectPath

    $title = (Prompt-ForInput -Title 'Create Curated Note' -Prompt 'Curated note title.').Trim()
    if ([string]::IsNullOrWhiteSpace($title)) { Show-Message -Message 'Create Curated Note cancelled.'; return }
    $subsystem = Read-MachineRetrofitSubsystemValue `
        -ProjectPath $projectPath `
        -Title 'Create Curated Note' `
        -Prompt 'Subsystem or focus area for this curated note.' `
        -DefaultValue 'general'
    if ([string]::IsNullOrWhiteSpace($subsystem)) { return }
    $technicalMetadata = Read-MachineRetrofitTechnicalMetadata -ProjectPath $projectPath -Title 'Create Curated Note'
    $sourceIds = @(Normalize-MachineRetrofitSourceIdList -Values @(Read-MachineRetrofitReferenceList -Title 'Create Curated Note' -Prompt 'Optional supporting source ids (comma-separated).'))
    $relatedRecords = @(Normalize-MachineRetrofitRecordReferenceList -Values @(Read-MachineRetrofitReferenceList -Title 'Create Curated Note' -Prompt 'Optional related records (comma-separated).'))
    $tags = @(Normalize-MachineRetrofitMetadataList -Values @(Read-MachineRetrofitReferenceList -Title 'Create Curated Note' -Prompt 'Optional tags (comma-separated).') -Fallback 'tag')
    if (-not (Assert-MachineRetrofitReferencesValid -ProjectPath $projectPath -Title 'Create Curated Note' -SourceIds $sourceIds -RelatedRecords $relatedRecords -RequireSourceIds $true -RequireSourceMessage 'At least one supporting source id is required for a curated note.')) { return }

    $metadataBlock = New-MachineRetrofitMetadataBlock `
        -RecordType 'curated-note' `
        -Title $title `
        -Status 'active' `
        -Subsystem $subsystem `
        -Component $technicalMetadata.component `
        -Board $technicalMetadata.board `
        -Protocol $technicalMetadata.protocol `
        -Signal $technicalMetadata.signal `
        -MachinePlatform $technicalMetadata.machinePlatform `
        -SourceIds $sourceIds `
        -RelatedRecords $relatedRecords `
        -Tags $tags

    $template = @(
        $metadataBlock
        ''
        '# Curated Note'
        ''
        ('Title: {0}' -f $title)
        ('Date: {0}' -f (Get-Date -Format 'yyyy-MM-dd'))
        ('Subsystem: {0}' -f $subsystem)
        ('Component: {0}' -f $(if ([string]::IsNullOrWhiteSpace([string]$technicalMetadata.component)) { '[None]' } else { [string]$technicalMetadata.component }))
        ('Board: {0}' -f $(if ([string]::IsNullOrWhiteSpace([string]$technicalMetadata.board)) { '[None]' } else { [string]$technicalMetadata.board }))
        ('Protocol: {0}' -f $(if ([string]::IsNullOrWhiteSpace([string]$technicalMetadata.protocol)) { '[None]' } else { [string]$technicalMetadata.protocol }))
        ('Signal: {0}' -f $(if ([string]::IsNullOrWhiteSpace([string]$technicalMetadata.signal)) { '[None]' } else { [string]$technicalMetadata.signal }))
        ('Machine platform: {0}' -f $(if ([string]::IsNullOrWhiteSpace([string]$technicalMetadata.machinePlatform)) { '[None]' } else { [string]$technicalMetadata.machinePlatform }))
        ('Source ids: {0}' -f $(if ($sourceIds.Count -eq 0) { '[None]' } else { $sourceIds -join ', ' }))
        ('Related records: {0}' -f $(if ($relatedRecords.Count -eq 0) { '[None]' } else { $relatedRecords -join ', ' }))
        ('Tags: {0}' -f $(if ($tags.Count -eq 0) { '[None]' } else { $tags -join ', ' }))
        ''
        '## Summary'
        ''
        '[Write the distilled technical summary here]'
        ''
        '## Key Details'
        ''
        '- [List the important facts or constraints]'
        ''
        '## Evidence'
        ''
        '- [List source ids, findings, experiments, or hypotheses backing this note]'
        ''
        '## Open Questions'
        ''
        '- [List unresolved items if any]'
    ) -join "`r`n"

    $path = New-MachineRetrofitRecordFile -DirectoryPath (Get-MachineRetrofitCuratedDataPath -ProjectPath $projectPath) -Title $title -Template $template
    Update-MachineRetrofitProjectContextSummary -ProjectPath $projectPath -Activity ("Created curated note {0}" -f $title)
    Show-Message -Message ("Curated note created at:`n`n{0}" -f (Get-MachineRetrofitRelativeProjectPath -ProjectPath $projectPath -TargetPath $path))
}

function Invoke-MachineRetrofitBuildReverseEngineeringContext {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')
    $projectPath = [string]$Context.ProjectPath
    Initialize-MachineRetrofitWorkflowPaths -ProjectPath $projectPath

    $focus = (Prompt-ForInput -Title 'Build Reverse Engineering Context' -Prompt 'Enter a subsystem or question focus for this context packet. Leave blank for a broad packet.').Trim()
    $subsystemFilter = Read-MachineRetrofitSubsystemValue `
        -ProjectPath $projectPath `
        -Title 'Build Reverse Engineering Context' `
        -Prompt 'Optional subsystem filter for this context packet.' `
        -AllowBlank $true `
        -CreateWhenMissing $false
    if ($null -eq $subsystemFilter) { $subsystemFilter = '' }
    $sourceIdsInput = (Prompt-ForInput -Title 'Build Reverse Engineering Context' -Prompt 'Optional source ids to force into the packet (comma-separated). Leave blank to skip.').Trim()
    $recordIdsInput = (Prompt-ForInput -Title 'Build Reverse Engineering Context' -Prompt 'Optional record ids to force into the packet (comma-separated). Leave blank to skip.').Trim()
    $includeHypothesesInput = (Prompt-ForInput -Title 'Build Reverse Engineering Context' -Prompt 'Include hypotheses? Type yes or no. Leave blank for yes.').Trim().ToLowerInvariant()
    $includeExperimentsInput = (Prompt-ForInput -Title 'Build Reverse Engineering Context' -Prompt 'Include experiments? Type yes or no. Leave blank for yes.').Trim().ToLowerInvariant()
    $activeOnlyInput = (Prompt-ForInput -Title 'Build Reverse Engineering Context' -Prompt 'Include only active/open records? Type yes or no. Leave blank for yes.').Trim().ToLowerInvariant()
    $minimumConfidence = Read-MachineRetrofitControlledValue `
        -Title 'Build Reverse Engineering Context' `
        -Prompt 'Minimum confidence for findings. Type low, medium, or high. Leave blank for no minimum.' `
        -AllowedValues (Get-MachineRetrofitAllowedConfidenceLevels)
    $technicalFilters = Read-MachineRetrofitTechnicalMetadata -ProjectPath $projectPath -Title 'Build Reverse Engineering Context' -CreateWhenMissing $false -AllowBlank $true
    $slug = ConvertTo-MachineRetrofitSlug -Value $focus -Fallback 'context'
    $normalizedSubsystemFilter = Normalize-MachineRetrofitMetadataValue -Value $subsystemFilter
    $normalizedFocus = Normalize-MachineRetrofitMetadataValue -Value $focus

    $explicitSourceIds = @()
    if (-not [string]::IsNullOrWhiteSpace($sourceIdsInput)) {
        $explicitSourceIds = @(Normalize-MachineRetrofitSourceIdList -Values @($sourceIdsInput.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }))
    }

    $explicitRecordIds = @()
    if (-not [string]::IsNullOrWhiteSpace($recordIdsInput)) {
        $explicitRecordIds = @(Normalize-MachineRetrofitRecordReferenceList -Values @($recordIdsInput.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }))
    }

    $includeHypotheses = ($includeHypothesesInput -ne 'no')
    $includeExperiments = ($includeExperimentsInput -ne 'no')
    $activeOnly = ($activeOnlyInput -ne 'no')
    $minimumConfidenceRank = Get-MachineRetrofitConfidenceRank -Confidence $minimumConfidence
    $componentFilter = [string]$technicalFilters.component
    $boardFilter = [string]$technicalFilters.board
    $protocolFilter = [string]$technicalFilters.protocol
    $signalFilter = [string]$technicalFilters.signal
    $machinePlatformFilter = [string]$technicalFilters.machinePlatform
    $hasStructuredFilters = (
        $explicitRecordIds.Count -gt 0 -or
        -not [string]::IsNullOrWhiteSpace($normalizedSubsystemFilter) -or
        -not [string]::IsNullOrWhiteSpace($componentFilter) -or
        -not [string]::IsNullOrWhiteSpace($boardFilter) -or
        -not [string]::IsNullOrWhiteSpace($protocolFilter) -or
        -not [string]::IsNullOrWhiteSpace($signalFilter) -or
        -not [string]::IsNullOrWhiteSpace($machinePlatformFilter)
    )

    $entries = @(Get-MachineRetrofitSourcesManifest -ProjectPath $projectPath)
    $sourceIndex = @{}
    foreach ($entry in $entries) {
        $sourceIndex[[string]$entry.id] = $entry
    }

    $recordEntries = @()
    $recordEntries += @(Get-MachineRetrofitRecordEntries -DirectoryPath (Get-MachineRetrofitFindingsPath -ProjectPath $projectPath) -FallbackRecordType 'finding')
    if ($includeHypotheses) {
        $recordEntries += @(Get-MachineRetrofitRecordEntries -DirectoryPath (Get-MachineRetrofitHypothesesPath -ProjectPath $projectPath) -FallbackRecordType 'hypothesis')
    }
    if ($includeExperiments) {
        $recordEntries += @(Get-MachineRetrofitRecordEntries -DirectoryPath (Get-MachineRetrofitExperimentsPath -ProjectPath $projectPath) -FallbackRecordType 'experiment')
    }
    $recordEntries += @(Get-MachineRetrofitRecordEntries -DirectoryPath (Get-MachineRetrofitCuratedDataPath -ProjectPath $projectPath) -FallbackRecordType 'curated-note')

    $selectedRecords = New-Object System.Collections.Generic.List[object]
    foreach ($record in $recordEntries) {
        $include = $true

        if ($explicitRecordIds.Count -gt 0 -and $explicitRecordIds -notcontains ([string]$record.Id)) {
            $include = $false
        }
        if ($include -and -not [string]::IsNullOrWhiteSpace($normalizedSubsystemFilter) -and $normalizedSubsystemFilter -ne ([string]$record.Subsystem)) {
            $include = $false
        }
        if ($include -and -not [string]::IsNullOrWhiteSpace($componentFilter) -and $componentFilter -ne ([string]$record.Component)) {
            $include = $false
        }
        if ($include -and -not [string]::IsNullOrWhiteSpace($boardFilter) -and $boardFilter -ne ([string]$record.Board)) {
            $include = $false
        }
        if ($include -and -not [string]::IsNullOrWhiteSpace($protocolFilter) -and $protocolFilter -ne ([string]$record.Protocol)) {
            $include = $false
        }
        if ($include -and -not [string]::IsNullOrWhiteSpace($signalFilter) -and $signalFilter -ne ([string]$record.Signal)) {
            $include = $false
        }
        if ($include -and -not [string]::IsNullOrWhiteSpace($machinePlatformFilter) -and $machinePlatformFilter -ne ([string]$record.MachinePlatform)) {
            $include = $false
        }
        if ($include -and -not [string]::IsNullOrWhiteSpace($focus) -and -not (Test-MachineRetrofitRecordMatchesFocus -Record $record -Focus $focus)) {
            $include = $false
        }
        if (-not $hasStructuredFilters -and [string]::IsNullOrWhiteSpace($focus)) {
            $include = $true
        }

        if (-not $include) {
            continue
        }

        if ($activeOnly) {
            $recordStatus = [string]$record.Status
            if ($record.RecordType -eq 'hypothesis') {
                if ($recordStatus -notin @('open', 'active')) { continue }
            }
            elseif ($recordStatus -ne 'active') {
                continue
            }
        }

        if ($record.RecordType -eq 'finding' -and $minimumConfidenceRank -gt 0) {
            $recordConfidenceRank = Get-MachineRetrofitConfidenceRank -Confidence ([string]$record.Confidence)
            if ($recordConfidenceRank -lt $minimumConfidenceRank) {
                continue
            }
        }

        $selectedRecords.Add($record)
    }

    $selectedSourceIds = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($sourceId in $explicitSourceIds) { [void]$selectedSourceIds.Add($sourceId) }
    foreach ($record in $selectedRecords) {
        foreach ($sourceId in @($record.SourceIds)) {
            if (-not [string]::IsNullOrWhiteSpace([string]$sourceId)) {
                [void]$selectedSourceIds.Add([string]$sourceId)
            }
        }
    }

    $matchingSources = New-Object System.Collections.Generic.List[object]
    foreach ($entry in $entries) {
        $entryId = [string]$entry.id
        $entrySubsystem = [string]$entry.subsystem
        $entryComponent = [string]$entry.component
        $entryBoard = [string]$entry.board
        $entryProtocol = [string]$entry.protocol
        $entrySignal = [string]$entry.signal
        $entryMachinePlatform = [string]$entry.machinePlatform
        $entryNotes = [string]$entry.notes
        $entryFileName = [string]$entry.fileName
        $includeSource = $true

        if ($selectedSourceIds.Count -gt 0 -and -not $selectedSourceIds.Contains($entryId)) {
            $includeSource = $false
        }
        if ($includeSource -and -not [string]::IsNullOrWhiteSpace($normalizedSubsystemFilter) -and $normalizedSubsystemFilter -ne $entrySubsystem) {
            $includeSource = $false
        }
        if ($includeSource -and -not [string]::IsNullOrWhiteSpace($componentFilter) -and $componentFilter -ne $entryComponent) {
            $includeSource = $false
        }
        if ($includeSource -and -not [string]::IsNullOrWhiteSpace($boardFilter) -and $boardFilter -ne $entryBoard) {
            $includeSource = $false
        }
        if ($includeSource -and -not [string]::IsNullOrWhiteSpace($protocolFilter) -and $protocolFilter -ne $entryProtocol) {
            $includeSource = $false
        }
        if ($includeSource -and -not [string]::IsNullOrWhiteSpace($signalFilter) -and $signalFilter -ne $entrySignal) {
            $includeSource = $false
        }
        if ($includeSource -and -not [string]::IsNullOrWhiteSpace($machinePlatformFilter) -and $machinePlatformFilter -ne $entryMachinePlatform) {
            $includeSource = $false
        }
        if ($includeSource -and -not [string]::IsNullOrWhiteSpace($focus)) {
            $focusMatches = (
                (-not [string]::IsNullOrWhiteSpace($normalizedFocus) -and $entrySubsystem -eq $normalizedFocus) -or
                $entryNotes -match [regex]::Escape($focus) -or
                $entryFileName -match [regex]::Escape($focus)
            )
            if (-not $focusMatches) {
                $includeSource = $false
            }
        }
        if (-not $hasStructuredFilters -and $selectedSourceIds.Count -eq 0 -and [string]::IsNullOrWhiteSpace($focus)) {
            $includeSource = $true
        }

        if ($includeSource) {
            $matchingSources.Add($entry)
        }
    }

    $findingLines = @()
    $hypothesisLines = @()
    $experimentLines = @()
    $curatedNoteLines = @()
    foreach ($record in $selectedRecords) {
        $line = '- `{0}` | title: {1} | subsystem: `{2}` | status: `{3}`' -f $record.Id, $record.Title, $record.Subsystem, $record.Status
        if (-not [string]::IsNullOrWhiteSpace([string]$record.Confidence)) {
            $line += (' | confidence: `{0}`' -f [string]$record.Confidence)
        }
        if (-not [string]::IsNullOrWhiteSpace([string]$record.Component)) {
            $line += (' | component: `{0}`' -f [string]$record.Component)
        }
        if (-not [string]::IsNullOrWhiteSpace([string]$record.Board)) {
            $line += (' | board: `{0}`' -f [string]$record.Board)
        }
        if (-not [string]::IsNullOrWhiteSpace([string]$record.Protocol)) {
            $line += (' | protocol: `{0}`' -f [string]$record.Protocol)
        }
        if (-not [string]::IsNullOrWhiteSpace([string]$record.Signal)) {
            $line += (' | signal: `{0}`' -f [string]$record.Signal)
        }
        if (-not [string]::IsNullOrWhiteSpace([string]$record.MachinePlatform)) {
            $line += (' | machine platform: `{0}`' -f [string]$record.MachinePlatform)
        }
        if (@($record.Tags).Count -gt 0) {
            $line += (' | tags: `{0}`' -f (@($record.Tags) -join ', '))
        }

        switch ([string]$record.RecordType) {
            'finding' { $findingLines += $line }
            'hypothesis' { $hypothesisLines += $line }
            'experiment' { $experimentLines += $line }
            'curated-note' { $curatedNoteLines += $line }
        }
    }

    $packetWarnings = New-Object System.Collections.Generic.List[string]
    if ($selectedRecords.Count -eq 0) {
        $packetWarnings.Add('No records matched the current focus and filters.')
    }
    if ($matchingSources.Count -eq 0) {
        $packetWarnings.Add('No sources matched the current focus and filters.')
    }

    $missingPinnedSourceIds = @($explicitSourceIds | Where-Object { -not $sourceIndex.ContainsKey($_) })
    if ($missingPinnedSourceIds.Count -gt 0) {
        $packetWarnings.Add("Pinned source ids were not found: $($missingPinnedSourceIds -join ', ')")
    }

    $recordIndex = @{}
    foreach ($record in $recordEntries) {
        $recordIndex[[string]$record.Id] = $record
    }
    $missingPinnedRecordIds = @($explicitRecordIds | Where-Object { -not $recordIndex.ContainsKey($_) })
    if ($missingPinnedRecordIds.Count -gt 0) {
        $packetWarnings.Add("Pinned record ids were not found: $($missingPinnedRecordIds -join ', ')")
    }

    $sourceLines = if ($matchingSources.Count -eq 0) {
        '- [No sources matched current filters]'
    }
    else {
        @($matchingSources | ForEach-Object {
            $line = '- `{0}` | subsystem: `{1}` | status: `{2}` | path: `{3}`' -f ([string]$_.id), ([string]$_.subsystem), ([string]$_.status), ([string]$_.sourcePath)
            if (-not [string]::IsNullOrWhiteSpace([string]$_.component)) { $line += (' | component: `{0}`' -f [string]$_.component) }
            if (-not [string]::IsNullOrWhiteSpace([string]$_.board)) { $line += (' | board: `{0}`' -f [string]$_.board) }
            if (-not [string]::IsNullOrWhiteSpace([string]$_.protocol)) { $line += (' | protocol: `{0}`' -f [string]$_.protocol) }
            if (-not [string]::IsNullOrWhiteSpace([string]$_.signal)) { $line += (' | signal: `{0}`' -f [string]$_.signal) }
            if (-not [string]::IsNullOrWhiteSpace([string]$_.machinePlatform)) { $line += (' | machine platform: `{0}`' -f [string]$_.machinePlatform) }
            $line
        })
    }
    if ($findingLines.Count -eq 0) { $findingLines = @('- [No findings matched current filters]') }
    if ($hypothesisLines.Count -eq 0) { $hypothesisLines = @('- [No hypotheses matched current filters]') }
    if ($experimentLines.Count -eq 0) { $experimentLines = @('- [No experiments matched current filters]') }
    if ($curatedNoteLines.Count -eq 0) { $curatedNoteLines = @('- [No curated notes matched current filters]') }

    $packetPath = Join-Path (Get-MachineRetrofitOutputContextPacketsPath -ProjectPath $projectPath) ("context-{0}-{1}.md" -f $slug, (New-MachineRetrofitTimestampToken))
    $content = @(
        '# Reverse Engineering Context Packet'
        ''
        ('Focus: {0}' -f $(if ([string]::IsNullOrWhiteSpace($focus)) { '[Broad packet]' } else { $focus }))
        ('Subsystem filter: {0}' -f $(if ([string]::IsNullOrWhiteSpace($subsystemFilter)) { '[None]' } else { $subsystemFilter }))
        ('Pinned source ids: {0}' -f $(if ($explicitSourceIds.Count -eq 0) { '[None]' } else { $explicitSourceIds -join ', ' }))
        ('Pinned record ids: {0}' -f $(if ($explicitRecordIds.Count -eq 0) { '[None]' } else { $explicitRecordIds -join ', ' }))
        ('Include hypotheses: {0}' -f $(if ($includeHypotheses) { 'yes' } else { 'no' }))
        ('Include experiments: {0}' -f $(if ($includeExperiments) { 'yes' } else { 'no' }))
        ('Active/open only: {0}' -f $(if ($activeOnly) { 'yes' } else { 'no' }))
        ('Minimum finding confidence: {0}' -f $(if ([string]::IsNullOrWhiteSpace($minimumConfidence)) { '[None]' } else { $minimumConfidence }))
        ('Component filter: {0}' -f $(if ([string]::IsNullOrWhiteSpace($componentFilter)) { '[None]' } else { $componentFilter }))
        ('Board filter: {0}' -f $(if ([string]::IsNullOrWhiteSpace($boardFilter)) { '[None]' } else { $boardFilter }))
        ('Protocol filter: {0}' -f $(if ([string]::IsNullOrWhiteSpace($protocolFilter)) { '[None]' } else { $protocolFilter }))
        ('Signal filter: {0}' -f $(if ([string]::IsNullOrWhiteSpace($signalFilter)) { '[None]' } else { $signalFilter }))
        ('Machine platform filter: {0}' -f $(if ([string]::IsNullOrWhiteSpace($machinePlatformFilter)) { '[None]' } else { $machinePlatformFilter }))
        ('Generated: {0}' -f (Get-Date -Format 'yyyy-MM-dd'))
        ''
        '## Packet Warnings'
        ''
    ) + $(if ($packetWarnings.Count -eq 0) { @('- [None]') } else { @($packetWarnings | ForEach-Object { '- ' + $_ }) }) + @(
        ''
        '## Sources'
        ''
    ) + $sourceLines + @(
        ''
        '## Findings'
        ''
    ) + $findingLines + @(
        ''
        '## Hypotheses'
        ''
    ) + $hypothesisLines + @(
        ''
        '## Experiments'
        ''
    ) + $experimentLines + @(
        ''
        '## Curated Notes'
        ''
    ) + $curatedNoteLines + @(
        ''
        '## Notes For AI'
        ''
        '- Separate direct evidence from inferred conclusions.'
        '- Call out contradictions and missing evidence explicitly.'
        '- Keep replacement design grounded in sources and experiments.'
    )
    Write-TextFile -Path $packetPath -Value ($content -join "`r`n")

    Show-Message -Message ("Context packet created at:`n`n{0}" -f (Get-MachineRetrofitRelativeProjectPath -ProjectPath $projectPath -TargetPath $packetPath))
}

function Invoke-MachineRetrofitValidateMetadata {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')
    $projectPath = [string]$Context.ProjectPath
    Initialize-MachineRetrofitWorkflowPaths -ProjectPath $projectPath

    $issues = @(Get-MachineRetrofitMetadataValidationIssues -ProjectPath $projectPath)
    $errorCount = @($issues | Where-Object { $_.Severity -eq 'error' }).Count
    $warningCount = @($issues | Where-Object { $_.Severity -eq 'warning' }).Count
    $reportPath = Join-Path (Get-MachineRetrofitValidationReportsPath -ProjectPath $projectPath) ("metadata-validation-{0}.md" -f (New-MachineRetrofitTimestampToken))

    $content = @(
        '# Machine Retrofit Metadata Validation Report'
        ''
        ('Generated: {0}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))
        ('Errors: {0}' -f $errorCount)
        ('Warnings: {0}' -f $warningCount)
        ''
    )

    if ($issues.Count -eq 0) {
        $content += @(
            '## Result'
            ''
            '- No metadata issues found.'
        )
    }
    else {
        $content += @(
            '## Issues'
            ''
        )
        $content += @($issues | ForEach-Object {
            $pathText = if ([string]::IsNullOrWhiteSpace([string]$_.Path)) { '[No path]' } else { [string]$_.Path }
            '- [{0}] `{1}` - {2}' -f ([string]$_.Severity).ToUpperInvariant(), $pathText, [string]$_.Message
        })
    }

    Write-TextFile -Path $reportPath -Value ($content -join "`r`n")
    Show-Message -Message ("Metadata validation report created.`n`nErrors: {0}`nWarnings: {1}`nReport: {2}" -f $errorCount, $warningCount, (Get-MachineRetrofitRelativeProjectPath -ProjectPath $projectPath -TargetPath $reportPath))
}

function Invoke-MachineRetrofitFindDuplicateVocabulary {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')
    $projectPath = [string]$Context.ProjectPath
    Initialize-MachineRetrofitWorkflowPaths -ProjectPath $projectPath

    $issues = @(Get-MachineRetrofitDuplicateVocabularyIssues -ProjectPath $projectPath)
    $reportPath = Join-Path (Get-MachineRetrofitValidationReportsPath -ProjectPath $projectPath) ("duplicate-vocabulary-{0}.md" -f (New-MachineRetrofitTimestampToken))

    $content = @(
        '# Machine Retrofit Duplicate Vocabulary Report'
        ''
        ('Generated: {0}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))
        ('Duplicate issues: {0}' -f $issues.Count)
        ''
    )

    if ($issues.Count -eq 0) {
        $content += @(
            '## Result'
            ''
            '- No duplicate vocabulary issues found.'
        )
    }
    else {
        $content += @(
            '## Issues'
            ''
        )
        $content += @($issues | ForEach-Object {
            $pathText = if ([string]::IsNullOrWhiteSpace([string]$_.Path)) { '[No path]' } else { [string]$_.Path }
            '- `{0}` - {1}' -f $pathText, [string]$_.Message
        })
    }

    Write-TextFile -Path $reportPath -Value ($content -join "`r`n")
    Show-Message -Message ("Duplicate vocabulary report created.`n`nIssues: {0}`nReport: {1}" -f $issues.Count, (Get-MachineRetrofitRelativeProjectPath -ProjectPath $projectPath -TargetPath $reportPath))
}
