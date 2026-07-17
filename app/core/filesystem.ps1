function Get-ProjectsRoot {
    return Join-Path (Get-WorkspaceRoot) 'projects'
}

function Get-ModulesRoot {
    return Join-Path (Get-PlatformRoot) 'modules'
}

function Get-ConfigRoot {
    return Join-Path (Get-PlatformRoot) 'config'
}

function Get-LocalConfigPath {
    return Join-Path (Get-ConfigRoot) 'local.json'
}

function Get-DefaultWorkspaceRoot {
    return Join-Path (Split-Path -Parent (Get-PlatformRoot)) 'switchboard_workspace'
}

function Get-LocalConfigData {
    $path = Get-LocalConfigPath
    $fallback = @{
        workspaceMode = 'external'
        workspaceRoot = ''
    }

    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        return @{} + $fallback
    }

    $raw = Get-Content -LiteralPath $path -Raw
    if ([string]::IsNullOrWhiteSpace($raw)) {
        return @{} + $fallback
    }

    try {
        $parsed = $raw | ConvertFrom-Json
    }
    catch {
        return @{} + $fallback
    }

    $converted = ConvertTo-HashtableRecursive -InputObject $parsed
    if ($null -eq $converted -or -not ($converted -is [System.Collections.IDictionary])) {
        return @{} + $fallback
    }

    $merged = @{} + $fallback
    foreach ($key in $converted.Keys) {
        $merged[$key] = $converted[$key]
    }
    return $merged
}

function Initialize-LocalConfigFile {
    $defaultConfig = [ordered]@{
        workspaceMode = 'external'
        workspaceRoot = ''
    }

    Ensure-DirectoryExists -Path (Get-ConfigRoot)
    Ensure-JsonFileFromTemplate -Path (Get-LocalConfigPath) -Fallback (ConvertTo-Json -InputObject $defaultConfig -Depth 5)
}

function Resolve-ConfiguredWorkspaceRoot {
    param(
        [AllowEmptyString()]
        [string]$WorkspaceRoot
    )

    if ([string]::IsNullOrWhiteSpace($WorkspaceRoot)) {
        return [System.IO.Path]::GetFullPath((Get-DefaultWorkspaceRoot))
    }

    $expandedPath = [Environment]::ExpandEnvironmentVariables($WorkspaceRoot.Trim())
    if ([System.IO.Path]::IsPathRooted($expandedPath)) {
        return [System.IO.Path]::GetFullPath($expandedPath)
    }

    return [System.IO.Path]::GetFullPath((Join-Path (Get-PlatformRoot) $expandedPath))
}

function Get-WorkspaceRoot {
    $config = Get-LocalConfigData
    return Resolve-ConfiguredWorkspaceRoot -WorkspaceRoot ([string]$config.workspaceRoot)
}

function Get-DataRoot {
    return Join-Path (Get-WorkspaceRoot) 'data'
}

function Get-TemplateDataRoot {
    return Join-Path (Get-PlatformRoot) 'data'
}

function Get-LogsRoot {
    return Join-Path (Get-WorkspaceRoot) 'logs'
}

function Get-ModuleWorkspacesRoot {
    return Join-Path (Get-WorkspaceRoot) 'module-workspaces'
}

function Get-ModuleWorkspaceRoot {
    param(
        [Parameter(Mandatory)]
        [string]$ModuleId
    )

    return Join-Path (Get-ModuleWorkspacesRoot) $ModuleId
}

function Get-AppStatePath {
    return Join-Path (Get-DataRoot) 'app-state.json'
}

function Get-GlobalSettingsPath {
    return Join-Path (Get-DataRoot) 'global-settings.json'
}

function Get-GlobalSettingsData {
    $path = Get-GlobalSettingsPath
    Ensure-FileExists -Path $path -DefaultContent "{}"
    return (Read-JsonFileAsHashtable -Path $path -Fallback @{ kioskMode = $false })
}

function Save-GlobalSettingsData {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Settings
    )

    Write-JsonFile -Path (Get-GlobalSettingsPath) -InputObject $Settings
}

function Get-GlobalKioskModeEnabled {
    $settings = Get-GlobalSettingsData
    if (-not $settings.ContainsKey('kioskMode')) {
        return $false
    }

    return [bool]$settings.kioskMode
}

