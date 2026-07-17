function New-MenuItem {
    param(
        [Parameter(Mandatory)]
        [string]$Label,

        [string]$ActionId,
        [hashtable]$ActionContext = @{},
        [hashtable]$SubMenu,
        [string]$Path,
        [bool]$IsDirectory = $false,
        [string]$ItemType = 'action',
        [hashtable]$Metadata = @{}
    )

    return @{
        Label = $Label
        ActionId = $ActionId
        ActionContext = $ActionContext
        SubMenu = $SubMenu
        Path = $Path
        IsDirectory = $IsDirectory
        ItemType = $ItemType
        Metadata = $Metadata
    }
}

function New-SectionHeader {
    param(
        [Parameter(Mandatory)]
        [string]$Label,

        [string]$SectionId
    )

    if ([string]::IsNullOrWhiteSpace($SectionId)) {
        $SectionId = ($Label -replace '\s+', '-').ToLowerInvariant()
    }

    return (New-MenuItem -Label $Label -ItemType 'section-header' -Metadata @{ SectionId = $SectionId })
}

function New-SeparatorItem {
    param(
        [string]$Label = '--------------------'
    )

    return (New-MenuItem -Label $Label -ItemType 'separator')
}

function Get-MenuPersistenceKey {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Menu
    )

    if ($Menu.ContainsKey('MenuKey') -and -not [string]::IsNullOrWhiteSpace($Menu.MenuKey)) {
        return [string]$Menu.MenuKey
    }

    $menuType = if ($Menu.ContainsKey('MenuType') -and -not [string]::IsNullOrWhiteSpace($Menu.MenuType)) { [string]$Menu.MenuType } else { 'GenericMenu' }
    $path = if ($Menu.ContainsKey('Path') -and -not [string]::IsNullOrWhiteSpace($Menu.Path)) { [string]$Menu.Path } else { '' }
    $title = if ($Menu.ContainsKey('Title') -and -not [string]::IsNullOrWhiteSpace($Menu.Title)) { [string]$Menu.Title } else { '' }
    return ('{0}|{1}|{2}' -f $menuType, $path, $title)
}

function Save-MenuSectionState {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Menu
    )

    if (-not $script:AppState -or -not $script:AppState.ContainsKey('PersistedSectionStates')) {
        return
    }

    $menuKey = Get-MenuPersistenceKey -Menu $Menu
    $script:AppState.PersistedSectionStates[$menuKey] = @{}
    foreach ($key in $Menu.SectionStates.Keys) {
        $script:AppState.PersistedSectionStates[$menuKey][$key] = [bool]$Menu.SectionStates[$key]
    }

    Save-AppStateSnapshot
}

function Test-MenuItemSelectable {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Item
    )

    return ($Item.ItemType -ne 'separator')
}

function Initialize-MenuSectionState {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Menu,

        [hashtable]$ExistingState
    )

    if (-not $Menu.ContainsKey('SectionStates') -or $null -eq $Menu.SectionStates) {
        $Menu.SectionStates = @{}
    }

    $menuKey = Get-MenuPersistenceKey -Menu $Menu
    if ($script:AppState -and $script:AppState.ContainsKey('PersistedSectionStates') -and $script:AppState.PersistedSectionStates.ContainsKey($menuKey)) {
        foreach ($key in $script:AppState.PersistedSectionStates[$menuKey].Keys) {
            if (-not $Menu.SectionStates.ContainsKey($key)) {
                $Menu.SectionStates[$key] = [bool]$script:AppState.PersistedSectionStates[$menuKey][$key]
            }
        }
    }

    if ($ExistingState) {
        foreach ($key in $ExistingState.Keys) {
            $Menu.SectionStates[$key] = [bool]$ExistingState[$key]
        }
    }

    foreach ($item in $Menu.Items) {
        if ($item.ItemType -eq 'section-header' -and $item.Metadata.ContainsKey('SectionId')) {
            $sectionId = [string]$item.Metadata.SectionId
            if (-not $Menu.SectionStates.ContainsKey($sectionId)) {
                $Menu.SectionStates[$sectionId] = $true
            }
        }
    }
}

function Get-MenuSectionExpanded {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Menu,

        [Parameter(Mandatory)]
        [hashtable]$Item
    )

    if ($Item.ItemType -ne 'section-header') {
        return $true
    }

    Initialize-MenuSectionState -Menu $Menu

    if (-not $Item.Metadata.ContainsKey('SectionId')) {
        return $true
    }

    $sectionId = [string]$Item.Metadata.SectionId
    if (-not $Menu.SectionStates.ContainsKey($sectionId)) {
        return $true
    }

    return [bool]$Menu.SectionStates[$sectionId]
}

