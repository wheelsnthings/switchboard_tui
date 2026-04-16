function New-MainMenuVisibilityMenuDefinition {
    $solid = [char]0x2588
    $faded = [char]0x2591

    $items = @(
        (New-SectionHeader -Label 'Visibility')
    )

    $mainItems = @(
        @{ Label = 'Directories'; Key = 'main.directories' }
        @{ Label = 'Project Types'; Key = 'main.project-types' }
    )

    foreach ($item in $mainItems) {
        $isVisible = Test-MenuVisibilityEnabled -Key $item.Key
        $indicator = if ($isVisible) { $solid } else { $faded }
        $label = ("{0} {1}" -f $indicator, $item.Label)

        $items += New-MenuItem -Label $label -ActionId 'settings.toggle-main-menu-visibility' -ActionContext @{ VisibilityKey = $item.Key }
    }

    return @{
        Title = 'Main Menu Visibility'
        Items = $items
        MenuType = 'MainMenuVisibilityMenu'
    }
}
