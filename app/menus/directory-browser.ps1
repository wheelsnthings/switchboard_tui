function New-DirectoryBrowserMenuDefinition {
    param(
        [Parameter(Mandatory)]
        [string]$Path
    )

    $directoryName = Split-Path -Path $Path -Leaf
    if ([string]::IsNullOrWhiteSpace($directoryName)) {
        $directoryName = $Path
    }

    if (-not (Test-Path -LiteralPath $Path)) {
        return @{
            Title = $directoryName
            Items = @(
                (New-MenuItem -Label 'Path Not Found' -ItemType 'separator')
            )
            Path = $Path
            MenuType = 'DirectoryBrowser'
        }
    }

    $entries = Get-DirectoryEntries -Path $Path
    $items = @()

    if (-not $entries.DriveReady) {
        $items += New-MenuItem -Label '(Drive Not Ready)' -ItemType 'separator'
        return @{
            Title = $directoryName
            Items = $items
            Path = $Path
            MenuType = 'DirectoryBrowser'
        }
    }

    if ($entries.EnumerationFailed) {
        $items += New-MenuItem -Label '(Directory Read Failed)' -ItemType 'separator'
        return @{
            Title = $directoryName
            Items = $items
            Path = $Path
            MenuType = 'DirectoryBrowser'
        }
    }

    foreach ($dir in $entries.Directories) {
        $items += New-MenuItem -Label ('[DIR] ' + $dir.Name) -ActionId 'browser.open-directory-menu' -ActionContext @{ Path = $dir.FullName } -Path $dir.FullName -IsDirectory $true -ItemType 'directory'
    }

    foreach ($file in $entries.Files) {
        $items += New-MenuItem -Label $file.Name -ActionId 'browser.open-file-menu' -ActionContext @{ Path = $file.FullName } -Path $file.FullName -IsDirectory $false -ItemType 'file'
    }

    if ($items.Count -eq 0) {
        $items += New-MenuItem -Label '(Empty Directory)' -ItemType 'separator'
    }

    return @{
        Title = $directoryName
        Items = $items
        Path = $Path
        MenuType = 'DirectoryBrowser'
    }
}
