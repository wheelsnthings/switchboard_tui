function New-DirectoriesMenu {
    $items = @(
        (New-SectionHeader -Label 'Scanned Roots')
    )

    foreach ($root in (Get-ScannedRootDirectories)) {
        $items += New-MenuItem -Label $root.Label -ActionId 'browser.open-directory-menu' -ActionContext @{ Path = $root.Path } -ItemType 'drive' -Path $root.Path -IsDirectory $true -Metadata @{ InfoText = ("Opens the scanned root directory at {0}." -f $root.Path) }
    }

    $userFolders = Get-UserFolderDirectories
    if ($userFolders.Count -gt 0) {
        $items += New-SeparatorItem
        $items += New-SectionHeader -Label 'User Folders'
        foreach ($folder in $userFolders) {
            $items += New-MenuItem -Label $folder.Label -ActionId 'browser.open-directory-menu' -ActionContext @{ Path = $folder.Path } -ItemType 'directory' -Path $folder.Path -IsDirectory $true -Metadata @{ InfoText = ("Opens the user folder at {0}." -f $folder.Path) }
        }
    }

    $customDirectories = Get-CustomDirectories
    if ($customDirectories.Count -gt 0) {
        $items += New-SeparatorItem
        $items += New-SectionHeader -Label 'Saved Directories'
        for ($i = 0; $i -lt $customDirectories.Count; $i++) {
            $directory = $customDirectories[$i]
            $items += New-MenuItem -Label $directory.label -ActionId 'browser.open-directory-menu' -ActionContext @{ Path = $directory.path } -ItemType 'saved-directory' -Path $directory.path -IsDirectory $true -Metadata @{ CustomDirectoryIndex = $i; InfoText = ("Opens the saved directory at {0}. Saved directories are shortcuts you added manually." -f $directory.path) }
        }
    }

    $items += New-SeparatorItem
    $items += New-SectionHeader -Label 'Actions'
    $items += New-MenuItem -Label 'Add Directory' -ActionId 'directories.add-custom' -ItemType 'action' -Metadata @{ InfoText = 'Adds a custom directory shortcut to the Saved Directories section of this menu.' }

    return @{
        Title = 'Directories'
        Items = $items
        Path = $null
        MenuType = 'DirectoriesMenu'
    }
}
