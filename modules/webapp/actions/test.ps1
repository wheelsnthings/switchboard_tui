function Invoke-WebAppTest {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-helpers.ps1')

    $projectPath = $Context.ProjectPath
    $effective   = Read-WebAppEffectiveSettings -ProjectPath $projectPath

    if ([string]::IsNullOrWhiteSpace($effective.testCommand)) {
        Show-Message -Message ("Web app test workflow has no command configured.`n`nProject: {0}`n`nSet a test command in the project settings first." -f $projectPath)
        return
    }

    $escapedProjectPath = $projectPath.Replace("'", "''")
    $escapedTestCommand = $effective.testCommand.Replace("'", "''")
    $projectName        = Split-Path -Path $projectPath -Leaf

    $startupCommand = "& { " +
        "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; " +
        '$host.UI.RawUI.ForegroundColor = ''Green''; ' +
        '$host.UI.RawUI.BackgroundColor = ''Black''; ' +
        "[Console]::ForegroundColor = [System.ConsoleColor]::Green; " +
        "[Console]::BackgroundColor = [System.ConsoleColor]::Black; " +
        "Clear-Host; " +
        "Set-Location -LiteralPath '$escapedProjectPath'; " +
        "Write-Host 'Web App Tests'; Write-Host 'Project: $escapedProjectPath'; Write-Host 'Command: $escapedTestCommand'; Write-Host ''; " +
        "Invoke-Expression '$escapedTestCommand' }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'Web App Tests' -Prompt 'Choose where to open the test terminal:'
    if (-not $opened) {
        Show-Message -Message ("Web app test terminal could not be opened.`n`nProject: {0}" -f $projectPath)
    }
    else {
        Set-TuiNotification -Message ("Test terminal opened for {0}" -f $projectName) -DurationMs 3000
    }
}
