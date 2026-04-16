function Invoke-FilesDeleteItem {
    param($Context)

    $path = $Context.Path
    if (-not (Test-Path -LiteralPath $path)) {
        Show-Message -Message "Path not found: $path"
        return
    }

    try {
        if ($Context.IsDirectory) {
            Remove-Item -LiteralPath $path -Recurse -Force
        }
        else {
            Remove-Item -LiteralPath $path -Force
        }
    }
    catch {
        Show-Message -Message ("Delete failed: {0}" -f $_.Exception.Message)
        return
    }

    [void](Refresh-NearestMenuByType -MenuTypes @('DirectoryBrowser'))
}
