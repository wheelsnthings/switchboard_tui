function New-ProjectTypesSettingsMenuDefinition {
    $solid = [char]0x2588
    $faded = [char]0x2591

    $items = @(
        (New-SectionHeader -Label 'Visibility')
    )

    foreach ($module in (Get-RegisteredModules)) {
        $visibilityKey = "project-types.$($module.Id)"
        $indicator = if (Test-MenuVisibilityEnabled -Key $visibilityKey) { $solid } else { $faded }
        $infoText = if (Test-MenuVisibilityEnabled -Key $visibilityKey) {
            ("This project type is currently visible on the Project Types screen. Press Enter to hide {0}." -f $module.Name)
        }
        else {
            ("This project type is currently hidden on the Project Types screen. Press Enter to show {0} again." -f $module.Name)
        }

        $items += New-MenuItem -Label ("{0} {1}" -f $indicator, $module.Name) -ActionId 'settings.toggle-project-type-visibility' -ActionContext @{ VisibilityKey = $visibilityKey } -Metadata @{ InfoText = $infoText }
    }

    return @{
        Title = 'Project Types Settings'
        Items = $items
        MenuType = 'ProjectTypesSettingsMenu'
    }
}
