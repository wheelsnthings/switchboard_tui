function Invoke-PriorityWorkspaceOpenBoard {
    param($Context)

    function Get-PriorityBoardListeningProcessIds {
        param(
            [Parameter(Mandatory)]
            [int]$Port
        )

        try {
            return @(Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction Stop | ForEach-Object { [int]$_.OwningProcess } | Sort-Object -Unique)
        }
        catch {
            return @()
        }
    }

    function Stop-PriorityBoardListeningProcesses {
        param(
            [Parameter(Mandatory)]
            [int]$Port
        )

        foreach ($processId in (Get-PriorityBoardListeningProcessIds -Port $Port)) {
            try {
                Stop-Process -Id $processId -Force -ErrorAction Stop
            }
            catch {
                # Ignore processes that exited after port detection.
            }
        }
    }

    . (Join-Path (Get-ModuleInfo -ModuleId 'priority_workspace').ActionsRoot 'helpers.ps1')

    Ensure-PriorityWorkspaceCoreFiles
    $settings = Get-PriorityWorkspaceModuleSettingsData
    $port = [int]$settings.boardPort
    if ($port -le 0) { $port = 8765 }

    $workspaceRoot = Get-PriorityWorkspaceRoot
    $boardRoot = Get-PriorityWorkspacePath -RelativePath '04_system\priority-board'
    $serverPath = Get-PriorityWorkspacePath -RelativePath '04_system\tools\priority_board_server.py'
    if (-not (Test-Path -LiteralPath (Join-Path $boardRoot 'index.html') -PathType Leaf)) {
        Show-Message -Message "Priority board file not found: $boardRoot"
        return
    }
    if (-not (Test-Path -LiteralPath $serverPath -PathType Leaf)) {
        Show-Message -Message "Priority board server not found: $serverPath"
        return
    }

    $pythonCommand = Get-Command python -ErrorAction SilentlyContinue
    if ($null -eq $pythonCommand) {
        $pythonCommand = Get-Command py -ErrorAction SilentlyContinue
    }
    if ($null -eq $pythonCommand) {
        Show-Message -Message 'No Python launcher was found. Install Python to run the editable priority board.'
        return
    }

    Stop-PriorityBoardListeningProcesses -Port $port

    $escapedWorkspaceRoot = $workspaceRoot.Replace("'", "''")
    $escapedBoardRoot = $boardRoot.Replace("'", "''")
    $pythonLaunch = if ($pythonCommand.Name -eq 'py.exe' -or $pythonCommand.Name -eq 'py') { '& py' } else { '& python' }
    $boardUrl = "http://127.0.0.1:$port/"

    $startupCommand = "& { " +
        "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; " +
        "Clear-Host; " +
        "Set-Location -LiteralPath '$escapedWorkspaceRoot'; " +
        "Write-Host 'Priority Board'; Write-Host 'URL: $boardUrl'; Write-Host ''; " +
        "$pythonLaunch .\04_system\tools\priority_board_server.py --workspace . --board-dir '$escapedBoardRoot' --port $port }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'Priority Board' -Prompt 'Choose where to open the priority board server:'
    if ($opened) {
        Start-Process $boardUrl | Out-Null
        Set-TuiNotification -Message ("Priority board opened on port {0}" -f $port) -DurationMs 3000
    }
    else {
        Show-Message -Message 'Priority board server could not be opened.'
    }
}