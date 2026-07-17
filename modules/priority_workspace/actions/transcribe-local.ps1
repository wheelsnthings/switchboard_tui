function Invoke-PriorityWorkspaceTranscribeLocal {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'priority_workspace').ActionsRoot 'helpers.ps1')

    Ensure-PriorityWorkspaceCoreFiles
    $workspaceRoot = Get-PriorityWorkspaceRoot
    $scriptPath = Get-PriorityWorkspacePath -RelativePath '04_system\tools\transcribe_local.py'
    if (-not (Test-Path -LiteralPath $scriptPath -PathType Leaf)) {
        Show-Message -Message "Local transcription script not found: $scriptPath"
        return
    }

    $settings = Get-PriorityWorkspaceModuleSettingsData
    $model = [string]$settings.transcriptionModel
    $device = [string]$settings.transcriptionDevice
    $computeType = [string]$settings.transcriptionComputeType
    $pythonPath = [string]$settings.transcriptionPythonPath
    if ([string]::IsNullOrWhiteSpace($model)) { $model = 'small' }
    if ([string]::IsNullOrWhiteSpace($device)) { $device = 'cpu' }
    if ([string]::IsNullOrWhiteSpace($computeType)) { $computeType = 'int8' }

    if (-not [string]::IsNullOrWhiteSpace($pythonPath) -and -not (Test-Path -LiteralPath $pythonPath -PathType Leaf)) {
        Show-Message -Message "Configured transcription Python was not found:`n`n$pythonPath"
        return
    }

    if ([string]::IsNullOrWhiteSpace($pythonPath)) {
        $pythonCommand = Get-Command python -ErrorAction SilentlyContinue
        if ($null -eq $pythonCommand) {
            $pythonCommand = Get-Command py -ErrorAction SilentlyContinue
        }
        if ($null -eq $pythonCommand) {
            Show-Message -Message 'No Python launcher was found. Install Python or configure transcriptionPythonPath in module settings.'
            return
        }
        $pythonLaunch = if ($pythonCommand.Name -eq 'py.exe' -or $pythonCommand.Name -eq 'py') { '& py' } else { '& python' }
    }
    else {
        $escapedPythonPath = $pythonPath.Replace("'", "''")
        $pythonLaunch = "& '$escapedPythonPath'"
    }

    $escapedWorkspaceRoot = $workspaceRoot.Replace("'", "''")
    $startupCommand = "& { " +
        "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; " +
        '$host.UI.RawUI.ForegroundColor = ''Green''; ' +
        '$host.UI.RawUI.BackgroundColor = ''Black''; ' +
        "[Console]::ForegroundColor = [System.ConsoleColor]::Green; " +
        "[Console]::BackgroundColor = [System.ConsoleColor]::Black; " +
        "Clear-Host; " +
        "Set-Location -LiteralPath '$escapedWorkspaceRoot'; " +
        "Write-Host 'Local Transcription'; Write-Host 'Workspace: $escapedWorkspaceRoot'; Write-Host 'Model: $model'; Write-Host 'Device: $device'; Write-Host 'Compute: $computeType'; Write-Host ''; " +
        "$pythonLaunch .\04_system\tools\transcribe_local.py --workspace . --model $model --device $device --compute-type $computeType; " +
        "Write-Host ''; Write-Host 'Press Enter to close.'; Read-Host | Out-Null }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'Local Transcription' -Prompt 'Choose where to open the transcription terminal:'
    if (-not $opened) {
        Show-Message -Message "The local transcription terminal could not be opened for $workspaceRoot"
    }
}