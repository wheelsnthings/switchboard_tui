function Invoke-Esp32SerialMonitor {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')

    $projectPath = $Context.ProjectPath
    if (-not (Assert-Esp32PlatformIoProject -ProjectPath $projectPath -ActionLabel 'serial monitor')) {
        return
    }
    if (-not (Assert-Esp32PlatformIoCliAvailable -ActionLabel 'serial monitor')) {
        return
    }
    $resolvedPioCommand = Get-Esp32PlatformIoCommand
    if ([string]::IsNullOrWhiteSpace($resolvedPioCommand)) {
        Show-Message -Message 'ESP32 serial monitor could not start because PlatformIO CLI could not be resolved.'
        return
    }

    $effective = Resolve-Esp32EnvironmentForAction -ProjectPath $projectPath -ActionLabel 'serial monitor'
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
    $baud = [int]$effective.baud

    $pioCommand = "& '$escapedPioCommand' device monitor --baud $baud"
    if (-not [string]::IsNullOrWhiteSpace($effective.environment)) {
        $pioCommand += " -e '$escapedEnvironment'"
    }
    if (-not [string]::IsNullOrWhiteSpace($effective.port)) {
        $pioCommand += " --port '$escapedPort'"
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
        "Write-Host 'ESP32 serial monitor'; Write-Host 'Project: $escapedProjectPath'; Write-Host 'Environment: $escapedEnvironment'; Write-Host 'Port: $escapedPort'; Write-Host 'Baud: $baud'; Write-Host ''; $pioCommand }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'ESP32 Serial Monitor' -Prompt 'Choose where to open the ESP32 serial monitor terminal:'
    if (-not $opened) {
        Show-Message -Message ("ESP32 serial monitor terminal could not be opened.`n`nProject: {0}" -f $projectPath)
    }
    else {
        Set-TuiNotification -Message ("ESP32 serial monitor opened for {0}" -f (Split-Path -Path $projectPath -Leaf)) -DurationMs 3000
    }
}
