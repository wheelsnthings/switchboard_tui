function Invoke-FilesCreateFile {
    param($Context)

    $path = $Context.Path
    $name = (Prompt-ForInput -Title 'New File' -Prompt 'Enter the file name').Trim()
    if ([string]::IsNullOrWhiteSpace($name)) {
        return
    }

    if (-not (Test-ValidPathLeafName -Name $name)) {
        Show-Message -Message 'That file name is invalid. Avoid reserved device names, separators, traversal, and invalid filename characters.'
        return
    }

    $targetPath = Join-Path -Path $path -ChildPath $name
    if (Test-Path -LiteralPath $targetPath) {
        Show-Message -Message 'That file already exists.'
        return
    }

    try {
        Write-TextFile -Path $targetPath -Value ''
    }
    catch {
        Show-Message -Message ("Create file failed: {0}" -f $_.Exception.Message)
        return
    }

    Pop-Menu
    [void](Refresh-NearestMenuByType -MenuTypes @('DirectoryBrowser'))
}
