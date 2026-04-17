function Get-CommandDependencyStatus {
    param(
        [Parameter(Mandatory)]
        [string]$Id,

        [Parameter(Mandatory)]
        [string]$Label,

        [Parameter(Mandatory)]
        [string[]]$Commands,

        [Parameter(Mandatory)]
        [string]$UsageNote
    )

    foreach ($commandName in $Commands) {
        $command = Get-Command $commandName -ErrorAction SilentlyContinue
        if ($null -ne $command) {
            return [pscustomobject]@{
                Id = $Id
                Label = $Label
                Found = $true
                ResolvedPath = [string]$command.Source
                ResolutionSource = 'path'
                Notes = ''
                UsageNote = $UsageNote
                SupportsInstall = $false
                SupportsExplicitPath = $false
            }
        }
    }

    return [pscustomobject]@{
        Id = $Id
        Label = $Label
        Found = $false
        ResolvedPath = ''
        ResolutionSource = 'not-found'
        Notes = ''
        UsageNote = $UsageNote
        SupportsInstall = $false
        SupportsExplicitPath = $false
    }
}

function Get-DependencyDefinitions {
    return @(
        [pscustomobject]@{
            Id = 'git'
            Category = 'Shared Tooling'
            ModuleIds = @('esp32', 'webapp', 'general', 'python')
        }
        [pscustomobject]@{
            Id = 'micro'
            Category = 'Shared Tooling'
            ModuleIds = @('esp32', 'webapp', 'general', 'python')
        }
        [pscustomobject]@{
            Id = 'python'
            Category = 'Shared Tooling'
            ModuleIds = @('esp32', 'webapp', 'python')
        }
        [pscustomobject]@{
            Id = 'platformio'
            Category = 'ESP32 Tooling'
            ModuleIds = @('esp32')
        }
        [pscustomobject]@{
            Id = 'esp32-platform-support'
            Category = 'ESP32 Tooling'
            ModuleIds = @('esp32')
        }
        [pscustomobject]@{
            Id = 'codex'
            Category = 'AI Tooling'
            ModuleIds = @('esp32', 'webapp', 'general')
        }
        [pscustomobject]@{
            Id = 'claude'
            Category = 'AI Tooling'
            ModuleIds = @('esp32', 'webapp', 'general')
        }
        [pscustomobject]@{
            Id = 'gemini'
            Category = 'AI Tooling'
            ModuleIds = @('esp32', 'webapp', 'general')
        }
    )
}

function Get-DependencyDefinition {
    param(
        [Parameter(Mandatory)]
        [string]$DependencyId
    )

    return @(Get-DependencyDefinitions | Where-Object { $_.Id -eq $DependencyId } | Select-Object -First 1)[0]
}

function Get-DependencyIdsForModule {
    param(
        [string]$ModuleId
    )

    if ([string]::IsNullOrWhiteSpace($ModuleId)) {
        return @((Get-DependencyDefinitions | ForEach-Object { [string]$_.Id }))
    }

    return @(
        Get-DependencyDefinitions |
            Where-Object { @($_.ModuleIds) -contains $ModuleId } |
            ForEach-Object { [string]$_.Id }
    )
}

function Test-WingetAvailable {
    return ($null -ne (Get-Command winget -ErrorAction SilentlyContinue))
}

function Get-PythonDependencyStatus {
    $python = Get-Command python -ErrorAction SilentlyContinue
    if ($null -ne $python) {
        return [pscustomobject]@{
            Id = 'python'
            Label = 'Python'
            Found = $true
            ResolvedPath = [string]$python.Source
            ResolutionSource = 'path'
            Notes = ''
            UsageNote = 'Used by the Web App server workflow and PlatformIO installation.'
            SupportsInstall = $false
            SupportsExplicitPath = $false
        }
    }

    $py = Get-Command py -ErrorAction SilentlyContinue
    if ($null -ne $py) {
        return [pscustomobject]@{
            Id = 'python'
            Label = 'Python'
            Found = $true
            ResolvedPath = [string]$py.Source
            ResolutionSource = 'path'
            Notes = 'Resolved through the py launcher.'
            UsageNote = 'Used by the Web App server workflow and PlatformIO installation.'
            SupportsInstall = $false
            SupportsExplicitPath = $false
        }
    }

    return [pscustomobject]@{
        Id = 'python'
        Label = 'Python'
        Found = $false
        ResolvedPath = ''
        ResolutionSource = 'not-found'
        Notes = ''
        UsageNote = 'Used by the Web App server workflow and PlatformIO installation.'
        SupportsInstall = $false
        SupportsExplicitPath = $false
    }
}

