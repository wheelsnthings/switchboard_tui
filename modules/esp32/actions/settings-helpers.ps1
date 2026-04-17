function Get-Esp32ModuleSettingsData {
    $settingsPath = Initialize-ModuleSettingsFile -ModuleId 'esp32'
    $settings = Read-JsonFileAsHashtable -Path $settingsPath -Fallback @{
        platformIoExePath = ''
        aiTool = 'codex'
        defaultBoard = ''
        defaultBaud = 115200
        defaultEnvironment = ''
        defaultPort = ''
    }

    if (-not $settings.ContainsKey('platformIoExePath')) {
        $settings.platformIoExePath = ''
    }
    if (-not $settings.ContainsKey('aiTool')) {
        $settings.aiTool = 'codex'
    }
    if (-not $settings.ContainsKey('defaultBoard')) {
        $settings.defaultBoard = ''
    }
    if (-not $settings.ContainsKey('defaultBaud') -or $settings.defaultBaud -eq $null -or -not ($settings.defaultBaud -as [int])) {
        $settings.defaultBaud = 115200
    }
    if (-not $settings.ContainsKey('defaultEnvironment')) {
        $settings.defaultEnvironment = ''
    }
    if (-not $settings.ContainsKey('defaultPort')) {
        $settings.defaultPort = ''
    }

    return $settings
}

function Save-Esp32ModuleSettingsData {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Settings
    )

    $settingsPath = Initialize-ModuleSettingsFile -ModuleId 'esp32'
    Write-JsonFile -Path $settingsPath -InputObject @{
        platformIoExePath = [string]$Settings.platformIoExePath
        aiTool = [string]$Settings.aiTool
        defaultBoard = [string]$Settings.defaultBoard
        defaultBaud = [int]$Settings.defaultBaud
        defaultEnvironment = [string]$Settings.defaultEnvironment
        defaultPort = [string]$Settings.defaultPort
    }
}

function Get-Esp32ProjectSettingsData {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    $settingsPath = Initialize-ProjectSettingsFile -ModuleId 'esp32' -ProjectPath $ProjectPath
    $settings = Read-JsonFileAsHashtable -Path $settingsPath -Fallback @{
        mode = 'basic'
        board = ''
        baud = 115200
        port = ''
        environment = ''
    }

    if (-not $settings.ContainsKey('mode')) {
        $settings.mode = 'basic'
    }
    if (-not $settings.ContainsKey('board')) {
        $settings.board = ''
    }
    if (-not $settings.ContainsKey('port')) {
        $settings.port = ''
    }
    if (-not $settings.ContainsKey('environment')) {
        $settings.environment = ''
    }
    if (-not $settings.ContainsKey('baud') -or $settings.baud -eq $null -or -not ($settings.baud -as [int])) {
        $settings.baud = 115200
    }

    return $settings
}

function Save-Esp32ProjectSettingsData {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath,

        [Parameter(Mandatory)]
        [hashtable]$Settings
    )

    $settingsPath = Initialize-ProjectSettingsFile -ModuleId 'esp32' -ProjectPath $ProjectPath
    Write-JsonFile -Path $settingsPath -InputObject @{
        mode = [string]$Settings.mode
        board = [string]$Settings.board
        baud = [int]$Settings.baud
        port = [string]$Settings.port
        environment = [string]$Settings.environment
    }
}

function Read-Esp32EffectiveSettings {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    $moduleSettings = Get-Esp32ModuleSettingsData
    $projectSettings = Get-Esp32ProjectSettingsData -ProjectPath $ProjectPath

    $effectiveBoard = [string]$projectSettings.board
    if ([string]::IsNullOrWhiteSpace($effectiveBoard)) {
        $effectiveBoard = [string]$moduleSettings.defaultBoard
    }

    $effectiveBaud = [int]$projectSettings.baud
    if (-not $effectiveBaud) {
        $effectiveBaud = [int]$moduleSettings.defaultBaud
    }

    $effectiveEnvironment = [string]$projectSettings.environment
    if ([string]::IsNullOrWhiteSpace($effectiveEnvironment)) {
        $effectiveEnvironment = [string]$moduleSettings.defaultEnvironment
    }

    $effectivePort = [string]$projectSettings.port
    if ([string]::IsNullOrWhiteSpace($effectivePort)) {
        $effectivePort = [string]$moduleSettings.defaultPort
    }

    $availableEnvironments = @(Get-Esp32PlatformIoEnvironments -ProjectPath $ProjectPath)
    if ([string]::IsNullOrWhiteSpace($effectiveEnvironment) -and $availableEnvironments.Count -eq 1) {
        $effectiveEnvironment = [string]$availableEnvironments[0]
    }

    return @{
        mode = [string]$projectSettings.mode
        board = $effectiveBoard
        baud = $effectiveBaud
        port = $effectivePort
        environment = $effectiveEnvironment
        availableEnvironments = $availableEnvironments
        project = $projectSettings
        module = $moduleSettings
    }
}

