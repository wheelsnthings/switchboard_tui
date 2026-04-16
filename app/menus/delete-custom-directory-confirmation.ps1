function New-DeleteCustomDirectoryConfirmationMenuDefinition {
    param(
        [Parameter(Mandatory)]
        [string]$Label,

        [Parameter(Mandatory)]
        [string]$Path,

        [int]$Index = -1
    )

    return @{
        Title = 'Are You Sure?'
        Items = @(
            (New-MenuItem -Label 'No Go Back')
            (New-MenuItem -Label ('Yes Remove: ' + $Label) -ActionId 'directories.remove-custom' -ActionContext @{ Label = $Label; Path = $Path; Index = $Index })
        )
        Path = $null
        MenuType = 'DeleteCustomDirectoryConfirmation'
    }
}
