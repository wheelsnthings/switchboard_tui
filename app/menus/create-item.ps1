function New-CreateItemMenuDefinition {
    param(
        [Parameter(Mandatory)]
        [string]$Path
    )

    $resolvedPath = $Path
    $items = @(
        (New-MenuItem -Label 'New Folder' -ActionId 'files.create-folder' -ActionContext @{ Path = $resolvedPath })
        (New-MenuItem -Label 'New File' -ActionId 'files.create-file' -ActionContext @{ Path = $resolvedPath })
    )

    if ($null -ne $script:AppState.CopiedItem) {
        $label = if ($script:AppState.CopiedItem.IsDirectory) { 'Place Staged Folder' } else { 'Place Staged File' }
        $items += New-MenuItem -Label $label -SubMenu (New-PlacementOptionsMenu -Path $resolvedPath)
    }

    return @{
        Title = 'Create New'
        Items = $items
        Path = $resolvedPath
        MenuType = 'CreateItemMenu'
    }
}
