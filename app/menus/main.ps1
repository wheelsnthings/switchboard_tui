function New-MainMenu {
    $items = @()

    if (Test-MenuVisibilityEnabled -Key 'main.directories') {
        $items += New-MenuItem -Label 'Directories' -ActionId 'browser.open-directories-menu'
    }

    if (Test-MenuVisibilityEnabled -Key 'main.project-types') {
        $items += New-MenuItem -Label 'Project Types' -SubMenu (Get-ProjectTypesMenu)
    }

    $items += New-MenuItem -Label 'Global Settings' -SubMenu (Get-GlobalSettingsMenu)

    $items += New-MenuItem -Label 'Close Switchboard' -ActionId 'app.exit'

    return @{
        Title = 'Main Menu'
        Items = $items
        MenuType = 'MainMenu'
    }
}
