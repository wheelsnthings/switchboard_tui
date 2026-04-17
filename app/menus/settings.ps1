function New-SettingsMenu {
    $solid = [char]0x2588
    $faded = [char]0x2591
    $kioskModeEnabled = Get-GlobalKioskModeEnabled
    $kioskIndicator = if ($kioskModeEnabled) { $solid } else { $faded }
    $userName = [Environment]::UserName
    if ([string]::IsNullOrWhiteSpace($userName)) {
        $userName = '(unknown)'
    }

    $userProfilePath = [Environment]::GetFolderPath('UserProfile')
    if ([string]::IsNullOrWhiteSpace($userProfilePath)) {
        $userProfilePath = '(unknown)'
    }

    $items = @(
        (New-SectionHeader -Label 'Global Settings')
        (New-MenuItem -Label ("{0} Kiosk Mode" -f $kioskIndicator) -ActionId 'settings.toggle-kiosk-mode' -Metadata @{ InfoText = 'Toggles Switchboard kiosk behavior. When enabled, Switchboard keeps itself topmost and sets the Windows taskbar to auto-hide while the app is running.' })
        (New-MenuItem -Label 'Open Global Settings' -ActionId 'settings.open-global-settings' -Metadata @{ InfoText = 'Opens the raw global settings file so you can inspect or edit the platform-wide JSON directly.' })
        (New-MenuItem -Label 'Dependencies' -ActionId 'settings.open-dependencies' -Metadata @{ InfoText = 'Shows dependency status and related install/recheck actions for tools Switchboard relies on.' })
        (New-MenuItem -Label 'Main Menu Visibility' -ActionId 'settings.open-main-menu-visibility' -Metadata @{ InfoText = 'Lets you hide or show entries on the top-level main menu.' })
    )

    $items += New-SeparatorItem
    $items += New-SectionHeader -Label 'Environment'
    $items += New-MenuItem -Label ("User Name: {0}" -f $userName) -ItemType 'separator' -Metadata @{ InfoText = 'Shows the Windows user account currently running Switchboard.' }
    $items += New-MenuItem -Label ("User Profile: {0}" -f $userProfilePath) -ItemType 'separator' -Metadata @{ InfoText = 'Shows the current Windows user profile path.' }

    $modules = @(Get-RegisteredModules)
    if ($modules.Count -gt 0) {
        $items += New-SeparatorItem
        $items += New-SectionHeader -Label 'Module Settings'

        foreach ($module in $modules) {
            $items += New-MenuItem -Label ("Open {0} Settings" -f $module.Name) -ActionId 'settings.open-module-settings' -ActionContext @{ ModuleId = $module.Id } -Metadata @{ InfoText = ("Opens the shared module settings for {0}." -f $module.Name) }
        }
    }

    return @{
        Title = 'Global Settings'
        Items = $items
        MenuType = 'GlobalSettingsMenu'
    }
}
