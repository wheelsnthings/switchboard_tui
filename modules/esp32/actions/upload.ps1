function Invoke-Esp32Upload {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')

    $projectPath = $Context.ProjectPath
    if (-not (Assert-Esp32PlatformIoProject -ProjectPath $projectPath -ActionLabel 'upload')) {
        return
    }
    if (-not (Assert-Esp32PlatformIoCliAvailable -ActionLabel 'upload')) {
        return
    }
    $resolvedPioCommand = Get-Esp32PlatformIoCommand
    if ([string]::IsNullOrWhiteSpace($resolvedPioCommand)) {
        Show-Message -Message 'ESP32 upload could not start because PlatformIO CLI could not be resolved.'
        return
    }

    $effective = Resolve-Esp32EnvironmentForAction -ProjectPath $projectPath -ActionLabel 'upload'
    if ($null -eq $effective) {
        return
    }
    $escapedPioCommand = $resolvedPioCommand.Replace("'", "''")
    $escapedProjectPath = $projectPath.Replace("'", "''")
    $escapedPlatformIoCoreDir = (Get-Esp32PlatformIoCoreDir).Replace("'", "''")
    $escapedPort = $effective.port.Replace("'", "''")
    $escapedEnvironment = [string]$effective.environment
    if (-not [string]::IsNullOrWhiteSpace($escapedEnvironment)) {
        $escapedEnvironment = $escapedEnvironment.Replace("'", "''")
    }

    $pioCommand = "& '$escapedPioCommand' run -t upload"
    if (-not [string]::IsNullOrWhiteSpace($effective.environment)) {
        $pioCommand += " -e '$escapedEnvironment'"
    }
    if (-not [string]::IsNullOrWhiteSpace($effective.port)) {
        $pioCommand += " --upload-port '$escapedPort'"
    }

    $startupCommand = "& { " +
        "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; " +
        '$host.UI.RawUI.ForegroundColor = ''Green''; ' +
        '$host.UI.RawUI.BackgroundColor = ''Black''; ' +
        "[Console]::ForegroundColor = [System.ConsoleColor]::Green; " +
        "[Console]::BackgroundColor = [System.ConsoleColor]::Black; " +
        "Clear-Host; " +
        "`$env:PLATFORMIO_CORE_DIR = '$escapedPlatformIoCoreDir'; " +
        "Set-Location -LiteralPath '$escapedProjectPath'; " +
        "Write-Host 'ESP32 upload'; Write-Host 'Project: $escapedProjectPath'; Write-Host 'Environment: $escapedEnvironment'; Write-Host 'Port: $escapedPort'; Write-Host ''; $pioCommand }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'ESP32 Upload' -Prompt 'Choose where to open the ESP32 upload terminal:'
    if (-not $opened) {
        Show-Message -Message ("ESP32 upload terminal could not be opened.`n`nProject: {0}" -f $projectPath)
    }
    else {
        Set-TuiNotification -Message ("ESP32 upload terminal opened for {0}" -f (Split-Path -Path $projectPath -Leaf)) -DurationMs 3000
    }
}