function Get-VisibleMenuIndices {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Menu
    )

    Initialize-MenuSectionState -Menu $Menu

    $visible = New-Object System.Collections.Generic.List[int]
    $currentSectionId = $null

    for ($i = 0; $i -lt $Menu.Items.Count; $i++) {
        $item = $Menu.Items[$i]

        if ($item.ItemType -eq 'section-header') {
            $visible.Add($i)
            if ($item.Metadata.ContainsKey('SectionId')) {
                $currentSectionId = [string]$item.Metadata.SectionId
            }
            else {
                $currentSectionId = $null
            }
            continue
        }

        if ($null -ne $currentSectionId -and $Menu.SectionStates.ContainsKey($currentSectionId) -and -not [bool]$Menu.SectionStates[$currentSectionId]) {
            continue
        }

        $visible.Add($i)
    }

    return @($visible)
}

function Get-VisibleMenuItem {
    param(
        [Parameter(Mandatory)]
        [pscustomobject]$MenuState,

        [Parameter(Mandatory)]
        [int]$VisibleIndex
    )

    $visibleIndices = Get-VisibleMenuIndices -Menu $MenuState.Menu
    if ($VisibleIndex -lt 0 -or $VisibleIndex -ge $visibleIndices.Count) {
        return $null
    }

    $rawIndex = [int]$visibleIndices[$VisibleIndex]
    return $MenuState.Menu.Items[$rawIndex]
}

function Get-SelectableVisibleIndices {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Menu
    )

    $visibleIndices = Get-VisibleMenuIndices -Menu $Menu
    $selectable = New-Object System.Collections.Generic.List[int]

    for ($i = 0; $i -lt $visibleIndices.Count; $i++) {
        $rawIndex = [int]$visibleIndices[$i]
        $item = $Menu.Items[$rawIndex]
        if (Test-MenuItemSelectable -Item $item) {
            $selectable.Add($i)
        }
    }

    return @($selectable)
}

function Get-NextSelectableVisibleIndex {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Menu,

        [Parameter(Mandatory)]
        [int]$CurrentIndex,

        [Parameter(Mandatory)]
        [int]$Direction
    )

    $selectableVisibleIndices = Get-SelectableVisibleIndices -Menu $Menu
    if ($selectableVisibleIndices.Count -eq 0) {
        return -1
    }

    $currentPosition = [Array]::IndexOf($selectableVisibleIndices, $CurrentIndex)
    if ($currentPosition -lt 0) {
        if ($Direction -ge 0) {
            return [int]$selectableVisibleIndices[0]
        }

        return [int]$selectableVisibleIndices[$selectableVisibleIndices.Count - 1]
    }

    $nextPosition = $currentPosition + $Direction
    if ($nextPosition -lt 0) {
        $nextPosition = $selectableVisibleIndices.Count - 1
    }
    elseif ($nextPosition -ge $selectableVisibleIndices.Count) {
        $nextPosition = 0
    }

    return [int]$selectableVisibleIndices[$nextPosition]
}

function Toggle-MenuSection {
    param(
        [Parameter(Mandatory)]
        [pscustomobject]$MenuState,

        [Parameter(Mandatory)]
        [int]$VisibleIndex
    )

    $visibleIndices = Get-VisibleMenuIndices -Menu $MenuState.Menu
    if ($VisibleIndex -lt 0 -or $VisibleIndex -ge $visibleIndices.Count) {
        return $false
    }

    $rawIndex = [int]$visibleIndices[$VisibleIndex]
    $item = $MenuState.Menu.Items[$rawIndex]
    if ($item.ItemType -ne 'section-header' -or -not $item.Metadata.ContainsKey('SectionId')) {
        return $false
    }

    $sectionId = [string]$item.Metadata.SectionId
    $MenuState.Menu.SectionStates[$sectionId] = -not [bool]$MenuState.Menu.SectionStates[$sectionId]
    Save-MenuSectionState -Menu $MenuState.Menu

    $updatedVisibleIndices = Get-VisibleMenuIndices -Menu $MenuState.Menu
    $maxIndex = [Math]::Max(0, $updatedVisibleIndices.Count - 1)
    $MenuState.Index = [Math]::Min($MenuState.Index, $maxIndex)
    $MenuState.ScrollOffset = [Math]::Min($MenuState.ScrollOffset, [Math]::Max(0, $maxIndex))
    return $true
}

