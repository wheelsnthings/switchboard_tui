function Get-Esp32SettingsMenuPath {
    return Join-Path (Get-ModuleInfo -ModuleId 'esp32').MenusRoot 'settings.ps1'
}

function Get-Esp32SelectorMenuPath {
    return Join-Path (Get-ModuleInfo -ModuleId 'esp32').MenusRoot 'selectors.ps1'
}

function Open-Esp32ModuleSettingsMenu {
    . (Get-Esp32SettingsMenuPath)
    Open-Menu -Menu (New-Esp32ModuleSettingsMenuDefinition)
}

function Replace-WithEsp32ModuleSettingsMenu {
    . (Get-Esp32SettingsMenuPath)
    Replace-CurrentMenu -Menu (New-Esp32ModuleSettingsMenuDefinition)
}

function Open-Esp32ProjectSettingsMenu {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    . (Get-Esp32SettingsMenuPath)
    Open-Menu -Menu (New-Esp32ProjectSettingsMenuDefinition -ProjectPath $ProjectPath)
}

function Replace-WithEsp32ProjectSettingsMenu {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    . (Get-Esp32SettingsMenuPath)
    Replace-CurrentMenu -Menu (New-Esp32ProjectSettingsMenuDefinition -ProjectPath $ProjectPath)
}

function Open-Esp32ModuleBoardSelectionMenu {
    param(
        [string]$Filter = ''
    )

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Get-Esp32SelectorMenuPath)
    Open-Menu -Menu (New-Esp32BoardSelectionMenuDefinition -Scope 'module' -Filter $Filter)
}

function Replace-WithEsp32ModuleBoardSelectionMenu {
    param(
        [string]$Filter = ''
    )

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Get-Esp32SelectorMenuPath)
    Replace-CurrentMenu -Menu (New-Esp32BoardSelectionMenuDefinition -Scope 'module' -Filter $Filter)
}

function Open-Esp32ProjectBoardSelectionMenu {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath,

        [string]$Filter = ''
    )

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Get-Esp32SelectorMenuPath)
    Open-Menu -Menu (New-Esp32BoardSelectionMenuDefinition -Scope 'project' -ProjectPath $ProjectPath -Filter $Filter)
}

function Replace-WithEsp32ProjectBoardSelectionMenu {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath,

        [string]$Filter = ''
    )

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Get-Esp32SelectorMenuPath)
    Replace-CurrentMenu -Menu (New-Esp32BoardSelectionMenuDefinition -Scope 'project' -ProjectPath $ProjectPath -Filter $Filter)
}

function Open-Esp32ModulePortSelectionMenu {
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Get-Esp32SelectorMenuPath)
    Open-Menu -Menu (New-Esp32PortSelectionMenuDefinition -Scope 'module')
}

function Replace-WithEsp32ModulePortSelectionMenu {
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Get-Esp32SelectorMenuPath)
    Replace-CurrentMenu -Menu (New-Esp32PortSelectionMenuDefinition -Scope 'module')
}

function Open-Esp32ProjectPortSelectionMenu {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Get-Esp32SelectorMenuPath)
    Open-Menu -Menu (New-Esp32PortSelectionMenuDefinition -Scope 'project' -ProjectPath $ProjectPath)
}

function Replace-WithEsp32ProjectPortSelectionMenu {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Get-Esp32SelectorMenuPath)
    Replace-CurrentMenu -Menu (New-Esp32PortSelectionMenuDefinition -Scope 'project' -ProjectPath $ProjectPath)
}

function Invoke-Esp32SetDefaultBoard {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')
    Open-Esp32ModuleBoardSelectionMenu
}

function Invoke-Esp32SetPlatformIoExePath {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')

    $settings = Get-Esp32ModuleSettingsData
    $result = Read-Esp32OptionalStringSetting -Title 'ESP32 Module Settings' -Prompt 'PlatformIO executable path' -CurrentValue ([string]$settings.platformIoExePath)
    if ($result.Cancelled) {
        return
    }

    $candidate = [string]$result.Value
    if (-not [string]::IsNullOrWhiteSpace($candidate) -and -not (Test-Path -LiteralPath $candidate -PathType Leaf)) {
        Show-Message -Message ("That PlatformIO executable path was not found.`n`nPath: {0}" -f $candidate)
        return
    }

    $settings.platformIoExePath = $candidate
    Save-Esp32ModuleSettingsData -Settings $settings
    Replace-WithEsp32ModuleSettingsMenu
}

