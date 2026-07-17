function Get-MaintenanceKnowledgeWorkspaceRoot {
    $module = Get-ModuleInfo -ModuleId 'maintenance_knowledge'
    return [string]$module.WorkspaceRoot
}

function Get-MaintenanceKnowledgeZonePath {
    param(
        [Parameter(Mandatory)]
        [string]$RelativePath
    )

    return (Join-Path (Get-MaintenanceKnowledgeWorkspaceRoot) $RelativePath)
}

function Get-MaintenanceKnowledgeModuleSettingsData {
    $settingsPath = Initialize-ModuleSettingsFile -ModuleId 'maintenance_knowledge'
    $settings = Read-JsonFileAsHashtable -Path $settingsPath -Fallback @{
        aiTool = 'codex'
        floorLogSyncScriptPath = ''
    }

    if (-not $settings.ContainsKey('aiTool')) { $settings.aiTool = 'codex' }
    if (-not $settings.ContainsKey('floorLogSyncScriptPath')) { $settings.floorLogSyncScriptPath = '' }
    return $settings
}

function Ensure-MaintenanceKnowledgeCoreFiles {
    $module = Get-ModuleInfo -ModuleId 'maintenance_knowledge'
    Sync-DirectoryTemplateMissingItems -Source ([string]$module.WorkspaceTemplateRoot) -Destination (Get-MaintenanceKnowledgeWorkspaceRoot)

    foreach ($relativePath in @(
        '01_knowledge',
        '02_projects',
        '03_system',
        '03_system\index',
        '03_system\logs',
        '03_system\instructions',
        '04_inbox',
        '04_inbox\to_classify',
        '99_archive'
    )) {
        Ensure-DirectoryExists -Path (Get-MaintenanceKnowledgeZonePath -RelativePath $relativePath)
    }

    Write-TextFileIfMissing -Path (Get-MaintenanceKnowledgeZonePath -RelativePath '03_system\logs\INGESTION_LOG.md') -Value "# Ingestion Log`r`n"

    $summaryPath = Get-MaintenanceKnowledgeZonePath -RelativePath '03_system\index\summary.json'
    if (-not (Test-Path -LiteralPath $summaryPath -PathType Leaf)) {
        Write-JsonFile -Path $summaryPath -InputObject @{ generatedAt = ''; entries = 0 }
    }
}