function Add-DefaultMenuPath {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Menu,

        [string]$Path
    )

    if (-not $Menu.ContainsKey('Path')) {
        $Menu.Path = $Path
    }

    return $Menu
}

function Get-MainMenu {
    . (Join-Path $PSScriptRoot '..\menus\main.ps1')
    return (Add-DefaultMenuPath -Menu (New-MainMenu) -Path (Get-PlatformRoot))
}

function New-SwitchboardExplainerMenu {
    . (Join-Path $PSScriptRoot '..\menus\switchboard-explainer.ps1')
    return (Add-DefaultMenuPath -Menu (New-SwitchboardExplainerMenuDefinition) -Path (Get-PlatformRoot))
}

function New-VersionNotesMenu {
    . (Join-Path $PSScriptRoot '..\menus\version-notes.ps1')
    return (Add-DefaultMenuPath -Menu (New-VersionNotesMenuDefinition) -Path (Join-Path (Get-PlatformRoot) 'VERSION_NOTES.md'))
}

function Get-ProjectTypesMenu {
    . (Join-Path $PSScriptRoot '..\menus\project-types.ps1')
    return (Add-DefaultMenuPath -Menu (New-ProjectTypesMenu) -Path (Get-ProjectsRoot))
}

function Get-DirectoriesMenu {
    . (Join-Path $PSScriptRoot '..\menus\directories.ps1')
    return New-DirectoriesMenu
}

function Get-GlobalSettingsMenu {
    . (Join-Path $PSScriptRoot '..\menus\settings.ps1')
    return (Add-DefaultMenuPath -Menu (New-SettingsMenu) -Path (Get-DataRoot))
}

function New-DependenciesMenu {
    param(
        [string]$ModuleId
    )

    . (Join-Path $PSScriptRoot '..\menus\dependencies.ps1')
    return (New-DependenciesMenuDefinition -ModuleId $ModuleId)
}

function New-DependencyDetailsMenu {
    param(
        [Parameter(Mandatory)]
        [string]$DependencyId,

        [string]$ModuleId
    )

    . (Join-Path $PSScriptRoot '..\menus\dependency-details.ps1')
    return (New-DependencyDetailsMenuDefinition -DependencyId $DependencyId -ModuleId $ModuleId)
}

function New-MainMenuVisibilityMenu {
    . (Join-Path $PSScriptRoot '..\menus\main-menu-visibility.ps1')
    return (New-MainMenuVisibilityMenuDefinition)
}

function New-ProjectTypesSettingsMenu {
    . (Join-Path $PSScriptRoot '..\menus\project-types-settings.ps1')
    return (New-ProjectTypesSettingsMenuDefinition)
}

function New-DirectoryBrowserMenu {
    param(
        [Parameter(Mandatory)]
        [string]$Path
    )

    . (Join-Path $PSScriptRoot '..\menus\directory-browser.ps1')
    return (New-DirectoryBrowserMenuDefinition -Path $Path)
}

function New-FileOpenMenu {
    param(
        [Parameter(Mandatory)]
        [string]$FilePath
    )

    . (Join-Path $PSScriptRoot '..\menus\file-open.ps1')
    return (New-FileOpenMenuDefinition -FilePath $FilePath)
}

function New-CreateItemMenu {
    param(
        [Parameter(Mandatory)]
        [string]$Path
    )

    . (Join-Path $PSScriptRoot '..\menus\create-item.ps1')
    return (New-CreateItemMenuDefinition -Path $Path)
}

function New-PlacementOptionsMenu {
    param(
        [Parameter(Mandatory)]
        [string]$Path
    )

    . (Join-Path $PSScriptRoot '..\menus\placement-options.ps1')
    return (New-PlacementOptionsMenuDefinition -Path $Path)
}

function New-DeleteItemConfirmationMenu {
    param(
        [Parameter(Mandatory)]
        [string]$Path,

        [Parameter(Mandatory)]
        [bool]$IsDirectory
    )

    . (Join-Path $PSScriptRoot '..\menus\delete-item-confirmation.ps1')
    return (New-DeleteItemConfirmationMenuDefinition -Path $Path -IsDirectory $IsDirectory)
}

function New-DeleteCustomDirectoryConfirmationMenu {
    param(
        [Parameter(Mandatory)]
        [string]$Label,

        [Parameter(Mandatory)]
        [string]$Path,

        [int]$Index = -1
    )

    . (Join-Path $PSScriptRoot '..\menus\delete-custom-directory-confirmation.ps1')
    return (New-DeleteCustomDirectoryConfirmationMenuDefinition -Label $Label -Path $Path -Index $Index)
}

