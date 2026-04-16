function New-DirectoriesMenu {
    $items = @(
        (New-SectionHeader -Label 'Scanned Roots')
    )

    foreach ($root in (Get-ScannedRootDirectories)) {
        $items += New-MenuItem -Label $root.Label -ActionId 'browser.open-directory-menu' -ActionContext @{ Path = $root.Path } -ItemType 'drive' -Path $root.Path -IsDirectory $true
    }

    $userFolders = Get-UserFolderDirectories
    if ($userFolders.Count -gt 0) {
        $items += New-SeparatorItem
        $items += New-SectionHeader -Label 'User Folders'
        foreach ($folder in $userFolders) {
            $items += New-MenuItem -Label $folder.Label -ActionId 'browser.open-directory-menu' -ActionContext @{ Path = $folder.Path } -ItemType 'directory' -Path $folder.Path -IsDirectory $true
        }
    }

    $customDirectories = Get-CustomDirectories
    if ($customDirectories.Count -gt 0) {
        $items += New-SeparatorItem
        $items += New-SectionHeader -Label 'Saved Directories'
        for ($i = 0; $i -lt $customDirectories.Count; $i++) {
            $directory = $customDirectories[$i]
            $items += New-MenuItem -Label $directory.label -ActionId 'browser.open-directory-menu' -ActionContext @{ Path = $directory.path } -ItemType 'saved-directory' -Path $directory.path -IsDirectory $true -Metadata @{ CustomDirectoryIndex = $i }
        }
    }

    $items += New-SeparatorItem
    $items += New-SectionHeader -Label 'Actions'
    $items += New-MenuItem -Label 'Add Directory' -ActionId 'directories.add-custom' -ItemType 'action'

    return @{
        Title = 'Directories'
        Items = $items
        Path = $null
        MenuType = 'DirectoriesMenu'
    }
}