function Get-PlatformIoDependencyStatus {
    $module = Get-ModuleInfo -ModuleId 'esp32'
    . (Join-Path $module.ActionsRoot 'settings-helpers.ps1')

    $settings = Get-Esp32ModuleSettingsData
    $resolved = Resolve-Esp32PlatformIoCommand
    $notes = ''
    if (-not [string]::IsNullOrWhiteSpace([string]$settings.platformIoExePath) -and -not (Test-Path -LiteralPath $settings.platformIoExePath -PathType Leaf)) {
        $notes = ("Explicit path is set but was not found: {0}" -f [string]$settings.platformIoExePath)
    }

    return [pscustomobject]@{
        Id = 'platformio'
        Label = 'PlatformIO'
        Found = (-not [string]::IsNullOrWhiteSpace([string]$resolved.Command))
        ResolvedPath = [string]$resolved.Command
        ResolutionSource = [string]$resolved.ResolutionSource
        Notes = $notes
        UsageNote = 'Used by ESP32 upload and serial monitor.'
        SupportsInstall = $true
        SupportsExplicitPath = $true
        ExplicitPathValue = [string]$settings.platformIoExePath
    }
}

function Get-Esp32PlatformSupportDependencyStatus {
    $module = Get-ModuleInfo -ModuleId 'esp32'
    . (Join-Path $module.ActionsRoot 'settings-helpers.ps1')

    $platformIoStatus = Get-PlatformIoDependencyStatus
    if (-not $platformIoStatus.Found) {
        return [pscustomobject]@{
            Id = 'esp32-platform-support'
            Label = 'ESP32 Platform Support'
            Found = $false
            ResolvedPath = ''
            ResolutionSource = 'platformio-missing'
            Notes = 'PlatformIO must be installed first.'
            UsageNote = 'Used by ESP32 board selection, build, upload, and serial monitor.'
            SupportsInstall = $false
            SupportsExplicitPath = $false
        }
    }

    $platformRoot = Join-Path (Get-Esp32PlatformIoCoreDir) 'platforms\espressif32'
    $found = Test-Path -LiteralPath $platformRoot -PathType Container

    return [pscustomobject]@{
        Id = 'esp32-platform-support'
        Label = 'ESP32 Platform Support'
        Found = $found
        ResolvedPath = $(if ($found) { $platformRoot } else { '' })
        ResolutionSource = $(if ($found) { 'platformio-core-dir' } else { 'not-found' })
        Notes = $(if ($found) { '' } else { 'Install the espressif32 platform to populate the ESP32 board list.' })
        UsageNote = 'Used by ESP32 board selection, build, upload, and serial monitor.'
        SupportsInstall = $platformIoStatus.Found
        SupportsExplicitPath = $false
    }
}

function Get-DependencyStatus {
    param(
        [Parameter(Mandatory)]
        [string]$DependencyId
    )

    switch ($DependencyId) {
        'platformio' { return (Get-PlatformIoDependencyStatus) }
        'esp32-platform-support' { return (Get-Esp32PlatformSupportDependencyStatus) }
        'micro' { return (Get-CommandDependencyStatus -Id 'micro' -Label 'micro' -Commands @('micro') -UsageNote 'Used by Open In TUI file editing.') }
        'python' { return (Get-PythonDependencyStatus) }
        'git' { return (Get-CommandDependencyStatus -Id 'git' -Label 'git' -Commands @('git') -UsageNote 'Used by project initialization and general source control workflows.') }
        'codex' { return (Get-CommandDependencyStatus -Id 'codex' -Label 'codex' -Commands @('codex') -UsageNote 'Used by Web App Run AI when codex is selected.') }
        'claude' { return (Get-CommandDependencyStatus -Id 'claude' -Label 'claude' -Commands @('claude') -UsageNote 'Used by Web App Run AI when claude is selected.') }
        'gemini' { return (Get-CommandDependencyStatus -Id 'gemini' -Label 'gemini' -Commands @('gemini') -UsageNote 'Used by Web App Run AI when gemini is selected.') }
        default {
            throw "Unknown dependency: $DependencyId"
        }
    }
}

function Get-DependencyInstallCapability {
    param(
        [Parameter(Mandatory)]
        [string]$DependencyId
    )

    switch ($DependencyId) {
        'platformio' { return $true }
        'micro' { return (Test-WingetAvailable) }
        'git' { return (Test-WingetAvailable) }
        default { return $false }
    }
}

function Get-KnownDependencyIds {
    return @((Get-DependencyDefinitions | ForEach-Object { [string]$_.Id }))
}

function Get-AllDependencyStatuses {
    param(
        [string]$ModuleId
    )

    $statuses = @()
    foreach ($dependencyId in (Get-DependencyIdsForModule -ModuleId $ModuleId)) {
        $statuses += Get-DependencyStatus -DependencyId $dependencyId
    }

    return @($statuses)
}

function Get-DependencyIndicator {
    param(
        [Parameter(Mandatory)]
        [bool]$Found
    )

    if ($Found) {
        return [char]0x2588
    }

    return [char]0x2591
}

function Format-DependencySummary {
    param(
        [Parameter(Mandatory)]
        $Status
    )

    if ($Status.Found -and -not [string]::IsNullOrWhiteSpace([string]$Status.ResolvedPath)) {
        return [string]$Status.ResolvedPath
    }

    return 'not found'
}