function Invoke-Esp32InstallPlatformSupport {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')

    if (-not (Assert-Esp32PlatformIoCliAvailable -ActionLabel 'platform install')) {
        return
    }

    $resolvedPioCommand = Get-Esp32PlatformIoCommand
    if ([string]::IsNullOrWhiteSpace($resolvedPioCommand)) {
        Show-Message -Message 'ESP32 platform install could not start because PlatformIO CLI could not be resolved.'
        return
    }

    $escapedPioCommand = $resolvedPioCommand.Replace("'", "''")
    $escapedPlatformIoCoreDir = (Get-Esp32PlatformIoCoreDir).Replace("'", "''")
    $platformRoot = Get-PlatformRoot
    $escapedPlatformRoot = $platformRoot.Replace("'", "''")

    $startupCommand = "& { " +
        "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; " +
        '$host.UI.RawUI.ForegroundColor = ''Green''; ' +
        '$host.UI.RawUI.BackgroundColor = ''Black''; ' +
        "[Console]::ForegroundColor = [System.ConsoleColor]::Green; " +
        "[Console]::BackgroundColor = [System.ConsoleColor]::Black; " +
        "Clear-Host; " +
        "`$env:PLATFORMIO_CORE_DIR = '$escapedPlatformIoCoreDir'; " +
        "Set-Location -LiteralPath '$escapedPlatformRoot'; " +
        "Write-Host 'ESP32 Platform Support Install'; " +
        "Write-Host 'PlatformIO: $escapedPioCommand'; " +
        "Write-Host 'Command: pio platform install espressif32'; " +
        "Write-Host ''; " +
        "& '$escapedPioCommand' platform install espressif32 }"

    $opened = Start-PlatformTerminalCommand -StartupCommand $startupCommand -Title 'ESP32 Platform Install' -Prompt 'Choose where to open the ESP32 platform install terminal:'
    if (-not $opened) {
        Show-Message -Message 'ESP32 platform install terminal could not be opened.'
        return
    }

    Set-TuiNotification -Message 'ESP32 platform install started. Reopen board selection after installation finishes.' -DurationMs 4000
}

function Invoke-Esp32SetDefaultBaud {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')

    $settings = Get-Esp32ModuleSettingsData
    try {
        $settings.defaultBaud = Read-Esp32BaudInput -Title 'ESP32 Module Settings' -Prompt 'Default baud rate' -CurrentValue ([int]$settings.defaultBaud)
    }
    catch {
        Show-Message -Message $_.Exception.Message
        return
    }

    Save-Esp32ModuleSettingsData -Settings $settings
    Replace-WithEsp32ModuleSettingsMenu
}

function Invoke-Esp32SetDefaultEnvironment {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')

    $settings = Get-Esp32ModuleSettingsData
    $result = Read-Esp32OptionalStringSetting -Title 'ESP32 Module Settings' -Prompt 'Default PlatformIO environment' -CurrentValue ([string]$settings.defaultEnvironment)
    if ($result.Cancelled) {
        return
    }

    $settings.defaultEnvironment = [string]$result.Value
    Save-Esp32ModuleSettingsData -Settings $settings
    Replace-WithEsp32ModuleSettingsMenu
}

function Invoke-Esp32SetDefaultPort {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')
    Open-Esp32ModulePortSelectionMenu
}

function Invoke-Esp32OpenModuleSettingsJson {
    param($Context)

    $settingsPath = Initialize-ModuleSettingsFile -ModuleId 'esp32'
    Invoke-ActionById -Id 'files.open-in-tui' -Context @{ Path = $settingsPath }
}

function Invoke-Esp32SetProjectBoard {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')
    Open-Esp32ProjectBoardSelectionMenu -ProjectPath $Context.ProjectPath
}

function Invoke-Esp32SetProjectPort {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')
    Open-Esp32ProjectPortSelectionMenu -ProjectPath $Context.ProjectPath
}

function Invoke-Esp32SetProjectBaud {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')

    $projectPath = $Context.ProjectPath
    $settings = Get-Esp32ProjectSettingsData -ProjectPath $projectPath
    try {
        $settings.baud = Read-Esp32BaudInput -Title 'ESP32 Project Settings' -Prompt 'Project baud override' -CurrentValue ([int]$settings.baud)
    }
    catch {
        Show-Message -Message $_.Exception.Message
        return
    }

    Save-Esp32ProjectSettingsData -ProjectPath $projectPath -Settings $settings
    Replace-WithEsp32ProjectSettingsMenu -ProjectPath $projectPath
}

function Invoke-Esp32SetProjectEnvironment {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')

    $projectPath = $Context.ProjectPath
    $settings = Get-Esp32ProjectSettingsData -ProjectPath $projectPath
    $result = Read-Esp32OptionalStringSetting -Title 'ESP32 Project Settings' -Prompt 'PlatformIO environment override' -CurrentValue ([string]$settings.environment)
    if ($result.Cancelled) {
        return
    }

    $settings.environment = [string]$result.Value
    Save-Esp32ProjectSettingsData -ProjectPath $projectPath -Settings $settings
    Replace-WithEsp32ProjectSettingsMenu -ProjectPath $projectPath
}

