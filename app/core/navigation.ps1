function Open-Menu {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Menu
    )

    Push-Menu -Menu $Menu
}

function Replace-CurrentMenu {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Menu
    )

    $current = Get-CurrentMenu
    if ($null -eq $current) {
        Push-Menu -Menu $Menu
        return
    }

    $current.Menu = $Menu
    Initialize-MenuSectionState -Menu $current.Menu
    $current.Index = 0
    $current.ScrollOffset = 0
}

function Get-MenuRebuilder {
    param(
        [Parameter(Mandatory)]
        [pscustomobject]$MenuState
    )

    $menu = $MenuState.Menu
    switch ($menu.MenuType) {
        'DirectoryBrowser' {
            $path = $menu.Path
            return {
                New-DirectoryBrowserMenu -Path $path
            }.GetNewClosure()
        }
        'DirectoriesMenu' {
            return {
                Get-DirectoriesMenu
            }.GetNewClosure()
        }
        default {
            return $null
        }
    }
}

function Refresh-MenuState {
    param(
        [Parameter(Mandatory)]
        [pscustomobject]$MenuState
    )

    $rebuilder = Get-MenuRebuilder -MenuState $MenuState
    if ($null -eq $rebuilder) {
        return $false
    }

    $existingSectionState = $null
    if ($MenuState.Menu.ContainsKey('SectionStates')) {
        $existingSectionState = $MenuState.Menu.SectionStates
    }

    $MenuState.Menu = & $rebuilder
    Initialize-MenuSectionState -Menu $MenuState.Menu -ExistingState $existingSectionState
    $MenuState.Index = 0
    $MenuState.ScrollOffset = 0
    return $true
}

function Refresh-CurrentMenuState {
    $current = Get-CurrentMenu
    if ($null -eq $current) {
        return $false
    }

    return (Refresh-MenuState -MenuState $current)
}

function Pop-ToNearestMenuType {
    param(
        [Parameter(Mandatory)]
        [string[]]$MenuTypes
    )

    while ($script:AppState.MenuStack.Count -gt 0) {
        $current = Get-CurrentMenu
        if ($null -eq $current) {
            break
        }

        if ($current.Menu.MenuType -in $MenuTypes) {
            return $current
        }

        if ($script:AppState.MenuStack.Count -gt 1) {
            $script:AppState.MenuStack.RemoveAt($script:AppState.MenuStack.Count - 1)
        }
        else {
            break
        }
    }

    return $null
}

function Refresh-NearestMenuByType {
    param(
        [Parameter(Mandatory)]
        [string[]]$MenuTypes
    )

    $target = Pop-ToNearestMenuType -MenuTypes $MenuTypes
    if ($null -eq $target) {
        return $false
    }

    return (Refresh-MenuState -MenuState $target)
}

function Invoke-SelectedMenuItem {
    param(
        [Parameter(Mandatory)]
        [pscustomobject]$MenuState,

        [Parameter(Mandatory)]
        [int]$SelectionIndex
    )

    $item = Get-VisibleMenuItem -MenuState $MenuState -VisibleIndex $SelectionIndex
    if ($null -eq $item) {
        return
    }

    if ($item.ItemType -eq 'section-header') {
        [void](Toggle-MenuSection -MenuState $MenuState -VisibleIndex $SelectionIndex)
        return
    }

    if ($item.SubMenu) {
        Open-Menu -Menu $item.SubMenu
        return
    }

    if ($item.ActionId) {
        Invoke-ActionById -Id $item.ActionId -Context $item.ActionContext
    }
}
