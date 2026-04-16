function Invoke-SettingsInstallPlatformIo {
    param($Context)

    $pythonStatus = Get-DependencyStatus -DependencyId 'python'
    if (-not $pythonStatus.Found) {
        Show-Message -Message 'PlatformIO install could not start because Python was not found.'
        return
    }

    $pythonCommand = if ([string]::IsNullOrWhiteSpace([string]$pythonStatus.ResolvedPath)) { 'python' } else { [string]$pythonStatus.ResolvedPath }
    $escapedPythonCommand = $pythonCommand.Replace("'", "''")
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
        "Write-Host 'PlatformIO Install'; " +
        "Write-Host 'Python: $escapedPythonCommand'; " +
        "Write-Host 'Command: python -m pip install -U platformio'; " +
        "Write-Host ''; " +
        "& '$escapedPythonCommand' -m pip install -U platformio }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'Install PlatformIO' -Prompt 'Choose where to open the PlatformIO install terminal:'
    if (-not $opened) {
        Show-Message -Message 'PlatformIO install terminal could not be opened.'
        return
    }

    Set-TuiNotification -Message 'PlatformIO install started. Recheck the dependency after installation finishes.' -DurationMs 4000
}
