function Get-WebAppModuleSettingsData {
    $settingsPath = Initialize-ModuleSettingsFile -ModuleId 'webapp'
    $settings = Read-JsonFileAsHashtable -Path $settingsPath -Fallback @{
        packageManager = 'npm'
        devCommand     = ''
    }

    if (-not $settings.ContainsKey('packageManager')) { $settings.packageManager = 'npm'   }
    if (-not $settings.ContainsKey('devCommand'))     { $settings.devCommand     = ''     }
    if (-not $settings.ContainsKey('aiTool'))         { $settings.aiTool         = 'codex' }

    return $settings
}

function Save-WebAppModuleSettingsData {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Settings
    )

    $settingsPath = Initialize-ModuleSettingsFile -ModuleId 'webapp'
    Write-JsonFile -Path $settingsPath -InputObject @{
        packageManager = [string]$Settings.packageManager
        devCommand     = [string]$Settings.devCommand
        aiTool         = [string]$Settings.aiTool
    }
}

function Get-WebAppProjectSettingsData {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    $settingsPath = Initialize-ProjectSettingsFile -ModuleId 'webapp' -ProjectPath $ProjectPath
    $settings = Read-JsonFileAsHashtable -Path $settingsPath -Fallback @{
        mode         = 'basic'
        devCommand   = ''
        testCommand  = ''
        buildCommand = ''
    }

    if (-not $settings.ContainsKey('mode'))         { $settings.mode         = 'basic' }
    if (-not $settings.ContainsKey('devCommand'))   { $settings.devCommand   = ''      }
    if (-not $settings.ContainsKey('testCommand'))  { $settings.testCommand  = ''      }
    if (-not $settings.ContainsKey('buildCommand')) { $settings.buildCommand = ''      }

    return $settings
}

function Save-WebAppProjectSettingsData {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath,

        [Parameter(Mandatory)]
        [hashtable]$Settings
    )

    $settingsPath = Initialize-ProjectSettingsFile -ModuleId 'webapp' -ProjectPath $ProjectPath
    Write-JsonFile -Path $settingsPath -InputObject @{
        mode         = [string]$Settings.mode
        devCommand   = [string]$Settings.devCommand
        testCommand  = [string]$Settings.testCommand
        buildCommand = [string]$Settings.buildCommand
    }
}

function Read-WebAppEffectiveSettings {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    $moduleSettings  = Get-WebAppModuleSettingsData
    $projectSettings = Get-WebAppProjectSettingsData -ProjectPath $ProjectPath

    $effectiveDevCommand = [string]$projectSettings.devCommand
    if ([string]::IsNullOrWhiteSpace($effectiveDevCommand)) {
        $effectiveDevCommand = [string]$moduleSettings.devCommand
    }

    return @{
        mode           = [string]$projectSettings.mode
        devCommand     = $effectiveDevCommand
        testCommand    = [string]$projectSettings.testCommand
        buildCommand   = [string]$projectSettings.buildCommand
        packageManager = [string]$moduleSettings.packageManager
        project        = $projectSettings
        module         = $moduleSettings
    }
}

function Format-WebAppSettingValue {
    param(
        [string]$Value,
        [string]$EmptyLabel = '(not set)'
    )

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return $EmptyLabel
    }

    return $Value
}

function Read-WebAppStringSetting {
    param(
        [Parameter(Mandatory)]
        [string]$Title,

        [Parameter(Mandatory)]
        [string]$Prompt,

        [string]$CurrentValue = ''
    )

    $raw = (Prompt-ForInput -Title $Title -Prompt ("{0}`nCurrent value: {1}`nLeave blank to cancel. Enter - to clear." -f $Prompt, (Format-WebAppSettingValue -Value $CurrentValue -EmptyLabel '(not set)'))).Trim()

    if ([string]::IsNullOrWhiteSpace($raw)) {
        return [pscustomobject]@{ Cancelled = $true; Value = $CurrentValue }
    }

    if ($raw -eq '-') {
        return [pscustomobject]@{ Cancelled = $false; Value = '' }
    }

    return [pscustomobject]@{ Cancelled = $false; Value = $raw }
}
