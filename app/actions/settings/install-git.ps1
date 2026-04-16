function Invoke-SettingsInstallGit {
    param($Context)

    if (-not (Test-WingetAvailable)) {
        Show-Message -Message 'git install could not start because winget was not found.'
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
        "Write-Host 'Git Install'; " +
        "Write-Host 'Command: winget install --id Git.Git -e'; " +
        "Write-Host ''; " +
        "winget install --id Git.Git -e }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'Install Git' -Prompt 'Choose where to open the Git install terminal:'
    if (-not $opened) {
        Show-Message -Message 'Git install terminal could not be opened.'
        return
    }

    Set-TuiNotification -Message 'Git install started. Recheck the dependency after installation finishes.' -DurationMs 4000
}
