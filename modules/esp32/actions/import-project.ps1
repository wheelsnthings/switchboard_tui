function Invoke-Esp32ImportExistingProject {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')

    $module = Get-ModuleInfo -ModuleId 'esp32'
    $inputPath = (Prompt-ForInput -Title 'Import Existing ESP32 Project' -Prompt 'Enter the full path to an existing PlatformIO project').Trim()
    if ([string]::IsNullOrWhiteSpace($inputPath)) {
        Show-Message -Message 'ESP32 project import cancelled.'
        return
    }

    if (-not (Test-Path -LiteralPath $inputPath -PathType Container)) {
        Show-Message -Message "Project path not found: $inputPath"
        return
    }

    if (-not (Test-Esp32PlatformIoProject -ProjectPath $inputPath)) {
        $platformIoIniPath = Get-Esp32PlatformIoIniPath -ProjectPath $inputPath
        Show-Message -Message ("This folder is not a valid PlatformIO project.`n`nPath: {0}`nExpected file: {1}" -f $inputPath, $platformIoIniPath)
        return
    }

    $normalizedInputPath = Normalize-DirectoryPath -Path $inputPath
    $normalizedProjectsRoot = Normalize-DirectoryPath -Path $module.ProjectsRoot
    if ($normalizedInputPath.StartsWith($normalizedProjectsRoot)) {
        Show-Message -Message 'That project is already inside the managed ESP32 projects root. Use the normal project list instead of importing it.'
        return
    }

    foreach ($existing in (Get-ProjectIndexEntries | Where-Object { $_.moduleId -eq 'esp32' })) {
        $existingPath = Resolve-ProjectIndexEntryPath -Entry $existing
        if ([string]::IsNullOrWhiteSpace($existingPath)) {
            continue
        }

        if ((Normalize-DirectoryPath -Path $existingPath) -eq $normalizedInputPath) {
            Show-Message -Message 'That ESP32 project is already imported into Switchboard.'
            return
        }
    }

    $projectName = Split-Path -Path $inputPath -Leaf
    $metadataPath = Get-ProjectMetadataPath -ProjectPath $inputPath
    if (-not (Test-Path -LiteralPath $metadataPath -PathType Leaf)) {
        Initialize-ProjectMetadataFile -ModuleId 'esp32' -ProjectName $projectName -ProjectPath $inputPath | Out-Null
    }
    Initialize-ProjectSettingsFile -ModuleId 'esp32' -ProjectPath $inputPath | Out-Null

    $entries = @(Get-ProjectIndexEntries)
    $entries += Convert-ToPortableProjectIndexEntry -ModuleId 'esp32' -Name $projectName -Path $inputPath
    Save-ProjectIndexEntries -Entries $entries

    Show-Message -Message ("Imported existing ESP32 project.`n`nProject: {0}`nPath: {1}" -f $projectName, $inputPath)
    Replace-CurrentMenu -Menu (New-ModuleMenu -ModuleId 'esp32')
}
