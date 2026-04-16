function Invoke-ProjectCreate {
    param($Context)

    $moduleId = $Context.ModuleId
    $module = Get-ModuleInfo -ModuleId $moduleId
    $projectName = (Prompt-ForInput -Title 'Create New Project' -Prompt 'Enter the new project name').Trim()

    if ([string]::IsNullOrWhiteSpace($projectName)) {
        Show-Message -Message 'Project creation cancelled.'
        return
    }

    if (-not (Test-ValidProjectName -Name $projectName)) {
        Show-Message -Message 'Project name is invalid. Use a simple folder name without reserved device names, separators, traversal, or invalid filename characters.'
        return
    }

    $projectPath = Join-Path $module.ProjectsRoot $projectName
    if (Test-Path -LiteralPath $projectPath) {
        Show-Message -Message "Project already exists: $projectPath"
        return
    }

    $projectCreated = $false
    try {
        New-Item -ItemType Directory -Force -Path $projectPath | Out-Null
        $projectCreated = $true
        Copy-DirectoryContents -Source $module.BlueprintPath -Destination $projectPath

        $metadataPath = Initialize-ProjectMetadataFile -ModuleId $moduleId -ProjectName $projectName -ProjectPath $projectPath
        $settingsPath = Initialize-ProjectSettingsFile -ModuleId $moduleId -ProjectPath $projectPath

        if ($module.CreateProjectActionId) {
            Invoke-ActionById -Id $module.CreateProjectActionId -Context @{
                ModuleId = $moduleId
                ProjectName = $projectName
                ProjectPath = $projectPath
                MetadataPath = $metadataPath
                SettingsPath = $settingsPath
            }
        }
    }
    catch {
        $creationError = $_.Exception.Message
        if ($projectCreated -and (Test-Path -LiteralPath $projectPath -PathType Container)) {
            try {
                Remove-Item -LiteralPath $projectPath -Recurse -Force
            }
            catch {
                $cleanupError = $_.Exception.Message
                Show-Message -Message ("Project creation failed and cleanup also failed.`n`nProject: {0}`nModule: {1}`nProject path: {2}`n`nCreate error: {3}`n`nCleanup error: {4}" -f $projectName, $moduleId, $projectPath, $creationError, $cleanupError)
                return
            }
        }

        Show-Message -Message ("Project creation failed.`n`nProject: {0}`nModule: {1}`n`nError: {2}" -f $projectName, $moduleId, $creationError)
        return
    }

    Show-Message -Message "Created project: $projectPath"

    Pop-Menu
    Open-Menu -Menu (New-ModuleMenu -ModuleId $moduleId)
}