function Set-GlobalKioskModeEnabled {
    param(
        [Parameter(Mandatory)]
        [bool]$Enabled
    )

    $settings = Get-GlobalSettingsData
    $settings.kioskMode = $Enabled
    Save-GlobalSettingsData -Settings $settings
}

function Get-ProjectIndexPath {
    return Join-Path (Get-DataRoot) 'project-index.json'
}

function Get-ModuleSettingsRoot {
    return Join-Path (Get-DataRoot) 'module-settings'
}

function Write-TextFile {
    param(
        [Parameter(Mandatory)]
        [string]$Path,

        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string]$Value
    )

    $parent = Split-Path -Parent $Path
    if ($parent -and -not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Force -Path $parent | Out-Null
    }

    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $Value, $utf8NoBom)
}

function Write-TextFileIfMissing {
    param(
        [Parameter(Mandatory)]
        [string]$Path,

        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string]$Value
    )

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        Write-TextFile -Path $Path -Value $Value
    }
}

function Test-WindowsReservedName {
    param(
        [Parameter(Mandatory)]
        [string]$Name
    )

    $trimmedName = $Name.Trim().TrimEnd('.')
    if ([string]::IsNullOrWhiteSpace($trimmedName)) {
        return $true
    }

    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($trimmedName)
    if ([string]::IsNullOrWhiteSpace($baseName)) {
        $baseName = $trimmedName
    }

    return $baseName -match '^(?i:con|prn|aux|nul|com[1-9]|lpt[1-9])$'
}

