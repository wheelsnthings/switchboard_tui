function Invoke-SettingsToggleProjectTypeVisibility {
    param($Context)

    function Refresh-OpenProjectTypesMenuState {
        foreach ($menuState in $script:AppState.MenuStack) {
            if ($menuState.Menu.MenuType -ne 'ProjectTypesMenu') {
                continue
            }

            $selectedIndex = [int]$menuState.Index
            $scrollOffset = [int]$menuState.ScrollOffset
            $menuState.Menu = Get-ProjectTypesMenu

            $visibleIndices = Get-VisibleMenuIndices -Menu $menuState.Menu
            if ($visibleIndices.Count -eq 0) {
                $menuState.Index = 0
                $menuState.ScrollOffset = 0
                continue
            }

            $selectableVisibleIndices = Get-SelectableVisibleIndices -Menu $menuState.Menu
            if ($selectableVisibleIndices.Count -eq 0) {
                $menuState.Index = 0
                $menuState.ScrollOffset = 0
                continue
            }

            if ($selectedIndex -gt ($visibleIndices.Count - 1)) {
                $selectedIndex = $visibleIndices.Count - 1
            }

            if (-not ($selectableVisibleIndices -contains $selectedIndex)) {
                $selectedIndex = [int]$selectableVisibleIndices[0]
            }

            $menuState.Index = $selectedIndex
            $menuState.ScrollOffset = [Math]::Max(0, [Math]::Min($scrollOffset, $selectedIndex))
        }
    }

    function Replace-ProjectTypesSettingsMenuPreservingSelection {
        $currentMenuState = Get-CurrentMenu
        $selectedIndex = 0
        $scrollOffset = 0

        if ($null -ne $currentMenuState) {
            $selectedIndex = [int]$currentMenuState.Index
            $scrollOffset = [int]$currentMenuState.ScrollOffset
        }

        Replace-CurrentMenu -Menu (New-ProjectTypesSettingsMenu)

        $updatedMenuState = Get-CurrentMenu
        if ($null -eq $updatedMenuState) {
            return
        }

        $visibleIndices = Get-VisibleMenuIndices -Menu $updatedMenuState.Menu
        if ($visibleIndices.Count -eq 0) {
            $updatedMenuState.Index = 0
            $updatedMenuState.ScrollOffset = 0
            return
        }

        $selectableVisibleIndices = Get-SelectableVisibleIndices -Menu $updatedMenuState.Menu
        if ($selectableVisibleIndices.Count -eq 0) {
            $updatedMenuState.Index = 0
            $updatedMenuState.ScrollOffset = 0
            return
        }

        if ($selectedIndex -gt ($visibleIndices.Count - 1)) {
            $selectedIndex = $visibleIndices.Count - 1
        }

        if (-not ($selectableVisibleIndices -contains $selectedIndex)) {
            $selectedIndex = [int]$selectableVisibleIndices[0]
        }

        $updatedMenuState.Index = $selectedIndex
        $updatedMenuState.ScrollOffset = [Math]::Max(0, [Math]::Min($scrollOffset, $selectedIndex))
    }

    $key = [string]$Context.VisibilityKey
    if ([string]::IsNullOrWhiteSpace($key)) {
        Show-Message -Message 'Visibility key was missing.'
        return
    }

    Set-MenuVisibilityEnabled -Key $key -Enabled (-not (Test-MenuVisibilityEnabled -Key $key))
    Refresh-OpenProjectTypesMenuState
    Replace-ProjectTypesSettingsMenuPreservingSelection
}
