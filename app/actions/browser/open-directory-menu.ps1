function Invoke-BrowserOpenDirectoryMenu {
    param($Context)

    $path = $Context.Path
    if ([string]::IsNullOrWhiteSpace($path)) {
        return
    }

    Open-Menu -Menu (New-DirectoryBrowserMenu -Path $path)
}
