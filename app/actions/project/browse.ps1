function Invoke-ProjectBrowse {
    param($Context)

    $path = $Context.Path
    if (-not (Test-Path -LiteralPath $path)) {
        Show-Message -Message "Path not found: $path"
        return
    }

    Open-Menu -Menu (New-DirectoryBrowserMenu -Path $path)
}