function Test-ValidPathLeafName {
    param(
        [Parameter(Mandatory)]
        [string]$Name
    )

    if ([string]::IsNullOrWhiteSpace($Name)) {
        return $false
    }

    $invalidChars = [IO.Path]::GetInvalidFileNameChars()
    if ($Name.IndexOfAny($invalidChars) -ge 0) {
        return $false
    }

    if ($Name.Contains('\') -or $Name.Contains('/')) {
        return $false
    }

    if ($Name -match '^\.+$') {
        return $false
    }

    if ($Name.Contains('..')) {
        return $false
    }

    if (Test-WindowsReservedName -Name $Name) {
        return $false
    }

    return $true
}

function Test-ValidProjectName {
    param(
        [Parameter(Mandatory)]
        [string]$Name
    )

    return (Test-ValidPathLeafName -Name $Name)
}

function Normalize-DirectoryPath {
    param(
        [Parameter(Mandatory)]
        [string]$Path
    )

    $resolvedPath = $Path
    try {
        $resolved = Resolve-Path -LiteralPath $Path -ErrorAction Stop
        $resolvedPath = $resolved.Path
    }
    catch {
        $resolvedPath = $Path
    }

    $fullPath = [System.IO.Path]::GetFullPath($resolvedPath)
    $pathRoot = [System.IO.Path]::GetPathRoot($fullPath)
    if ($fullPath -ne $pathRoot) {
        $fullPath = $fullPath.TrimEnd('\', '/')
    }

    return $fullPath.ToLowerInvariant()
}

function Test-PathWithinRoot {
    param(
        [Parameter(Mandatory)]
        [string]$Path,

        [Parameter(Mandatory)]
        [string]$RootPath
    )

    $normalizedPath = Normalize-DirectoryPath -Path $Path
    $normalizedRoot = Normalize-DirectoryPath -Path $RootPath

    if ($normalizedPath -eq $normalizedRoot) {
        return $true
    }

    return $normalizedPath.StartsWith(($normalizedRoot + '\'))
}

function Convert-ToPortableProjectIndexEntry {
    param(
        [Parameter(Mandatory)]
        [string]$ModuleId,

        [Parameter(Mandatory)]
        [string]$Name,

        [Parameter(Mandatory)]
        [string]$Path
    )

    $fullPath = [System.IO.Path]::GetFullPath($Path)
    $workspaceRoot = [System.IO.Path]::GetFullPath((Get-WorkspaceRoot))
    $platformRoot = [System.IO.Path]::GetFullPath((Get-PlatformRoot))

    $entry = [ordered]@{
        moduleId = $ModuleId
        name = $Name
        path = $fullPath
        pathMode = 'absolute'
    }

    if (Test-PathWithinRoot -Path $fullPath -RootPath $workspaceRoot) {
        $relativePath = [System.IO.Path]::GetRelativePath($workspaceRoot, $fullPath)
        $entry.path = $relativePath
        $entry.pathMode = 'workspace-root-relative'
    }
    elseif (Test-PathWithinRoot -Path $fullPath -RootPath $platformRoot) {
        $relativePath = [System.IO.Path]::GetRelativePath($platformRoot, $fullPath)
        $entry.path = $relativePath
        $entry.pathMode = 'platform-root-relative'
    }

    return [pscustomobject]$entry
}

function Resolve-ProjectIndexEntryPath {
    param(
        [Parameter(Mandatory)]
        [object]$Entry
    )

    $storedPath = [string]$Entry.path
    if ([string]::IsNullOrWhiteSpace($storedPath)) {
        return $null
    }

    $pathMode = ''
    if ($Entry.PSObject.Properties.Name -contains 'pathMode') {
        $pathMode = [string]$Entry.pathMode
    }

    switch ($pathMode) {
        'workspace-root-relative' {
            return [System.IO.Path]::GetFullPath((Join-Path (Get-WorkspaceRoot) $storedPath))
        }
        'platform-root-relative' {
            return [System.IO.Path]::GetFullPath((Join-Path (Get-PlatformRoot) $storedPath))
        }
    }

    return [System.IO.Path]::GetFullPath($storedPath)
}

function Ensure-FileExists {
    param(
        [Parameter(Mandatory)]
        [string]$Path,
        [string]$DefaultContent = ''
    )

    if (-not (Test-Path -LiteralPath $Path)) {
        $parent = Split-Path -Parent $Path
        if ($parent -and -not (Test-Path -LiteralPath $parent)) {
            New-Item -ItemType Directory -Force -Path $parent | Out-Null
        }
        Write-TextFile -Path $Path -Value $DefaultContent
    }
}

function Ensure-DirectoryExists {
    param(
        [Parameter(Mandatory)]
        [string]$Path
    )

    if (-not (Test-Path -LiteralPath $Path -PathType Container)) {
        New-Item -ItemType Directory -Force -Path $Path | Out-Null
    }
}

function Get-JsonTemplateContent {
    param(
        [string]$SchemaPath,
        [string]$Fallback = "{}"
    )

    if (-not [string]::IsNullOrWhiteSpace($SchemaPath) -and (Test-Path -LiteralPath $SchemaPath -PathType Leaf)) {
        return Get-Content -LiteralPath $SchemaPath -Raw
    }

    return $Fallback
}

function Ensure-JsonFileFromTemplate {
    param(
        [Parameter(Mandatory)]
        [string]$Path,

        [string]$SchemaPath,

        [string]$Fallback = "{}"
    )

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        $defaultContent = Get-JsonTemplateContent -SchemaPath $SchemaPath -Fallback $Fallback
        Ensure-FileExists -Path $Path -DefaultContent $defaultContent
    }
}

function Read-JsonFileAsHashtable {
    param(
        [Parameter(Mandatory)]
        [string]$Path,

        [hashtable]$Fallback = @{}
    )

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        return @{} + $Fallback
    }

    $raw = Get-Content -LiteralPath $Path -Raw
    if ([string]::IsNullOrWhiteSpace($raw)) {
        return @{} + $Fallback
    }

    try {
        $parsed = $raw | ConvertFrom-Json
    }
    catch {
        return @{} + $Fallback
    }

    $converted = ConvertTo-HashtableRecursive -InputObject $parsed
    if ($null -eq $converted -or -not ($converted -is [System.Collections.IDictionary])) {
        return @{} + $Fallback
    }

    return @{} + $converted
}

function Write-JsonFile {
    param(
        [Parameter(Mandatory)]
        [string]$Path,

        [Parameter(Mandatory)]
        [object]$InputObject,

        [int]$Depth = 10
    )

    $json = ConvertTo-Json -InputObject $InputObject -Depth $Depth
    Write-TextFile -Path $Path -Value $json
}

function Get-ProjectIndexEntries {
    $path = Get-ProjectIndexPath
    Ensure-FileExists -Path $path -DefaultContent "[]"

    $raw = Get-Content -LiteralPath $path -Raw
    if ([string]::IsNullOrWhiteSpace($raw)) {
        return @()
    }

    try {
        $parsed = $raw | ConvertFrom-Json
    }
    catch {
        return @()
    }

    if ($parsed -is [System.Array]) {
        return @($parsed)
    }

    if ($null -eq $parsed) {
        return @()
    }

    return @($parsed)
}

function Save-ProjectIndexEntries {
    param(
        [Parameter(Mandatory)]
        [object[]]$Entries
    )

    $normalizedEntries = @()
    foreach ($entry in $Entries) {
        $moduleId = [string]$entry.moduleId
        $name = [string]$entry.name
        $resolvedPath = Resolve-ProjectIndexEntryPath -Entry $entry
        if ([string]::IsNullOrWhiteSpace($resolvedPath)) {
            continue
        }

        $normalizedEntries += Convert-ToPortableProjectIndexEntry -ModuleId $moduleId -Name $name -Path $resolvedPath
    }

    Write-JsonFile -Path (Get-ProjectIndexPath) -InputObject @($normalizedEntries)
}

function Get-ModuleSettingsPath {
    param(
        [Parameter(Mandatory)]
        [string]$ModuleId
    )

    return Join-Path (Get-ModuleSettingsRoot) ($ModuleId + '.json')
}

function Get-ProjectSettingsPath {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    return Join-Path $ProjectPath '.project\project-settings.json'
}

function Get-ProjectMetadataPath {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    return Join-Path $ProjectPath '.project\project.json'
}

function Initialize-ModuleSettingsFile {
    param(
        [Parameter(Mandatory)]
        [string]$ModuleId
    )

    $module = Get-ModuleInfo -ModuleId $ModuleId
    $settingsPath = Get-ModuleSettingsPath -ModuleId $ModuleId
    Ensure-DirectoryExists -Path (Get-ModuleSettingsRoot)
    Ensure-JsonFileFromTemplate -Path $settingsPath -SchemaPath $module.ModuleSettingsSchema
    return $settingsPath
}

function Initialize-ProjectSettingsFile {
    param(
        [Parameter(Mandatory)]
        [string]$ModuleId,

        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    $module = Get-ModuleInfo -ModuleId $ModuleId
    $settingsPath = Get-ProjectSettingsPath -ProjectPath $ProjectPath
    $projectMetaDir = Split-Path -Parent $settingsPath
    Ensure-DirectoryExists -Path $projectMetaDir
    Ensure-JsonFileFromTemplate -Path $settingsPath -SchemaPath $module.ProjectSettingsSchema
    return $settingsPath
}

function Initialize-ProjectMetadataFile {
    param(
        [Parameter(Mandatory)]
        [string]$ModuleId,

        [Parameter(Mandatory)]
        [string]$ProjectName,

        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    $metadataPath = Get-ProjectMetadataPath -ProjectPath $ProjectPath
    $projectMetaDir = Split-Path -Parent $metadataPath
    Ensure-DirectoryExists -Path $projectMetaDir

    $metadata = @{
        name = $ProjectName
        type = $ModuleId
        created = (Get-Date -Format 'yyyy-MM-dd')
        blueprintVersion = '1'
        settingsFile = '.project/project-settings.json'
    } | ConvertTo-Json -Depth 5

    Write-TextFile -Path $metadataPath -Value $metadata
    return $metadataPath
}

function Copy-DirectoryContents {
    param(
        [Parameter(Mandatory)]
        [string]$Source,

        [Parameter(Mandatory)]
        [string]$Destination
    )

    if (-not (Test-Path -LiteralPath $Destination)) {
        New-Item -ItemType Directory -Force -Path $Destination | Out-Null
    }

    $items = Get-ChildItem -LiteralPath $Source -Force
    foreach ($item in $items) {
        Copy-Item -LiteralPath $item.FullName -Destination $Destination -Recurse -Force
    }
}

function Sync-DirectoryTemplateMissingItems {
    param(
        [Parameter(Mandatory)]
        [string]$Source,

        [Parameter(Mandatory)]
        [string]$Destination
    )

    if (-not (Test-Path -LiteralPath $Source -PathType Container)) {
        return
    }

    Ensure-DirectoryExists -Path $Destination

    foreach ($item in (Get-ChildItem -LiteralPath $Source -Force)) {
        $destinationPath = Join-Path $Destination $item.Name
        if ($item.PSIsContainer) {
            Sync-DirectoryTemplateMissingItems -Source $item.FullName -Destination $destinationPath
            continue
        }

        if (-not (Test-Path -LiteralPath $destinationPath -PathType Leaf)) {
            Copy-Item -LiteralPath $item.FullName -Destination $destinationPath -Force
        }
    }
}
