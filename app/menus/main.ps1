function New-MainMenu {
    $items = @()

    if (Test-MenuVisibilityEnabled -Key 'main.directories') {
        $items += New-MenuItem -Label 'Directories' -ActionId 'browser.open-directories-menu' -Metadata @{ InfoText = 'Opens the directory browser hub. This is where you jump into scanned drives, user folders, and saved custom directories outside the project-type system.' }
    }

    if (Test-MenuVisibilityEnabled -Key 'main.project-types') {
        $items += New-MenuItem -Label 'Project Types' -SubMenu (Get-ProjectTypesMenu) -Metadata @{ InfoText = 'Opens the project-type selector. This is the main entry point for managed projects like ESP32, Web App, General Work, and Python.' }
    }

    $items += New-MenuItem -Label 'What Is A Switchboard?' -SubMenu (New-SwitchboardExplainerMenu) -Metadata @{ InfoText = 'Opens a short in-app article explaining what a telephone switchboard was and why this app uses that name.' }

    $items += New-MenuItem -Label 'Global Settings' -ActionId 'app.open-settings' -Metadata @{ InfoText = 'Opens platform-wide settings, dependency checks, visibility settings, and per-module settings.' }

    $items += New-MenuItem -Label 'Close Switchboard' -ActionId 'app.exit' -Metadata @{ InfoText = 'Closes the Switchboard TUI.' }

    $items += New-MenuItem -Label 'Version 2.7' -SubMenu (New-VersionNotesMenu) -Metadata @{ InfoText = 'Opens the release notes for this Switchboard version.' }

    return @{
        Title = 'Main Menu'
        Items = $items
        MenuType = 'MainMenu'
    }
}
