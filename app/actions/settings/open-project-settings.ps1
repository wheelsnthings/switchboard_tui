function Invoke-SettingsOpenProject {
    param($Context)

    $moduleId = $Context.ModuleId
    $projectPath = $Context.ProjectPath

    if ([string]::IsNullOrWhiteSpace($moduleId) -or [string]::IsNullOrWhiteSpace($projectPath)) {
        Show-Message -Message 'Project settings could not be opened because the module or project path was missing.'
        return
    }

    if (-not (Test-Path -LiteralPath $projectPath -PathType Container)) {
        Show-Message -Message "Project path not found: $projectPath"
        return
    }

    $settingsPath = Initialize-ProjectSettingsFile -ModuleId $moduleId -ProjectPath $projectPath
    Invoke-ActionById -Id 'files.open-in-tui' -Context @{ Path = $settingsPath }
}
