function Invoke-FilesOpenInTui {
    param($Context)

    $filePath = $Context.Path
    if (-not (Test-Path -LiteralPath $filePath -PathType Leaf)) {
        Show-Message -Message "File not found: $filePath"
        return
    }

    $microCommand = Get-Command micro -ErrorAction SilentlyContinue
    if ($null -eq $microCommand) {
        Show-Message -Message 'The micro editor was not found in PATH.'
        return
    }

    $escapedPath = $filePath.Replace("'", "''")
    $startupCommand = "& { " +
        "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; " +
        '$host.UI.RawUI.ForegroundColor = ''Green''; ' +
        '$host.UI.RawUI.BackgroundColor = ''Black''; ' +
        "[Console]::ForegroundColor = [System.ConsoleColor]::Green; " +
        "[Console]::BackgroundColor = [System.ConsoleColor]::Black; " +
        "Clear-Host; " +
        "micro '$escapedPath' }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'Open In TUI' -Prompt 'Choose where to open the file in TUI:'
    if (-not $opened) {
        Show-Message -Message "The TUI editor could not be opened for $filePath"
    }
}
