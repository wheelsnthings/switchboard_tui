function New-Esp32ModuleMenu {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Module
    )

    $projects = Get-ModuleProjects -ModuleId $Module.Id
    $items = @(
        (New-SectionHeader -Label 'Module Actions')
        (New-MenuItem -Label 'Create New Project' -ActionId 'project.create' -ActionContext @{ ModuleId = $Module.Id })
        (New-MenuItem -Label 'Import Existing PlatformIO Project' -ActionId 'esp32.import-project')
        (New-MenuItem -Label 'Module Settings' -ActionId 'settings.open-module-settings' -ActionContext @{ ModuleId = $Module.Id })
        (New-MenuItem -Label 'Open Projects Root' -ActionId 'project.reveal-in-explorer' -ActionContext @{ Path = $Module.ProjectsRoot })
    )

    $items += New-SeparatorItem
    $items += New-SectionHeader -Label 'Projects'

    foreach ($project in $projects) {
        $label = $project.Name
        if ($project.Source -eq 'indexed') {
            $label = "$label [Imported]"
        }

        $items += New-MenuItem -Label $label -SubMenu (New-ProjectMenu -ModuleId $Module.Id -ProjectPath $project.FullName)
    }

    if ($projects.Count -eq 0) {
        $items += New-MenuItem -Label '(No Projects Yet)' -ItemType 'separator'
    }

    return @{
        Title = "$($Module.Name) Projects"
        Items = $items
        Path = $Module.ProjectsRoot
    }
}
