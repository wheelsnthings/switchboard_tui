function New-PlacementOptionsMenuDefinition {
    param(
        [Parameter(Mandatory)]
        [string]$Path
    )

    if ($null -eq $script:AppState.CopiedItem) {
        return @{
            Title = 'Place Staged Item'
            Items = @(
                (New-MenuItem -Label '(Clipboard Empty)' -ItemType 'separator')
            )
            Path = $Path
            MenuType = 'PlacementOptionsMenu'
        }
    }

    $itemType = if ($script:AppState.CopiedItem.IsDirectory) { 'Folder' } else { 'File' }

    return @{
        Title = "Place Staged $itemType"
        Items = @(
            (New-MenuItem -Label 'Copy Exact' -ActionId 'files.paste-item' -ActionContext @{ Path = $Path; Operation = 'copy'; NamingMode = 'exact' })
            (New-MenuItem -Label 'Copy With New Name' -ActionId 'files.paste-item' -ActionContext @{ Path = $Path; Operation = 'copy'; NamingMode = 'rename' })
            (New-MenuItem -Label 'Move Exact' -ActionId 'files.paste-item' -ActionContext @{ Path = $Path; Operation = 'move'; NamingMode = 'exact' })
            (New-MenuItem -Label 'Move With New Name' -ActionId 'files.paste-item' -ActionContext @{ Path = $Path; Operation = 'move'; NamingMode = 'rename' })
        )
        Path = $Path
        MenuType = 'PlacementOptionsMenu'
    }
}
