
function Invoke-GeneralRegisterSource {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-helpers.ps1')

    $projectPath = [string]$Context.ProjectPath
    if ([string]::IsNullOrWhiteSpace($projectPath) -or -not (Test-Path -LiteralPath $projectPath -PathType Container)) {
        Show-Message -Message 'Register Source could not start because the project path was missing.'
        return
    }

    Initialize-GeneralWorkflowPaths -ProjectPath $projectPath
    $inboxPath = Get-GeneralInboxPath -ProjectPath $projectPath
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
        $sourcePath = Resolve-GeneralProjectFileInput -ProjectPath $projectPath -InputPath $inputPath -DefaultDirectory $inboxPath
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
        $baseName = ConvertTo-GeneralSlug -Value ([System.IO.Path]::GetFileNameWithoutExtension($defaultFileName)) -Fallback 'source'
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

    $notes = (Prompt-ForInput -Title 'Register Source' -Prompt 'Optional notes for this source record. Leave blank for none.').Trim()

    $rawDirectory = Get-GeneralRawDataPath -ProjectPath $projectPath
    $destinationPath = Get-GeneralUniqueDestinationPath -DirectoryPath $rawDirectory -FileName $targetFileName
    if ($operation -eq 'move') {
        Move-Item -LiteralPath $sourceItem.FullName -Destination $destinationPath -Force
    }
    else {
        Copy-Item -LiteralPath $sourceItem.FullName -Destination $destinationPath -Force
    }

    $entries = @(Get-GeneralSourcesManifest -ProjectPath $projectPath)
    $sourceId = '{0}-{1}' -f (Get-Date -Format 'yyyyMMddHHmmss'), (ConvertTo-GeneralSlug -Value ([System.IO.Path]::GetFileNameWithoutExtension($targetFileName)) -Fallback 'source')
    $entries += [pscustomobject]@{
        id = $sourceId
        fileName = [System.IO.Path]::GetFileName($destinationPath)
        originalLocation = $sourceItem.FullName
        sourcePath = (Get-GeneralRelativeProjectPath -ProjectPath $projectPath -TargetPath $destinationPath)
        ingestedDate = (Get-Date -Format 'yyyy-MM-dd')
        status = 'raw'
        notes = $notes
    }
    Save-GeneralSourcesManifest -ProjectPath $projectPath -Entries $entries

    Update-GeneralProjectContextSummary -ProjectPath $projectPath -Activity ("Registered source {0} -> {1}" -f $sourceItem.Name, ([System.IO.Path]::GetFileName($destinationPath)))
    Show-Message -Message ("Registered source.`n`nId: {0}`nStored at: {1}`nOperation: {2}" -f $sourceId, (Get-GeneralRelativeProjectPath -ProjectPath $projectPath -TargetPath $destinationPath), $operation)
}

function Invoke-GeneralOpenInbox {
    param($Context)
    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-helpers.ps1')
    $projectPath = [string]$Context.ProjectPath
    Initialize-GeneralWorkflowPaths -ProjectPath $projectPath
    Invoke-ActionById -Id 'project.browse' -Context @{ Path = (Get-GeneralInboxPath -ProjectPath $projectPath) }
}

function Invoke-GeneralOpenRawData {
    param($Context)
    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-helpers.ps1')
    $projectPath = [string]$Context.ProjectPath
    Initialize-GeneralWorkflowPaths -ProjectPath $projectPath
    Invoke-ActionById -Id 'project.browse' -Context @{ Path = (Get-GeneralRawDataPath -ProjectPath $projectPath) }
}

function Invoke-GeneralOpenExtractedData {
    param($Context)
    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-helpers.ps1')
    $projectPath = [string]$Context.ProjectPath
    Initialize-GeneralWorkflowPaths -ProjectPath $projectPath
    Invoke-ActionById -Id 'project.browse' -Context @{ Path = (Get-GeneralExtractedDataPath -ProjectPath $projectPath) }
}

function Invoke-GeneralOpenCuratedData {
    param($Context)
    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-helpers.ps1')
    $projectPath = [string]$Context.ProjectPath
    Initialize-GeneralWorkflowPaths -ProjectPath $projectPath
    Invoke-ActionById -Id 'project.browse' -Context @{ Path = (Get-GeneralCuratedDataPath -ProjectPath $projectPath) }
}

