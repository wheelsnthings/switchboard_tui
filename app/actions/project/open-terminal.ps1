function Invoke-ProjectOpenTerminal {
    param($Context)

    $path = $Context.Path
    $opened = Start-PlatformTerminalAtPath -Path $path -Title 'Open Terminal' -Prompt 'Choose where to open the terminal:'
    if (-not $opened) {
        if (-not $Context.SuppressMessage) {
            Show-Message -Message "Terminal could not be opened for $path"
        }
        return
    }

    if (-not $Context.SuppressMessage) {
        Show-Message -Message "Opened terminal at $path"
    }
}