function Invoke-Esp32OpenProjectSettingsJson {
    param($Context)

    $projectPath = $Context.ProjectPath
    $settingsPath = Initialize-ProjectSettingsFile -ModuleId 'esp32' -ProjectPath $projectPath
    Invoke-ActionById -Id 'files.open-in-tui' -Context @{ Path = $settingsPath }
}

function Invoke-Esp32SearchDefaultBoard {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')
    $filter = (Prompt-ForInput -Title 'ESP32 Board Search' -Prompt 'Enter a board search filter. Leave blank to list all installed ESP32 boards.').Trim()
    Replace-WithEsp32ModuleBoardSelectionMenu -Filter $filter
}

function Invoke-Esp32SearchProjectBoard {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')
    $filter = (Prompt-ForInput -Title 'ESP32 Board Search' -Prompt 'Enter a board search filter. Leave blank to list all installed ESP32 boards.').Trim()
    Replace-WithEsp32ProjectBoardSelectionMenu -ProjectPath $Context.ProjectPath -Filter $filter
}

function Invoke-Esp32ChooseDefaultBoard {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')
    $settings = Get-Esp32ModuleSettingsData
    $settings.defaultBoard = [string]$Context.Value
    Save-Esp32ModuleSettingsData -Settings $settings
    Replace-WithEsp32ModuleSettingsMenu
}

function Invoke-Esp32ManualDefaultBoard {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')
    $settings = Get-Esp32ModuleSettingsData
    $result = Read-Esp32OptionalStringSetting -Title 'ESP32 Module Settings' -Prompt 'Default board id' -CurrentValue ([string]$settings.defaultBoard)
    if ($result.Cancelled) { return }
    $settings.defaultBoard = [string]$result.Value
    Save-Esp32ModuleSettingsData -Settings $settings
    Replace-WithEsp32ModuleSettingsMenu
}

function Invoke-Esp32ChooseProjectBoard {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')
    $settings = Get-Esp32ProjectSettingsData -ProjectPath $Context.ProjectPath
    $settings.board = [string]$Context.Value
    Save-Esp32ProjectSettingsData -ProjectPath $Context.ProjectPath -Settings $settings
    Replace-WithEsp32ProjectSettingsMenu -ProjectPath $Context.ProjectPath
}

function Invoke-Esp32ManualProjectBoard {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')
    $settings = Get-Esp32ProjectSettingsData -ProjectPath $Context.ProjectPath
    $result = Read-Esp32OptionalStringSetting -Title 'ESP32 Project Settings' -Prompt 'Project board override' -CurrentValue ([string]$settings.board)
    if ($result.Cancelled) { return }
    $settings.board = [string]$result.Value
    Save-Esp32ProjectSettingsData -ProjectPath $Context.ProjectPath -Settings $settings
    Replace-WithEsp32ProjectSettingsMenu -ProjectPath $Context.ProjectPath
}

function Invoke-Esp32ChooseDefaultPort {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')
    $settings = Get-Esp32ModuleSettingsData
    $settings.defaultPort = [string]$Context.Value
    Save-Esp32ModuleSettingsData -Settings $settings
    Replace-WithEsp32ModuleSettingsMenu
}

function Invoke-Esp32ManualDefaultPort {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')
    $settings = Get-Esp32ModuleSettingsData
    $result = Read-Esp32OptionalStringSetting -Title 'ESP32 Module Settings' -Prompt 'Default COM port' -CurrentValue ([string]$settings.defaultPort)
    if ($result.Cancelled) { return }
    $settings.defaultPort = [string]$result.Value
    Save-Esp32ModuleSettingsData -Settings $settings
    Replace-WithEsp32ModuleSettingsMenu
}

function Invoke-Esp32ChooseProjectPort {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')
    $settings = Get-Esp32ProjectSettingsData -ProjectPath $Context.ProjectPath
    $settings.port = [string]$Context.Value
    Save-Esp32ProjectSettingsData -ProjectPath $Context.ProjectPath -Settings $settings
    Replace-WithEsp32ProjectSettingsMenu -ProjectPath $Context.ProjectPath
}

function Invoke-Esp32ManualProjectPort {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'esp32').ActionsRoot 'settings-menu-actions.ps1')
    $settings = Get-Esp32ProjectSettingsData -ProjectPath $Context.ProjectPath
    $result = Read-Esp32OptionalStringSetting -Title 'ESP32 Project Settings' -Prompt 'Project COM port override' -CurrentValue ([string]$settings.port)
    if ($result.Cancelled) { return }
    $settings.port = [string]$result.Value
    Save-Esp32ProjectSettingsData -ProjectPath $Context.ProjectPath -Settings $settings
    Replace-WithEsp32ProjectSettingsMenu -ProjectPath $Context.ProjectPath
}
