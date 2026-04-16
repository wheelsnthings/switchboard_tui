function Import-ModuleManifest {
    param(
        [Parameter(Mandatory)]
        [string]$ManifestPath
    )

    $moduleInfo = & $ManifestPath
    if (-not $moduleInfo.Id) {
        throw "Module manifest missing Id: $ManifestPath"
    }
    if ($script:AppState.Modules.ContainsKey($moduleInfo.Id)) {
        throw "Duplicate module Id detected: $($moduleInfo.Id)`nExisting manifest: $($script:AppState.Modules[$moduleInfo.Id].ManifestPath)`nDuplicate manifest: $ManifestPath"
    }

    $moduleRoot = Split-Path -Parent $ManifestPath
    $moduleInfo.ManifestPath = $ManifestPath
    if (-not $moduleInfo.ContainsKey('ModuleRoot')) {
        $moduleInfo.ModuleRoot = $moduleRoot
    }
    if (-not $moduleInfo.ContainsKey('ActionsRoot')) {
        $moduleInfo.ActionsRoot = Join-Path $moduleRoot 'actions'
    }
    if (-not $moduleInfo.ContainsKey('MenusRoot')) {
        $moduleInfo.MenusRoot = Join-Path $moduleRoot 'menus'
    }
    if (-not $moduleInfo.ContainsKey('SchemaRoot')) {
        $moduleInfo.SchemaRoot = Join-Path $moduleRoot 'schema'
    }
    if (-not $moduleInfo.ContainsKey('ActionsEntryPath')) {
        $moduleInfo.ActionsEntryPath = Join-Path $moduleInfo.ActionsRoot 'register.ps1'
    }
    if (-not $moduleInfo.ContainsKey('ModuleSettingsSchema')) {
        $moduleInfo.ModuleSettingsSchema = Join-Path $moduleInfo.SchemaRoot 'module-settings.json'
    }
    if (-not $moduleInfo.ContainsKey('ProjectSettingsSchema')) {
        $moduleInfo.ProjectSettingsSchema = Join-Path $moduleInfo.SchemaRoot 'project-settings.json'
    }
    if (-not $moduleInfo.ContainsKey('CreateProjectActionId')) {
        $moduleInfo.CreateProjectActionId = $null
    }
    if (-not $moduleInfo.ContainsKey('ModuleSettingsActionId')) {
        $moduleInfo.ModuleSettingsActionId = $null
    }
    if (-not $moduleInfo.ContainsKey('RootMenuFactory')) {
        $moduleInfo.RootMenuFactory = $null
    }
    if (-not $moduleInfo.ContainsKey('ProjectMenuFactory')) {
        $moduleInfo.ProjectMenuFactory = $null
    }

    if (-not $moduleInfo.ContainsKey('BlueprintPath')) {
        throw "Module manifest missing BlueprintPath: $ManifestPath"
    }
    if (-not (Test-Path -LiteralPath $moduleInfo.BlueprintPath -PathType Container)) {
        throw "Module blueprint path not found: $($moduleInfo.Id) -> $($moduleInfo.BlueprintPath)"
    }
    if (-not [string]::IsNullOrWhiteSpace($moduleInfo.ActionsEntryPath) -and -not (Test-Path -LiteralPath $moduleInfo.ActionsEntryPath -PathType Leaf)) {
        throw "Module actions entry path not found: $($moduleInfo.Id) -> $($moduleInfo.ActionsEntryPath)"
    }
    if (-not [string]::IsNullOrWhiteSpace($moduleInfo.ModuleSettingsSchema) -and -not (Test-Path -LiteralPath $moduleInfo.ModuleSettingsSchema -PathType Leaf)) {
        throw "Module settings schema not found: $($moduleInfo.Id) -> $($moduleInfo.ModuleSettingsSchema)"
    }
    if (-not [string]::IsNullOrWhiteSpace($moduleInfo.ProjectSettingsSchema) -and -not (Test-Path -LiteralPath $moduleInfo.ProjectSettingsSchema -PathType Leaf)) {
        throw "Project settings schema not found: $($moduleInfo.Id) -> $($moduleInfo.ProjectSettingsSchema)"
    }

    $script:AppState.Modules[$moduleInfo.Id] = $moduleInfo
}