function Read-Esp32BaudInput {
    param(
        [Parameter(Mandatory)]
        [string]$Title,

        [Parameter(Mandatory)]
        [string]$Prompt,

        [Parameter(Mandatory)]
        [int]$CurrentValue
    )

    $raw = (Prompt-ForInput -Title $Title -Prompt ("{0}`nCurrent value: {1}`nLeave blank to keep the current value." -f $Prompt, $CurrentValue)).Trim()
    if ([string]::IsNullOrWhiteSpace($raw)) {
        return $CurrentValue
    }

    $parsed = 0
    if (-not [int]::TryParse($raw, [ref]$parsed) -or $parsed -le 0) {
        throw "Baud must be a positive integer."
    }

    return $parsed
}

function Format-Esp32SettingValue {
    param(
        [string]$Value,
        [string]$EmptyLabel = '(empty)'
    )

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return $EmptyLabel
    }

    return $Value
}

function Read-Esp32OptionalStringSetting {
    param(
        [Parameter(Mandatory)]
        [string]$Title,

        [Parameter(Mandatory)]
        [string]$Prompt,

        [string]$CurrentValue = ''
    )

    $raw = (Prompt-ForInput -Title $Title -Prompt ("{0}`nCurrent value: {1}`nLeave blank to cancel. Enter - to clear the value." -f $Prompt, (Format-Esp32SettingValue -Value $CurrentValue -EmptyLabel '(empty)'))).Trim()
    if ([string]::IsNullOrWhiteSpace($raw)) {
        return [pscustomobject]@{
            Cancelled = $true
            Value = $CurrentValue
        }
    }

    if ($raw -eq '-') {
        return [pscustomobject]@{
            Cancelled = $false
            Value = ''
        }
    }

    return [pscustomobject]@{
        Cancelled = $false
        Value = $raw
    }
}

function Get-Esp32PlatformIoIniPath {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    return Join-Path $ProjectPath 'platformio.ini'
}

function Get-Esp32PlatformIoCoreDir {
    $coreDir = Join-Path (Get-DataRoot) 'platformio-core'
    Ensure-DirectoryExists -Path $coreDir
    return $coreDir
}

function Get-Esp32PlatformIoEnvironments {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    $platformIoIniPath = Get-Esp32PlatformIoIniPath -ProjectPath $ProjectPath
    if (-not (Test-Path -LiteralPath $platformIoIniPath -PathType Leaf)) {
        return @()
    }

    $environments = New-Object System.Collections.Generic.List[string]
    $pattern = '^\s*\[env:([^\]]+)\]\s*$'

    foreach ($line in (Get-Content -LiteralPath $platformIoIniPath)) {
        $match = [regex]::Match($line, $pattern)
        if ($match.Success) {
            $name = $match.Groups[1].Value.Trim()
            if (-not [string]::IsNullOrWhiteSpace($name) -and -not $environments.Contains($name)) {
                $environments.Add($name)
            }
        }
    }

    return @($environments)
}

function Test-Esp32PlatformIoProject {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    if ([string]::IsNullOrWhiteSpace($ProjectPath)) {
        return $false
    }

    if (-not (Test-Path -LiteralPath $ProjectPath -PathType Container)) {
        return $false
    }

    return (Test-Path -LiteralPath (Get-Esp32PlatformIoIniPath -ProjectPath $ProjectPath) -PathType Leaf)
}

function Assert-Esp32PlatformIoProject {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath,

        [Parameter(Mandatory)]
        [string]$ActionLabel
    )

    if ([string]::IsNullOrWhiteSpace($ProjectPath) -or -not (Test-Path -LiteralPath $ProjectPath -PathType Container)) {
        Show-Message -Message ("ESP32 {0} could not start because the project path was missing." -f $ActionLabel)
        return $false
    }

    $platformIoIniPath = Get-Esp32PlatformIoIniPath -ProjectPath $ProjectPath
    if (-not (Test-Path -LiteralPath $platformIoIniPath -PathType Leaf)) {
        Show-Message -Message ("ESP32 {0} could not start because this project is missing `platformio.ini`.`n`nProject: {1}`nExpected file: {2}" -f $ActionLabel, $ProjectPath, $platformIoIniPath)
        return $false
    }

    return $true
}

function Test-Esp32PlatformIoCliAvailable {
    return ($null -ne (Get-Esp32PlatformIoCommand))
}