function Invoke-GeneralCreateExtractionBatch {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-helpers.ps1')

    $projectPath = [string]$Context.ProjectPath
    if ([string]::IsNullOrWhiteSpace($projectPath) -or -not (Test-Path -LiteralPath $projectPath -PathType Container)) {
        Show-Message -Message 'Create Extraction Batch could not start because the project path was missing.'
        return
    }

    Initialize-GeneralWorkflowPaths -ProjectPath $projectPath
    $defaultBatchName = 'batch-' + (Get-Date -Format 'yyyy-MM-dd')
    $batchInput = (Prompt-ForInput -Title 'Create Extraction Batch' -Prompt ("Enter a batch name.`nLeave blank for default: {0}" -f $defaultBatchName)).Trim()
    if ([string]::IsNullOrWhiteSpace($batchInput)) {
        $batchInput = $defaultBatchName
    }

    $batchSlug = ConvertTo-GeneralSlug -Value $batchInput -Fallback 'batch'
    $batchDirectory = Join-Path (Get-GeneralExtractionBatchesPath -ProjectPath $projectPath) $batchSlug
    Ensure-DirectoryExists -Path $batchDirectory

    $entries = @(Get-GeneralSourcesManifest -ProjectPath $projectPath)
    $batchPlanPath = Join-Path (Get-GeneralPlansPath -ProjectPath $projectPath) ("extraction-batch-{0}.md" -f $batchSlug)
    $inScopeEntries = @($entries | Where-Object { @('raw', 'review-needed', 'extracted') -contains ([string]$_.status) })
    $sourceLines = if ($inScopeEntries.Count -eq 0) {
        '- [No manifest sources currently in scope]'
    }
    else {
        $inScopeEntries | ForEach-Object {
            '- `{0}` | status: `{1}` | path: `{2}`' -f ([string]$_.id), ([string]$_.status), ([string]$_.sourcePath)
        }
    }

    $content = @(
        '# Extraction Batch'
        ''
        ('Batch name: {0}' -f $batchInput)
        ('Created: {0}' -f (Get-Date -Format 'yyyy-MM-dd'))
        ('Target output folder: `{0}`' -f (Get-GeneralRelativeProjectPath -ProjectPath $projectPath -TargetPath $batchDirectory))
        ''
        '## Sources In Scope'
        ''
    ) + $sourceLines + @(
        ''
        '## Accuracy Notes'
        ''
        '- Keep source handling traceable.'
        '- Preserve source identifiers in extracted notes where possible.'
        '- Save intermediate outputs under the target output folder above.'
    )
    Write-TextFile -Path $batchPlanPath -Value ($content -join "`r`n")

    Update-GeneralProjectContextSummary -ProjectPath $projectPath -Activity ("Created extraction batch {0}" -f $batchInput)
    Show-Message -Message ("Created extraction batch.`n`nPlan: {0}`nOutput folder: {1}" -f (Get-GeneralRelativeProjectPath -ProjectPath $projectPath -TargetPath $batchPlanPath), (Get-GeneralRelativeProjectPath -ProjectPath $projectPath -TargetPath $batchDirectory))
}

function Invoke-GeneralCurateExtractedData {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-helpers.ps1')

    $projectPath = [string]$Context.ProjectPath
    if ([string]::IsNullOrWhiteSpace($projectPath) -or -not (Test-Path -LiteralPath $projectPath -PathType Container)) {
        Show-Message -Message 'Curate Extracted Data could not start because the project path was missing.'
        return
    }

    Initialize-GeneralWorkflowPaths -ProjectPath $projectPath
    $extractedRoot = Get-GeneralExtractedDataPath -ProjectPath $projectPath
    $inputPath = (Prompt-ForInput -Title 'Curate Extracted Data' -Prompt 'Enter the extracted file or folder path. You can use a project-relative path or a path under data/extracted/.').Trim()
    if ([string]::IsNullOrWhiteSpace($inputPath)) {
        Show-Message -Message 'Curate Extracted Data cancelled.'
        return
    }

    $sourcePath = Resolve-GeneralProjectFileInput -ProjectPath $projectPath -InputPath $inputPath -DefaultDirectory $extractedRoot
    if (-not (Test-Path -LiteralPath $sourcePath)) {
        Show-Message -Message ("Extracted path not found: {0}" -f $sourcePath)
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

    $curatedRoot = Get-GeneralCuratedDataPath -ProjectPath $projectPath
    $destinationPath = Join-Path $curatedRoot $destinationName
    if (Test-Path -LiteralPath $destinationPath) {
        if ($item.PSIsContainer) {
            $destinationPath = Join-Path $curatedRoot ((ConvertTo-GeneralSlug -Value $destinationName -Fallback 'curated') + '-' + (Get-Date -Format 'yyyyMMddHHmmss'))
        }
        else {
            $destinationPath = Get-GeneralUniqueDestinationPath -DirectoryPath $curatedRoot -FileName $destinationName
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
            $entries = @(Get-GeneralSourcesManifest -ProjectPath $projectPath)
            foreach ($entry in $entries) {
                if ($targetIds -contains ([string]$entry.id)) {
                    $entry.status = 'curated'
                }
            }
            Save-GeneralSourcesManifest -ProjectPath $projectPath -Entries $entries
        }
    }

    Update-GeneralProjectContextSummary -ProjectPath $projectPath -Activity ("Curated extracted data {0} -> {1}" -f $item.Name, ([System.IO.Path]::GetFileName($destinationPath)))
    Show-Message -Message ("Curated extracted data.`n`nStored at: {0}`nOperation: {1}" -f (Get-GeneralRelativeProjectPath -ProjectPath $projectPath -TargetPath $destinationPath), $operation)
}
