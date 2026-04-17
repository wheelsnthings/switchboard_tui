function Invoke-SettingsToggleKioskMode {
    param($Context)

    function Replace-SettingsMenuPreservingSelection {
        $currentMenuState = Get-CurrentMenu
        $selectedIndex = 0
        $scrollOffset = 0

        if ($null -ne $currentMenuState) {
            $selectedIndex = [int]$currentMenuState.Index
            $scrollOffset = [int]$currentMenuState.ScrollOffset
        }

        Replace-CurrentMenu -Menu (Get-GlobalSettingsMenu)

        $updatedMenuState = Get-CurrentMenu
        if ($null -eq $updatedMenuState) {
            return
        }

        $visibleIndices = Get-VisibleMenuIndices -Menu $updatedMenuState.Menu
        if ($visibleIndices.Count -eq 0) {
            return
        }

        $selectableVisibleIndices = Get-SelectableVisibleIndices -Menu $updatedMenuState.Menu
        if ($selectableVisibleIndices.Count -eq 0) {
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

    $enabled = -not (Get-GlobalKioskModeEnabled)
    Set-GlobalKioskModeEnabled -Enabled $enabled
    if ($script:AppState) {
        $script:AppState.KioskModeEnabled = $enabled
    }

    Sync-TuiKioskMode
    Replace-SettingsMenuPreservingSelection

    if ($enabled) {
        Set-TuiNotification -Message 'Kiosk mode enabled.' -DurationMs 2500
    }
    else {
        Set-TuiNotification -Message 'Kiosk mode disabled.' -DurationMs 2500
    }
}