function Get-Esp32CandidatePlatformIoPaths {
    $candidates = New-Object System.Collections.Generic.List[string]

    $userProfile = [Environment]::GetFolderPath('UserProfile')
    if (-not [string]::IsNullOrWhiteSpace($userProfile)) {
        $candidates.Add((Join-Path $userProfile '.platformio\penv\Scripts\pio.exe'))
        $candidates.Add((Join-Path $userProfile '.platformio\penv\Scripts\platformio.exe'))
        $candidates.Add((Join-Path $userProfile '.platformio\venv\Scripts\pio.exe'))
        $candidates.Add((Join-Path $userProfile '.platformio\venv\Scripts\platformio.exe'))
    }

    $pythonCommand = Get-Command python -ErrorAction SilentlyContinue
    if ($null -ne $pythonCommand -and -not [string]::IsNullOrWhiteSpace([string]$pythonCommand.Source)) {
        $pythonDirectory = Split-Path -Parent ([string]$pythonCommand.Source)
        if (-not [string]::IsNullOrWhiteSpace($pythonDirectory)) {
            $pythonRoot = Split-Path -Parent $pythonDirectory
            if (-not [string]::IsNullOrWhiteSpace($pythonRoot)) {
                $candidates.Add((Join-Path $pythonRoot 'Scripts\pio.exe'))
                $candidates.Add((Join-Path $pythonRoot 'Scripts\platformio.exe'))
            }
        }
    }

    # pip --user commonly installs console scripts here on Windows.
    $appDataRoaming = [Environment]::GetFolderPath('ApplicationData')
    if (-not [string]::IsNullOrWhiteSpace($appDataRoaming)) {
        $pythonScriptsRoots = Get-ChildItem -LiteralPath (Join-Path $appDataRoaming 'Python') -Directory -ErrorAction SilentlyContinue
        foreach ($scriptsRoot in $pythonScriptsRoots) {
            $candidates.Add((Join-Path $scriptsRoot.FullName 'Scripts\pio.exe'))
            $candidates.Add((Join-Path $scriptsRoot.FullName 'Scripts\platformio.exe'))
        }
    }

    return @($candidates | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | Select-Object -Unique)
}

function Resolve-Esp32PlatformIoCommand {
    $settings = Get-Esp32ModuleSettingsData
    if (-not [string]::IsNullOrWhiteSpace($settings.platformIoExePath) -and (Test-Path -LiteralPath $settings.platformIoExePath -PathType Leaf)) {
        return [pscustomobject]@{
            Command = [string]$settings.platformIoExePath
            ResolutionSource = 'explicit-setting'
            ExplicitPathValue = [string]$settings.platformIoExePath
        }
    }

    foreach ($candidate in (Get-Esp32CandidatePlatformIoPaths)) {
        if (Test-Path -LiteralPath $candidate -PathType Leaf) {
            return [pscustomobject]@{
                Command = [string]$candidate
                ResolutionSource = 'standard-location'
                ExplicitPathValue = [string]$settings.platformIoExePath
            }
        }
    }

    $command = Get-Command pio -ErrorAction SilentlyContinue
    if ($null -ne $command) {
        return [pscustomobject]@{
            Command = [string]$command.Source
            ResolutionSource = 'path'
            ExplicitPathValue = [string]$settings.platformIoExePath
        }
    }

    $platformIoCommand = Get-Command platformio -ErrorAction SilentlyContinue
    if ($null -ne $platformIoCommand) {
        return [pscustomobject]@{
            Command = [string]$platformIoCommand.Source
            ResolutionSource = 'path'
            ExplicitPathValue = [string]$settings.platformIoExePath
        }
    }

    return [pscustomobject]@{
        Command = $null
        ResolutionSource = 'not-found'
        ExplicitPathValue = [string]$settings.platformIoExePath
    }
}

function Get-Esp32PlatformIoCommand {
    $resolved = Resolve-Esp32PlatformIoCommand
    if ($null -eq $resolved) {
        return $null
    }

    return [string]$resolved.Command
}

