function Invoke-WebAppRunServer {
    param($Context)

    function Get-StaticServerCommandName {
        $pythonCommand = Get-Command python -ErrorAction SilentlyContinue
        if ($null -ne $pythonCommand) {
            return 'python'
        }

        $pyCommand = Get-Command py -ErrorAction SilentlyContinue
        if ($null -ne $pyCommand) {
            return 'py'
        }

        return $null
    }

    function Ensure-RootIndexForwarder {
        param(
            [Parameter(Mandatory)]
            [string]$ProjectPath
        )

        $indexPath = Join-Path $ProjectPath 'index.html'
        if (Test-Path -LiteralPath $indexPath -PathType Leaf) {
            return $indexPath
        }

        $content = @'
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta http-equiv="refresh" content="0; url=src/index.html">
  <title>Redirecting...</title>
  <script>
    window.location.replace("src/index.html");
  </script>
</head>
<body>
  <p>Redirecting to <a href="src/index.html">src/index.html</a>...</p>
</body>
</html>
'@

        Write-TextFileIfMissing -Path $indexPath -Value $content
        return $indexPath
    }

    function Get-ListeningProcessIds {
        param(
            [Parameter(Mandatory)]
            [int]$Port
        )

        $processIds = @()

        try {
            $connections = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction Stop
            foreach ($connection in $connections) {
                if ($null -ne $connection.OwningProcess) {
                    $processIds += [int]$connection.OwningProcess
                }
            }
        }
        catch {
            return @()
        }

        return @($processIds | Sort-Object -Unique)
    }

    function Stop-ListeningProcesses {
        param(
            [Parameter(Mandatory)]
            [int]$Port
        )

        $stopped = @()
        foreach ($processId in (Get-ListeningProcessIds -Port $Port)) {
            try {
                $process = Get-Process -Id $processId -ErrorAction Stop
                Stop-Process -Id $processId -Force -ErrorAction Stop
                $stopped += [pscustomobject]@{
                    Id = $processId
                    Name = [string]$process.ProcessName
                }
            }
            catch {
                # Ignore processes that exited between detection and stop.
            }
        }

        return @($stopped)
    }

    function Get-PrimaryIpv4Address {
        try {
            $addresses = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction Stop |
                Where-Object {
                    $_.IPAddress -notlike '127.*' -and
                    $_.IPAddress -notlike '169.254.*' -and
                    $_.PrefixOrigin -ne 'WellKnown'
                } |
                Sort-Object InterfaceMetric, SkipAsSource

            if ($addresses.Count -gt 0) {
                return [string]$addresses[0].IPAddress
            }
        }
        catch {
            return $null
        }

        return $null
    }

    $projectPath = [string]$Context.ProjectPath
    $projectName = Split-Path -Path $projectPath -Leaf
    $port = 8000

    if (-not (Test-Path -LiteralPath $projectPath -PathType Container)) {
        Show-Message -Message ("Project path not found: {0}" -f $projectPath)
        return
    }

    $serverCommand = Get-StaticServerCommandName
    if ([string]::IsNullOrWhiteSpace($serverCommand)) {
        Show-Message -Message ("No Python launcher was found.`n`nInstall Python or ensure `python` or `py` is on PATH.")
        return
    }

    Ensure-RootIndexForwarder -ProjectPath $projectPath | Out-Null

    $stoppedProcesses = @(Stop-ListeningProcesses -Port $port)

    $escapedProjectPath = $projectPath.Replace("'", "''")
    $localIp = Get-PrimaryIpv4Address
    $localUrl = "http://localhost:{0}/" -f $port
    $phoneUrl = if ([string]::IsNullOrWhiteSpace($localIp)) { '' } else { "http://{0}:{1}/" -f $localIp, $port }
    $serverLaunchLine = if ($serverCommand -eq 'py') { '& py -m http.server 8000 --bind 0.0.0.0' } else { '& python -m http.server 8000 --bind 0.0.0.0' }
    $phoneUrlCommand = if ([string]::IsNullOrWhiteSpace($phoneUrl)) {
        "Write-Host ''; "
    }
    else {
        "Write-Host 'Phone URL: $phoneUrl'; "
    }

    $startupCommand = "& { " +
        "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; " +
        '$host.UI.RawUI.ForegroundColor = ''Green''; ' +
        '$host.UI.RawUI.BackgroundColor = ''Black''; ' +
        "[Console]::ForegroundColor = [System.ConsoleColor]::Green; " +
        "[Console]::BackgroundColor = [System.ConsoleColor]::Black; " +
        "Clear-Host; " +
        "Set-Location -LiteralPath '$escapedProjectPath'; " +
        "Write-Host 'Web App Server'; " +
        "Write-Host 'Project: $escapedProjectPath'; " +
        "Write-Host 'Root URL: $localUrl'; " +
        $phoneUrlCommand +
        "Write-Host 'Serving project root with index.html forwarding to src/index.html'; " +
        "Write-Host ''; " +
        "$serverLaunchLine }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'Web App Server' -Prompt 'Choose where to open the server terminal:'
    if (-not $opened) {
        Show-Message -Message ("Web app server terminal could not be opened.`n`nProject: {0}" -f $projectPath)
        return
    }

    if ($stoppedProcesses.Count -gt 0) {
        $names = ($stoppedProcesses | ForEach-Object { "{0} ({1})" -f $_.Name, $_.Id }) -join ', '
        Set-TuiNotification -Message ("Restarted port 8000 for {0}. Stopped: {1}" -f $projectName, $names) -DurationMs 4000
    }
    else {
        Set-TuiNotification -Message ("Server started on port 8000 for {0}" -f $projectName) -DurationMs 3000
    }
}
