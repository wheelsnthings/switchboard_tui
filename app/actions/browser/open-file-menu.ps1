function Invoke-BrowserOpenFileMenu {
    param($Context)

    $path = $Context.Path
    if ([string]::IsNullOrWhiteSpace($path)) {
        return
    }

    Open-Menu -Menu (New-FileOpenMenu -FilePath $path)
}
