function Initialize-PlatformFiles {
    Initialize-LocalConfigFile
    Ensure-DirectoryExists -Path (Get-WorkspaceRoot)
    Ensure-DirectoryExists -Path (Get-ProjectsRoot)
    Ensure-DirectoryExists -Path (Get-LogsRoot)
    Ensure-FileExists -Path (Get-AppStatePath) -DefaultContent "{}"
    Ensure-FileExists -Path (Get-GlobalSettingsPath) -DefaultContent "{}"
    Ensure-FileExists -Path (Join-Path (Get-DataRoot) 'project-index.json') -DefaultContent "[]"
    Ensure-FileExists -Path (Join-Path (Get-LogsRoot) 'tui-error.log')
    Ensure-FileExists -Path (Join-Path (Get-LogsRoot) 'tui-action.log')
    Ensure-DirectoryExists -Path (Get-ModuleSettingsRoot)
}

function Start-TuiPlatform {
    try {
        Initialize-PlatformFiles
        Initialize-AppState
        Stop-OrphanedKioskOverlayProcesses
        $script:AppState.KioskModeEnabled = Get-GlobalKioskModeEnabled
        Register-BuiltInActions
        Register-Modules
        Sync-MenuVisibilityDefaults
        Set-TuiWindowTitle -Title 'Switchboard'
        Set-TuiWindowPlacement
        Sync-TuiKioskMode
        Set-TuiTheme
        Set-CursorVisibility -Visible $false
        Push-Menu -Menu (Get-MainMenu)
        $needsFullRedraw = $true

        while ($script:AppState.Running) {
            $menuState = Get-CurrentMenu
            $menu = $menuState.Menu
            $visibleIndices = Get-VisibleMenuIndices -Menu $menu
            $selectableVisibleIndices = Get-SelectableVisibleIndices -Menu $menu

            if ($needsFullRedraw) {
                Show-Menu -MenuState $menuState
                $needsFullRedraw = $false
                $script:AppState.NotificationDirty = $false
                $visibleIndices = @($menu.RenderState.VisibleIndices)
                $selectableVisibleIndices = Get-SelectableVisibleIndices -Menu $menu
            }

            if ([Console]::KeyAvailable) {
                $key = Read-MenuKey
                if ($script:AppState.Notification) {
                    Clear-TuiNotification
                    if ($menu.RenderState) {
                        Redraw-MenuViewport -MenuState $menuState
                        $script:AppState.NotificationDirty = $false
                    }
                }
                $visibleIndices = Get-VisibleMenuIndices -Menu $menu
                $selectableVisibleIndices = Get-SelectableVisibleIndices -Menu $menu

                if ((($key.Modifiers -band [ConsoleModifiers]::Control) -ne 0) -and $key.Key -eq 'N') {
                    if ($menu.MenuType -eq 'DirectoryBrowser' -and $menu.Path) {
                        Open-Menu -Menu (New-CreateItemMenu -Path $menu.Path)
                        $needsFullRedraw = $true
                    }
                    continue
                }

                if ((($key.Modifiers -band [ConsoleModifiers]::Control) -ne 0) -and $key.Key -eq 'Y') {
                    if ($menu.MenuType -eq 'DirectoryBrowser' -and $visibleIndices.Count -gt 0) {
                        $selectedItem = Get-VisibleMenuItem -MenuState $menuState -VisibleIndex $menuState.Index
                        if ($selectedItem.Path) {
                            Invoke-ActionById -Id 'files.copy-item' -Context @{ Path = $selectedItem.Path; IsDirectory = [bool]$selectedItem.IsDirectory }
                        }
                    }
                    continue
                }

                if ((($key.Modifiers -band [ConsoleModifiers]::Control) -ne 0) -and $key.Key -eq 'Backspace') {
                    if ($menu.MenuType -eq 'DirectoriesMenu' -and $visibleIndices.Count -gt 0) {
                        $selectedItem = Get-VisibleMenuItem -MenuState $menuState -VisibleIndex $menuState.Index
                        if ($selectedItem.ItemType -eq 'saved-directory') {
                            $customIndex = -1
                            if ($selectedItem.Metadata.ContainsKey('CustomDirectoryIndex')) {
                                $customIndex = [int]$selectedItem.Metadata.CustomDirectoryIndex
                            }
                            Open-Menu -Menu (New-DeleteCustomDirectoryConfirmationMenu -Label $selectedItem.Label -Path $selectedItem.Path -Index $customIndex)
                            $needsFullRedraw = $true
                        }
                    }
                    elseif ($menu.MenuType -eq 'DirectoryBrowser' -and $visibleIndices.Count -gt 0) {
                        $selectedItem = Get-VisibleMenuItem -MenuState $menuState -VisibleIndex $menuState.Index
                        if ($selectedItem.Path) {
                            Open-Menu -Menu (New-DeleteItemConfirmationMenu -Path $selectedItem.Path -IsDirectory ([bool]$selectedItem.IsDirectory))
                            $needsFullRedraw = $true
                        }
                    }
                    continue
                }

                if ((($key.Modifiers -band [ConsoleModifiers]::Control) -ne 0) -and $key.Key -eq 'T') {
                    $targetPath = $menu.Path
                    if ([string]::IsNullOrWhiteSpace($targetPath)) {
                        $targetPath = Get-PlatformRoot
                    }
                    Invoke-ActionById -Id 'project.open-terminal' -Context @{ Path = $targetPath; SuppressMessage = $true }
                    $needsFullRedraw = $true
                    continue
                }

                switch ($key.Key) {
                    'I' {
                        $script:AppState.InfoPaneVisible = -not $script:AppState.InfoPaneVisible
                        Save-AppStateSnapshot
                        $needsFullRedraw = $true
                        continue
                    }
                    'Q' {
                        $script:AppState.Running = $false
                        continue
                    }
                    'Escape' {
                        $script:AppState.Running = $false
                        continue
                    }
                    'UpArrow' {
                        if ($selectableVisibleIndices.Count -eq 0) {
                            continue
                        }
                    $previousIndex = $menuState.Index
                    $menuState.Index = Get-NextSelectableVisibleIndex -Menu $menu -CurrentIndex $menuState.Index -Direction -1
                    $needsRedraw = $false
                    if ($menuState.Index -lt $menuState.ScrollOffset) {
                        $menuState.ScrollOffset = $menuState.Index
                        $needsRedraw = $true
                    }
                    elseif ($menuState.Index -ge ($menuState.ScrollOffset + $menu.RenderState.MaxVisibleItems)) {
                        $menuState.ScrollOffset = $menuState.Index - $menu.RenderState.MaxVisibleItems + 1
                        $needsRedraw = $true
                    }
                    if ($needsRedraw -or $script:AppState.InfoPaneVisible) {
                        Redraw-MenuViewport -MenuState $menuState
                    }
                    else {
                        Update-SelectionCursor -MenuState $menuState -PreviousIndex $previousIndex
                    }
                    continue
                }
                'DownArrow' {
                    if ($selectableVisibleIndices.Count -eq 0) {
                        continue
                        }
                        $previousIndex = $menuState.Index
                    $menuState.Index = Get-NextSelectableVisibleIndex -Menu $menu -CurrentIndex $menuState.Index -Direction 1
                    $needsRedraw = $false
                    if ($menuState.Index -lt $menuState.ScrollOffset) {
                        $menuState.ScrollOffset = $menuState.Index
                        $needsRedraw = $true
                    }
                    elseif ($menuState.Index -ge ($menuState.ScrollOffset + $menu.RenderState.MaxVisibleItems)) {
                        $menuState.ScrollOffset = $menuState.Index - $menu.RenderState.MaxVisibleItems + 1
                        $needsRedraw = $true
                    }
                    if ($needsRedraw -or $script:AppState.InfoPaneVisible) {
                        Redraw-MenuViewport -MenuState $menuState
                    }
                    else {
                        Update-SelectionCursor -MenuState $menuState -PreviousIndex $previousIndex
                    }
                    continue
                }
                    'Enter' {
                        if ($visibleIndices.Count -eq 0) {
                            continue
                        }
                        Invoke-SelectedMenuItem -MenuState $menuState -SelectionIndex $menuState.Index
                        $needsFullRedraw = $true
                        continue
                    }
                    'RightArrow' {
                        if ($visibleIndices.Count -eq 0) {
                            continue
                        }
                        Invoke-SelectedMenuItem -MenuState $menuState -SelectionIndex $menuState.Index
                        $needsFullRedraw = $true
                        continue
                    }
                    'Backspace' {
                        Pop-Menu
                        $needsFullRedraw = $true
                        continue
                    }
                    'LeftArrow' {
                        Pop-Menu
                        $needsFullRedraw = $true
                        continue
                    }
                }
            }
            else {
                $now = Get-Date
                if ($script:AppState.NotificationDirty -and $menu.RenderState) {
                    Redraw-MenuViewport -MenuState $menuState
                    $script:AppState.NotificationDirty = $false
                }

                if ($script:AppState.Notification -and $script:AppState.Notification.PSObject.Properties.Name -contains 'ExpiresAt') {
                    if ($script:AppState.Notification.ExpiresAt -le $now) {
                        Clear-TuiNotification
                        if ($menu.RenderState) {
                            Redraw-MenuViewport -MenuState $menuState
                            $script:AppState.NotificationDirty = $false
                        }
                    }
                }

                if ((($now - $script:AppState.LastFocusPoll).TotalMilliseconds) -ge $script:AppState.FocusPollIntervalMs) {
                    Update-HeaderDynamicStatus
                    $script:AppState.LastFocusPoll = $now
                }

                if ((($now - $script:AppState.LastHeaderTimePoll).TotalMilliseconds) -ge $script:AppState.HeaderTimePollIntervalMs) {
                    Update-HeaderDynamicStatus
                    $script:AppState.LastHeaderTimePoll = $now
                }

                if ((($now - $script:AppState.LastBlinkUpdate).TotalMilliseconds) -ge $script:AppState.BlinkIntervalMs) {
                    $nextIndex = $script:AppState.BlinkFrameIndex + $script:AppState.BlinkDirection
                    $maxIndex = $script:AppState.BlinkFrames.Count - 1

                    if ($nextIndex -gt $maxIndex) {
                        $script:AppState.BlinkDirection = -1
                        $nextIndex = $maxIndex - 1
                    }
                    elseif ($nextIndex -lt 0) {
                        $script:AppState.BlinkDirection = 1
                        $nextIndex = 1
                    }

                    $script:AppState.BlinkFrameIndex = $nextIndex
                    $script:AppState.LastBlinkUpdate = $now
                    Refresh-BlinkCursor -MenuState $menuState
                }

                if ($menu.RenderState) {
                    $changedConnectionIndices = @(Update-AsciiBoardAnimationState)
                    if ($changedConnectionIndices.Count -gt 0) {
                        Render-AsciiBoardConnectionChanges -MenuState $menuState -ConnectionIndices $changedConnectionIndices
                    }
                }

                Start-Sleep -Milliseconds 20
            }
        }
    }
    catch {
        Write-TuiLog -Message ($_ | Out-String)
        throw
    }
    finally {
        try {
            Exit-TuiKioskMode
        }
        catch {
            Write-TuiLog -Message ("Exit-TuiKioskMode failed: {0}" -f ($_ | Out-String))
        }
        Save-AppStateSnapshot
        Set-CursorVisibility -Visible $true
        Clear-Host
    }
}
