function New-FileOpenMenuDefinition {
    param(
        [Parameter(Mandatory)]
        [string]$FilePath
    )

    $fileName = Split-Path -Path $FilePath -Leaf
    $resolvedFilePath = $FilePath

    return @{
        Title = $fileName
        Items = @(
            (New-MenuItem -Label 'Open In TUI' -ActionId 'files.open-in-tui' -ActionContext @{ Path = $resolvedFilePath })
            (New-MenuItem -Label 'Open In Windows' -ActionId 'files.open-native' -ActionContext @{ Path = $resolvedFilePath })
            (New-MenuItem -Label 'Copy File' -ActionId 'files.copy-item' -ActionContext @{ Path = $resolvedFilePath; IsDirectory = $false })
            (New-MenuItem -Label 'Delete File' -SubMenu (New-DeleteItemConfirmationMenu -Path $resolvedFilePath -IsDirectory $false))
        )
        Path = (Split-Path -Parent $FilePath)
        MenuType = 'FileOpenMenu'
    }
}
