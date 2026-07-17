function Invoke-MeetingArchiveOpenBrowser {
    param($Context)

    function Stop-MeetingArchiveListeningProcesses {
        param([Parameter(Mandatory)][int]$Port)
        try {
            $ids = @(Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction Stop | ForEach-Object { [int]$_.OwningProcess } | Sort-Object -Unique)
            foreach ($id in $ids) { Stop-Process -Id $id -Force -ErrorAction SilentlyContinue }
        }
        catch { }
    }

    . (Join-Path (Get-ModuleInfo -ModuleId 'meeting_archive').ActionsRoot 'helpers.ps1')
    Ensure-MeetingArchiveCoreFiles
    $settings = Get-MeetingArchiveModuleSettingsData
    $port = [int]$settings.browserPort
    if ($port -le 0) { $port = 8775 }

    $workspaceRoot = Get-MeetingArchiveRoot
    $browserRoot = Get-MeetingArchivePath -RelativePath '04_system\meeting-browser'
    $serverPath = Get-MeetingArchivePath -RelativePath '04_system\tools\meeting_browser_server.py'
    if (-not (Test-Path -LiteralPath (Join-Path $browserRoot 'index.html') -PathType Leaf)) { Show-Message -Message "Meeting browser file not found: $browserRoot"; return }
    if (-not (Test-Path -LiteralPath $serverPath -PathType Leaf)) { Show-Message -Message "Meeting browser server not found: $serverPath"; return }

    $pythonCommand = Get-Command python -ErrorAction SilentlyContinue
    if ($null -eq $pythonCommand) { $pythonCommand = Get-Command py -ErrorAction SilentlyContinue }
    if ($null -eq $pythonCommand) { Show-Message -Message 'No Python launcher was found. Install Python to run the meeting browser.'; return }

    Stop-MeetingArchiveListeningProcesses -Port $port
    $escapedWorkspaceRoot = $workspaceRoot.Replace("'", "''")
    $escapedBrowserRoot = $browserRoot.Replace("'", "''")
    $pythonLaunch = if ($pythonCommand.Name -eq 'py.exe' -or $pythonCommand.Name -eq 'py') { '& py' } else { '& python' }
    $url = "http://127.0.0.1:$port/"
    $startupCommand = "& { " +
        "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; Clear-Host; " +
        "Set-Location -LiteralPath '$escapedWorkspaceRoot'; " +
        "Write-Host 'Meeting Browser'; Write-Host 'URL: $url'; Write-Host ''; " +
        "$pythonLaunch .\04_system\tools\meeting_browser_server.py --workspace . --browser-dir '$escapedBrowserRoot' --port $port }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'Meeting Browser' -Prompt 'Choose where to open the meeting browser server:'
    if ($opened) { Start-Process $url | Out-Null; Set-TuiNotification -Message ("Meeting browser opened on port {0}" -f $port) -DurationMs 3000 }
    else { Show-Message -Message 'Meeting browser server could not be opened.' }
}