function Get-Esp32InstalledBoards {
    param(
        [string]$Filter = ''
    )

    if (-not (Test-Esp32PlatformIoCliAvailable)) {
        return @()
    }

    $args = @('boards', '--installed', '--json-output')

    try {
        $pioCommand = Get-Esp32PlatformIoCommand
        if ([string]::IsNullOrWhiteSpace($pioCommand)) {
            return @()
        }

        $platformIoCoreDir = Get-Esp32PlatformIoCoreDir
        $previousCoreDir = $env:PLATFORMIO_CORE_DIR
        $env:PLATFORMIO_CORE_DIR = $platformIoCoreDir
        try {
            $raw = & $pioCommand @args 2>$null
        }
        finally {
            $env:PLATFORMIO_CORE_DIR = $previousCoreDir
        }
        if ([string]::IsNullOrWhiteSpace(($raw | Out-String))) {
            return @()
        }

        $parsed = $raw | ConvertFrom-Json
        $items = if ($parsed -is [System.Array]) { @($parsed) } elseif ($null -eq $parsed) { @() } else { @($parsed) }

        $esp32Boards = @()
        foreach ($item in $items) {
            $platformName = ''
            if ($item.PSObject.Properties.Name -contains 'platform') {
                $platformName = [string]$item.platform
            }
            elseif ($item.PSObject.Properties.Name -contains 'platforms') {
                $platformName = [string]($item.platforms -join ' ')
            }

            $id = if ($item.PSObject.Properties.Name -contains 'id') { [string]$item.id } else { '' }
            $name = if ($item.PSObject.Properties.Name -contains 'name') { [string]$item.name } else { '' }

            $isEsp32 = $false
            if ($platformName -match 'espressif32') {
                $isEsp32 = $true
            }
            elseif ($id -match 'esp32|esp32s2|esp32s3|esp32c3|esp32c6|esp32h2') {
                $isEsp32 = $true
            }
            elseif ($name -match 'ESP32') {
                $isEsp32 = $true
            }

            if (-not $isEsp32) {
                continue
            }

            if (-not [string]::IsNullOrWhiteSpace($Filter)) {
                $haystack = "$id $name $platformName"
                if ($haystack -notmatch [regex]::Escape($Filter)) {
                    continue
                }
            }

            $esp32Boards += $item
        }

        return @($esp32Boards)
    }
    catch {
        return @()
    }
}


function Get-Esp32SerialPorts {
    $ports = New-Object System.Collections.Generic.List[object]
    $seen = New-Object System.Collections.Generic.HashSet[string]

    if (Test-Esp32PlatformIoCliAvailable) {
        try {
            $pioCommand = Get-Esp32PlatformIoCommand
            $platformIoCoreDir = Get-Esp32PlatformIoCoreDir
            $previousCoreDir = $env:PLATFORMIO_CORE_DIR
            $env:PLATFORMIO_CORE_DIR = $platformIoCoreDir
            try {
                $raw = & $pioCommand device list --serial --json-output 2>$null
            }
            finally {
                $env:PLATFORMIO_CORE_DIR = $previousCoreDir
            }
            if (-not [string]::IsNullOrWhiteSpace(($raw | Out-String))) {
                $parsed = $raw | ConvertFrom-Json
                $items = if ($parsed -is [System.Array]) { @($parsed) } elseif ($null -eq $parsed) { @() } else { @($parsed) }
                foreach ($item in $items) {
                    $port = [string]$item.port
                    if ([string]::IsNullOrWhiteSpace($port)) {
                        continue
                    }

                    if ($seen.Add($port.ToUpperInvariant())) {
                        $description = [string]$item.description
                        if ([string]::IsNullOrWhiteSpace($description)) {
                            $description = [string]$item.hwids
                        }

                        $ports.Add([pscustomobject]@{
                            Port = $port
                            Description = $description
                        })
                    }
                }
            }
        }
        catch {
            # Fall back to basic serial-port enumeration below.
        }
    }

    try {
        foreach ($portName in [System.IO.Ports.SerialPort]::GetPortNames() | Sort-Object) {
            if ($seen.Add($portName.ToUpperInvariant())) {
                $ports.Add([pscustomobject]@{
                    Port = $portName
                    Description = ''
                })
            }
        }
    }
    catch {
        # Ignore fallback errors and return what we have.
    }

    return @($ports | Sort-Object Port)
}

function Assert-Esp32PlatformIoCliAvailable {
    param(
        [Parameter(Mandatory)]
        [string]$ActionLabel
    )

    if (-not (Test-Esp32PlatformIoCliAvailable)) {
        Show-Message -Message ("ESP32 {0} could not start because PlatformIO CLI could not be found.`n`nSet `platformIoExePath` in ESP32 module settings or make `pio` available on PATH." -f $ActionLabel)
        return $false
    }

    return $true
}

function Resolve-Esp32EnvironmentForAction {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath,

        [Parameter(Mandatory)]
        [string]$ActionLabel
    )

    $effective = Read-Esp32EffectiveSettings -ProjectPath $ProjectPath
    $availableEnvironments = @($effective.availableEnvironments)

    if (-not [string]::IsNullOrWhiteSpace($effective.environment)) {
        return $effective
    }

    if ($availableEnvironments.Count -le 1) {
        return $effective
    }

    Show-Message -Message ("ESP32 {0} needs a PlatformIO environment selection before it can continue.`n`nProject: {1}`nDetected environments: {2}`n`nSet a project or module environment in ESP32 settings first." -f $ActionLabel, $ProjectPath, ($availableEnvironments -join ', '))
    return $null
}
