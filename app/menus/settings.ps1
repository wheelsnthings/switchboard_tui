function New-SettingsMenu {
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
        (New-MenuItem -Label 'Open Global Settings' -ActionId 'settings.open-global-settings')
        (New-MenuItem -Label 'Dependencies' -ActionId 'settings.open-dependencies')
        (New-MenuItem -Label 'Main Menu Visibility' -ActionId 'settings.open-main-menu-visibility')
    )

    $items += New-SeparatorItem
    $items += New-SectionHeader -Label 'Environment'
    $items += New-MenuItem -Label ("User Name: {0}" -f $userName) -ItemType 'separator'
    $items += New-MenuItem -Label ("User Profile: {0}" -f $userProfilePath) -ItemType 'separator'

    $modules = @(Get-RegisteredModules)
    if ($modules.Count -gt 0) {
        $items += New-SeparatorItem
        $items += New-SectionHeader -Label 'Module Settings'

        foreach ($module in $modules) {
            $items += New-MenuItem -Label ("Open {0} Settings" -f $module.Name) -ActionId 'settings.open-module-settings' -ActionContext @{ ModuleId = $module.Id }
        }
    }

    return @{
        Title = 'Global Settings'
        Items = $items
        MenuType = 'GlobalSettingsMenu'
    }
}