function Register-Modules {
    $moduleRoot = Get-ModulesRoot
    $manifestFiles = Get-ChildItem -Path $moduleRoot -Filter 'module.ps1' -Recurse -File

    foreach ($manifest in $manifestFiles) {
        Import-ModuleManifest -ManifestPath $manifest.FullName
    }

    foreach ($module in $script:AppState.Modules.Values) {
        Register-ModuleActions -Module $module

        if ($module.ProjectActions) {
            foreach ($action in $module.ProjectActions) {
                if (-not $script:ActionRegistry.ContainsKey($action.ActionId)) {
                    throw "Module action not registered: $($module.Id) -> $($action.ActionId)"
                }
            }
        }

        if ($module.ContainsKey('CreateProjectActionId') -and -not [string]::IsNullOrWhiteSpace($module.CreateProjectActionId)) {
            if (-not $script:ActionRegistry.ContainsKey($module.CreateProjectActionId)) {
                throw "Module create-project action not registered: $($module.Id) -> $($module.CreateProjectActionId)"
            }
        }

        if ($module.ContainsKey('ModuleSettingsActionId') -and -not [string]::IsNullOrWhiteSpace($module.ModuleSettingsActionId)) {
            if (-not $script:ActionRegistry.ContainsKey($module.ModuleSettingsActionId)) {
                throw "Module settings action not registered: $($module.Id) -> $($module.ModuleSettingsActionId)"
            }
        }
    }
}

function Get-RegisteredModules {
    return $script:AppState.Modules.Values | Sort-Object Name
}

function Get-ModuleInfo {
    param(
        [Parameter(Mandatory)]
        [string]$ModuleId
    )

    if (-not $script:AppState.Modules.ContainsKey($ModuleId)) {
        throw "Unknown module: $ModuleId"
    }

    return $script:AppState.Modules[$ModuleId]
}

function Get-ModuleProjects {
    param(
        [Parameter(Mandatory)]
        [string]$ModuleId
    )

    $module = Get-ModuleInfo -ModuleId $ModuleId
    $projects = New-Object System.Collections.Generic.List[object]
    $seenPaths = New-Object System.Collections.Generic.HashSet[string]

    if (Test-Path -LiteralPath $module.ProjectsRoot) {
        foreach ($project in (Get-ChildItem -LiteralPath $module.ProjectsRoot -Directory | Sort-Object Name)) {
            $normalizedPath = Normalize-DirectoryPath -Path $project.FullName
            if ($seenPaths.Add($normalizedPath)) {
                $projects.Add([pscustomobject]@{
                    Name = $project.Name
                    FullName = $project.FullName
                    Source = 'managed'
                })
            }
        }
    }

    foreach ($entry in (Get-ProjectIndexEntries | Where-Object { $_.moduleId -eq $ModuleId })) {
        $resolvedEntryPath = Resolve-ProjectIndexEntryPath -Entry $entry
        if ([string]::IsNullOrWhiteSpace($resolvedEntryPath) -or -not (Test-Path -LiteralPath $resolvedEntryPath -PathType Container)) {
            continue
        }

        $normalizedPath = Normalize-DirectoryPath -Path $resolvedEntryPath
        if (-not $seenPaths.Add($normalizedPath)) {
            continue
        }

        $name = [string]$entry.name
        if ([string]::IsNullOrWhiteSpace($name)) {
            $name = Split-Path -Path $resolvedEntryPath -Leaf
        }

        $projects.Add([pscustomobject]@{
            Name = $name
            FullName = $resolvedEntryPath
            Source = 'indexed'
        })
    }

    return @($projects | Sort-Object Name)
}
