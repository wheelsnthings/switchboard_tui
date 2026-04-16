function New-DeleteItemConfirmationMenuDefinition {
    param(
        [Parameter(Mandatory)]
        [string]$Path,

        [Parameter(Mandatory)]
        [bool]$IsDirectory
    )

    $itemName = Split-Path -Path $Path -Leaf
    $labelPrefix = if ($IsDirectory) { 'Yes Delete Folder: ' } else { 'Yes Delete File: ' }

    return @{
        Title = 'Are You Sure?'
        Items = @(
            (New-MenuItem -Label 'No Go Back')
            (New-MenuItem -Label ($labelPrefix + $itemName) -ActionId 'files.delete-item' -ActionContext @{ Path = $Path; IsDirectory = $IsDirectory })
        )
        Path = (Split-Path -Parent $Path)
        MenuType = 'DeleteItemConfirmation'
    }
}
