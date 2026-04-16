function Invoke-SettingsInstallMicro {
    param($Context)

    if (-not (Test-WingetAvailable)) {
        Show-Message -Message 'micro install could not start because winget was not found.'
        return
    }

    $platformRoot = Get-PlatformRoot
    $escapedPlatformRoot = $platformRoot.Replace("'", "''")

    $startupCommand = "& { " +
        "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; " +
        '$host.UI.RawUI.ForegroundColor = ''Green''; ' +
        '$host.UI.RawUI.BackgroundColor = ''Black''; ' +
        "[Console]::ForegroundColor = [System.ConsoleColor]::Green; " +
        "[Console]::BackgroundColor = [System.ConsoleColor]::Black; " +
        "Clear-Host; " +
        "Set-Location -LiteralPath '$escapedPlatformRoot'; " +
        "Write-Host 'micro Install'; " +
        "Write-Host 'Command: winget install --id zyedidia.micro -e'; " +
        "Write-Host ''; " +
        "winget install --id zyedidia.micro -e }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'Install micro' -Prompt 'Choose where to open the micro install terminal:'
    if (-not $opened) {
        Show-Message -Message 'micro install terminal could not be opened.'
        return
    }

    Set-TuiNotification -Message 'micro install started. Recheck the dependency after installation finishes.' -DurationMs 4000
}
