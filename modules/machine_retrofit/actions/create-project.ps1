function Invoke-MachineRetrofitCreateProject {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')

    $projectPath = $Context.ProjectPath
    $projectName = $Context.ProjectName
    $createdDate = Get-Date -Format 'yyyy-MM-dd'

    $filesWithPlaceholders = @(
        'context.md'
        'README.md'
        'system\architecture\system-overview.md'
        'replacement\design\README.md'
    )

    foreach ($relativePath in $filesWithPlaceholders) {
        $targetPath = Join-Path $projectPath $relativePath
        if (-not (Test-Path -LiteralPath $targetPath -PathType Leaf)) {
            continue
        }

        $content = Get-Content -LiteralPath $targetPath -Raw
        $content = $content -replace '\{\{PROJECT_NAME\}\}', $projectName
        $content = $content -replace '\{\{CREATED_DATE\}\}', $createdDate
        Write-TextFile -Path $targetPath -Value $content
    }

    $agentsOrchestratorPath = Join-Path $projectPath 'agents-orchestrator.md'
    if (Test-Path -LiteralPath $agentsOrchestratorPath -PathType Leaf) {
        Remove-Item -LiteralPath $agentsOrchestratorPath -Force
    }

    $orchestratorPath = Join-Path $projectPath 'orchestrator'
    if (Test-Path -LiteralPath $orchestratorPath -PathType Container) {
        Remove-Item -LiteralPath $orchestratorPath -Recurse -Force
    }

    Initialize-MachineRetrofitWorkflowPaths -ProjectPath $projectPath

    $projectSettings = Get-MachineRetrofitProjectSettingsData -ProjectPath $projectPath
    $projectSettings.mode = 'basic'
    Save-MachineRetrofitProjectSettingsData -ProjectPath $projectPath -Settings $projectSettings

    Update-MachineRetrofitProjectContextSummary -ProjectPath $projectPath -Activity 'Initialized machine retrofit project workflow structure'
}
