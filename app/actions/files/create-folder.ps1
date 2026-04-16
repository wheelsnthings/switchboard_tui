function Invoke-FilesCreateFolder {
    param($Context)

    $path = $Context.Path
    $name = (Prompt-ForInput -Title 'New Folder' -Prompt 'Enter the folder name').Trim()
    if ([string]::IsNullOrWhiteSpace($name)) {
        return
    }

    if (-not (Test-ValidPathLeafName -Name $name)) {
        Show-Message -Message 'That folder name is invalid. Avoid reserved device names, separators, traversal, and invalid filename characters.'
        return
    }

    $targetPath = Join-Path -Path $path -ChildPath $name
    if (Test-Path -LiteralPath $targetPath) {
        Show-Message -Message 'That folder already exists.'
        return
    }

    try {
        [System.IO.Directory]::CreateDirectory($targetPath) | Out-Null
    }
    catch {
        Show-Message -Message ("Create folder failed: {0}" -f $_.Exception.Message)
        return
    }

    Pop-Menu
    [void](Refresh-NearestMenuByType -MenuTypes @('DirectoryBrowser'))
}
