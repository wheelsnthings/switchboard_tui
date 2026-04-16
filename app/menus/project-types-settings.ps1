function New-ProjectTypesSettingsMenuDefinition {
    $solid = [char]0x2588
    $faded = [char]0x2591

    $items = @(
        (New-SectionHeader -Label 'Visibility')
    )

    foreach ($module in (Get-RegisteredModules)) {
        $visibilityKey = "project-types.$($module.Id)"
        $indicator = if (Test-MenuVisibilityEnabled -Key $visibilityKey) { $solid } else { $faded }
        $items += New-MenuItem -Label ("{0} {1}" -f $indicator, $module.Name) -ActionId 'settings.toggle-project-type-visibility' -ActionContext @{ VisibilityKey = $visibilityKey }
    }

    return @{
        Title = 'Project Types Settings'
        Items = $items
        MenuType = 'ProjectTypesSettingsMenu'
    }
}
