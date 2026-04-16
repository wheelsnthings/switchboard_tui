function Invoke-WebAppCreateProject {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-helpers.ps1')

    $projectPath = $Context.ProjectPath
    $projectName = $Context.ProjectName

    # Fill in placeholders in context.md that the blueprint left for us.
    $contextMdPath = Join-Path $projectPath 'context.md'
    if (Test-Path -LiteralPath $contextMdPath -PathType Leaf) {
        $createdDate = Get-Date -Format 'yyyy-MM-dd'
        $content = Get-Content -LiteralPath $contextMdPath -Raw
        $content = $content -replace '\{\{PROJECT_NAME\}\}', $projectName
        $content = $content -replace '\{\{CREATED_DATE\}\}', $createdDate
        Write-TextFile -Path $contextMdPath -Value $content
    }

    # Save initial project settings. Mode starts as basic.
    $moduleSettings  = Get-WebAppModuleSettingsData
    $projectSettings = Get-WebAppProjectSettingsData -ProjectPath $projectPath

    $projectSettings.mode = 'basic'

    if ([string]::IsNullOrWhiteSpace($projectSettings.devCommand) -and -not [string]::IsNullOrWhiteSpace($moduleSettings.devCommand)) {
        $projectSettings.devCommand = [string]$moduleSettings.devCommand
    }

    Save-WebAppProjectSettingsData -ProjectPath $projectPath -Settings $projectSettings
}
