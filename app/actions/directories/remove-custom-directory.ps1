function Invoke-DirectoriesRemoveCustom {
    param($Context)

    $directories = New-Object System.Collections.Generic.List[object]
    foreach ($directory in (Get-CustomDirectories)) {
        $null = $directories.Add($directory)
    }

    $indexToRemove = -1
    if ($Context.Index -ge 0 -and $Context.Index -lt $directories.Count) {
        $indexToRemove = [int]$Context.Index
    }
    else {
        for ($i = 0; $i -lt $directories.Count; $i++) {
            if ($directories[$i].path -eq $Context.Path) {
                $indexToRemove = $i
                break
            }
        }
    }

    if ($indexToRemove -lt 0) {
        Show-Message -Message 'Saved directory not found.'
        return
    }

    $updated = @()
    for ($i = 0; $i -lt $directories.Count; $i++) {
        if ($i -ne $indexToRemove) {
            $updated += $directories[$i]
        }
    }

    Save-CustomDirectories -Directories $updated

    [void](Refresh-NearestMenuByType -MenuTypes @('DirectoriesMenu'))
}
