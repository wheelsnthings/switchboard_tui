function Invoke-WebAppDev {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-helpers.ps1')

    $projectPath = $Context.ProjectPath
    $effective   = Read-WebAppEffectiveSettings -ProjectPath $projectPath

    if ([string]::IsNullOrWhiteSpace($effective.devCommand)) {
        Show-Message -Message ("Web app dev workflow has no command configured.`n`nProject: {0}`n`nSet a dev command in the project settings first." -f $projectPath)
        return
    }

    $escapedProjectPath = $projectPath.Replace("'", "''")
    $escapedDevCommand  = $effective.devCommand.Replace("'", "''")
    $projectName        = Split-Path -Path $projectPath -Leaf

    $startupCommand = "& { " +
        "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; " +
        '$host.UI.RawUI.ForegroundColor = ''Green''; ' +
        '$host.UI.RawUI.BackgroundColor = ''Black''; ' +
        "[Console]::ForegroundColor = [System.ConsoleColor]::Green; " +
        "[Console]::BackgroundColor = [System.ConsoleColor]::Black; " +
        "Clear-Host; " +
        "Set-Location -LiteralPath '$escapedProjectPath'; " +
        "Write-Host 'Web App Dev'; Write-Host 'Project: $escapedProjectPath'; Write-Host 'Command: $escapedDevCommand'; Write-Host ''; " +
        "Invoke-Expression '$escapedDevCommand' }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'Web App Dev' -Prompt 'Choose where to open the dev terminal:'
    if (-not $opened) {
        Show-Message -Message ("Web app dev terminal could not be opened.`n`nProject: {0}" -f $projectPath)
    }
    else {
        Set-TuiNotification -Message ("Dev terminal opened for {0}" -f $projectName) -DurationMs 3000
    }
}
