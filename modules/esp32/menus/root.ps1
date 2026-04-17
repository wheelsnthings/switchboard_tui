function New-Esp32ModuleMenu {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Module
    )

    $projects = Get-ModuleProjects -ModuleId $Module.Id
    $items = @(
        (New-SectionHeader -Label 'Module Actions')
        (New-MenuItem -Label 'Create New Project' -ActionId 'project.create' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Creates a new managed ESP32 PlatformIO project from the ESP32 blueprint.' })
        (New-MenuItem -Label 'Import Existing PlatformIO Project' -ActionId 'esp32.import-project' -Metadata @{ InfoText = 'Registers an existing PlatformIO project with Switchboard without moving it into the managed projects folder.' })
        (New-MenuItem -Label 'Dependencies' -ActionId 'settings.open-dependencies' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Opens the dependency screen filtered to ESP32 tooling, shared setup, and AI tools relevant to firmware work.' })
        (New-MenuItem -Label 'Module Settings' -ActionId 'settings.open-module-settings' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Opens shared ESP32 settings such as PlatformIO command location, default board, default environment, and AI tool.' })
        (New-MenuItem -Label 'Open Projects Root' -ActionId 'project.reveal-in-explorer' -ActionContext @{ Path = $Module.ProjectsRoot } -Metadata @{ InfoText = 'Opens the managed ESP32 projects folder in Windows Explorer.' })
    )

    $items += New-SeparatorItem
    $items += New-SectionHeader -Label 'Projects'

    foreach ($project in $projects) {
        $label = $project.Name
        if ($project.Source -eq 'indexed') {
            $label = "$label [Imported]"
        }

        $projectInfo = if ($project.Source -eq 'indexed') {
            ("Opens the ESP32 project menu for {0}. This project was imported and remains outside the managed root." -f $project.Name)
        }
        else {
            ("Opens the ESP32 project menu for {0}." -f $project.Name)
        }

        $items += New-MenuItem -Label $label -SubMenu (New-ProjectMenu -ModuleId $Module.Id -ProjectPath $project.FullName) -Metadata @{ InfoText = $projectInfo }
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
