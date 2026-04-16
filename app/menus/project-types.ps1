function New-ProjectTypesMenu {
    $items = @(
        (New-SectionHeader -Label 'Available Modules')
    )

    foreach ($module in (Get-RegisteredModules)) {
        $visibilityKey = "project-types.$($module.Id)"
        if (Test-MenuVisibilityEnabled -Key $visibilityKey) {
            $items += New-MenuItem -Label $module.Name -SubMenu (New-ModuleMenu -ModuleId $module.Id)
        }
    }

    $items += New-SeparatorItem
    $items += New-SectionHeader -Label 'Settings'
    $items += New-MenuItem -Label 'Project Types Settings' -ActionId 'settings.open-project-types-settings'

    return @{
        Title = 'Project Types'
        Items = $items
        MenuType = 'ProjectTypesMenu'
    }
}