function New-ModuleMenu {
    param(
        [Parameter(Mandatory)]
        [string]$ModuleId
    )

    $module = Get-ModuleInfo -ModuleId $ModuleId
    if ($module.RootMenuFactory) {
        return (& $module.RootMenuFactory $module)
    }

    $projects = Get-ModuleProjects -ModuleId $ModuleId
    $items = @(
        (New-SectionHeader -Label 'Module Actions')
        (New-MenuItem -Label 'Create New Project' -ActionId 'project.create' -ActionContext @{ ModuleId = $ModuleId } -Metadata @{ InfoText = ("Creates a new {0} project inside this module's managed projects folder using the module blueprint." -f $module.Name) })
        (New-MenuItem -Label 'Dependencies' -ActionId 'settings.open-dependencies' -ActionContext @{ ModuleId = $ModuleId } -Metadata @{ InfoText = ("Opens the dependency screen filtered to {0}-related tooling." -f $module.Name) })
        (New-MenuItem -Label 'Module Settings' -ActionId 'settings.open-module-settings' -ActionContext @{ ModuleId = $ModuleId } -Metadata @{ InfoText = ("Opens module-wide settings for {0}. These settings affect new projects or shared tooling behavior for that project type." -f $module.Name) })
        (New-MenuItem -Label 'Open Projects Root' -ActionId 'project.reveal-in-explorer' -ActionContext @{ Path = $module.ProjectsRoot } -Metadata @{ InfoText = ("Opens the managed projects root for {0} in Windows Explorer." -f $module.Name) })
    )

    $items += New-SeparatorItem
    $items += New-SectionHeader -Label 'Projects'

    foreach ($project in $projects) {
        $projectInfo = if ($project.Source -eq 'indexed') {
            ("Opens the project menu for {0}. This project is indexed from an external or imported location." -f $project.Name)
        }
        else {
            ("Opens the project menu for {0}." -f $project.Name)
        }

        $items += New-MenuItem -Label $project.Name -SubMenu (New-ProjectMenu -ModuleId $ModuleId -ProjectPath $project.FullName) -Metadata @{ InfoText = $projectInfo }
    }

    if ($projects.Count -eq 0) {
        $items += New-MenuItem -Label '(No Projects Yet)' -ItemType 'separator'
    }

    return @{
        Title = "$($module.Name) Projects"
        Items = $items
        Path = $module.ProjectsRoot
    }
}

function New-ProjectMenu {
    param(
        [Parameter(Mandatory)]
        [string]$ModuleId,

        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    $module = Get-ModuleInfo -ModuleId $ModuleId
    if ($module.ProjectMenuFactory) {
        return (& $module.ProjectMenuFactory $module $ProjectPath)
    }

    $projectName = Split-Path -Path $ProjectPath -Leaf
    $items = @(
        (New-SectionHeader -Label 'Project Actions')
        (New-MenuItem -Label 'Open Terminal' -ActionId 'project.open-terminal' -ActionContext @{ Path = $ProjectPath } -Metadata @{ InfoText = 'Opens a terminal already rooted in this project folder.' })
        (New-MenuItem -Label 'Open In Explorer' -ActionId 'project.reveal-in-explorer' -ActionContext @{ Path = $ProjectPath } -Metadata @{ InfoText = 'Opens this project in Windows Explorer.' })
        (New-MenuItem -Label 'Browse Files' -ActionId 'project.browse' -ActionContext @{ Path = $ProjectPath } -Metadata @{ InfoText = 'Opens the built-in file browser for this project.' })
    )

    $items += New-SeparatorItem
    $items += New-SectionHeader -Label "$($module.Name) Workflows"

    foreach ($action in $module.ProjectActions) {
        $actionInfo = switch ($action.ActionId) {
            'python.run' { 'Runs the main Python workflow for this project using the module-defined command or pattern.' }
            'python.test' { 'Runs the Python test workflow for this project.' }
            'python.project-settings' { 'Opens project-level settings for this Python project.' }
            default { ("Runs the {0} workflow for this project." -f $action.Label) }
        }

        $items += New-MenuItem -Label $action.Label -ActionId $action.ActionId -ActionContext @{ ModuleId = $ModuleId; ProjectPath = $ProjectPath } -Metadata @{ InfoText = $actionInfo }
    }

    return @{
        Title = "$projectName ($ModuleId)"
        Items = $items
        Path = $ProjectPath
    }
}
