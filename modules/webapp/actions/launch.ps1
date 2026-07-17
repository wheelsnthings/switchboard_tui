function Invoke-WebAppLaunch {
    param($Context)

    function Get-WebAppLaunchersPath {
        return (Join-Path (Get-DataRoot) 'webapp-launchers.json')
    }

    function Get-WebAppLauncherEntries {
        $path = Get-WebAppLaunchersPath
        Ensure-FileExists -Path $path -DefaultContent "[]"

        $raw = Get-Content -LiteralPath $path -Raw
        if ([string]::IsNullOrWhiteSpace($raw)) {
            return @()
        }

        try {
            $parsed = $raw | ConvertFrom-Json
        }
        catch {
            Show-Message -Message ("Could not read web app launcher list.`n`nFile: {0}`n`n{1}" -f $path, $_.Exception.Message)
            return @()
        }

        if ($parsed -is [System.Array]) {
            return @($parsed)
        }

        if ($null -eq $parsed) {
            return @()
        }

        return @($parsed)
    }

    function Resolve-WebAppLauncherPath {
        param(
            [Parameter(Mandatory)]
            [string]$Path,

            [string]$PathMode = 'absolute'
        )

        switch ($PathMode) {
            'workspace-root-relative' {
                return [System.IO.Path]::GetFullPath((Join-Path (Get-WorkspaceRoot) $Path))
            }
            'platform-root-relative' {
                return [System.IO.Path]::GetFullPath((Join-Path (Get-PlatformRoot) $Path))
            }
        }

        return [System.IO.Path]::GetFullPath($Path)
    }

    function Get-WebAppListeningProcessIds {
        param([Parameter(Mandatory)][int]$Port)

        try {
            return @(Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction Stop | ForEach-Object { [int]$_.OwningProcess } | Sort-Object -Unique)
        }
        catch {
            return @()
        }
    }

    function Stop-WebAppListeningProcesses {
        param([Parameter(Mandatory)][int]$Port)

        foreach ($processId in (Get-WebAppListeningProcessIds -Port $Port)) {
            try {
                Stop-Process -Id $processId -Force -ErrorAction Stop
            }
            catch {
                # Ignore processes that exited between detection and stop.
            }
        }
    }

    $launcherId = [string]$Context.LauncherId
    if ([string]::IsNullOrWhiteSpace($launcherId)) {
        Show-Message -Message 'No web app launcher was selected.'
        return
    }

    $launcher = @(Get-WebAppLauncherEntries | Where-Object { [string]$_.id -eq $launcherId } | Select-Object -First 1)
    if ($launcher.Count -eq 0) {
        Show-Message -Message ("Web app launcher not found: {0}`n`nEdit {1} to add or repair the launcher list." -f $launcherId, (Get-WebAppLaunchersPath))
        return
    }

    $launcher = $launcher[0]
    $label = [string]$launcher.label
    if ([string]::IsNullOrWhiteSpace($label)) {
        $label = $launcherId
    }

    $command = [string]$launcher.command
    if ([string]::IsNullOrWhiteSpace($command)) {
        Show-Message -Message ("Web app launcher has no command configured: {0}" -f $label)
        return
    }

    $pathMode = [string]$launcher.pathMode
    if ([string]::IsNullOrWhiteSpace($pathMode)) {
        $pathMode = 'absolute'
    }

    $workingDirectory = Resolve-WebAppLauncherPath -Path ([string]$launcher.workingDirectory) -PathMode $pathMode
    if (-not (Test-Path -LiteralPath $workingDirectory -PathType Container)) {
        Show-Message -Message ("Web app working directory not found:`n`n{0}" -f $workingDirectory)
        return
    }

    $port = 0
    if ($launcher.PSObject.Properties.Name -contains 'port') {
        $port = [int]$launcher.port
    }
    if ($port -gt 0) {
        Stop-WebAppListeningProcesses -Port $port
    }

    $url = [string]$launcher.url
    $escapedWorkingDirectory = $workingDirectory.Replace("'", "''")
    $escapedCommand = $command.Replace("'", "''")
    $escapedLabel = $label.Replace("'", "''")
    $urlLine = if ([string]::IsNullOrWhiteSpace($url)) { "" } else { "Write-Host 'URL: $url'; " }

    $startupCommand = "& { " +
        "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; " +
        '$host.UI.RawUI.ForegroundColor = ''Green''; ' +
        '$host.UI.RawUI.BackgroundColor = ''Black''; ' +
        "[Console]::ForegroundColor = [System.ConsoleColor]::Green; " +
        "[Console]::BackgroundColor = [System.ConsoleColor]::Black; " +
        "Clear-Host; " +
        "Set-Location -LiteralPath '$escapedWorkingDirectory'; " +
        "Write-Host 'Web App Launcher'; Write-Host 'App: $escapedLabel'; Write-Host 'Path: $escapedWorkingDirectory'; " +
        $urlLine +
        "Write-Host 'Command: $escapedCommand'; Write-Host ''; " +
        "Invoke-Expression '$escapedCommand' }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title ("Launch {0}" -f $label) -Prompt 'Choose where to open the web app terminal:'
    if (-not $opened) {
        Show-Message -Message ("Web app terminal could not be opened.`n`nApp: {0}" -f $label)
        return
    }

    if (-not [string]::IsNullOrWhiteSpace($url)) {
        Start-Process $url | Out-Null
    }

    Set-TuiNotification -Message ("Launched web app: {0}" -f $label) -DurationMs 3000
}
