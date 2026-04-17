function Get-GeneralModuleSettingsData {
    $settingsPath = Initialize-ModuleSettingsFile -ModuleId 'general'
    $settings = Read-JsonFileAsHashtable -Path $settingsPath -Fallback @{
        aiTool = 'codex'
    }

    if (-not $settings.ContainsKey('aiTool')) {
        $settings.aiTool = 'codex'
    }

    return $settings
}

function Save-GeneralModuleSettingsData {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Settings
    )

    $settingsPath = Initialize-ModuleSettingsFile -ModuleId 'general'
    Write-JsonFile -Path $settingsPath -InputObject @{
        aiTool = [string]$Settings.aiTool
    }
}

function Get-GeneralProjectSettingsData {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    $settingsPath = Initialize-ProjectSettingsFile -ModuleId 'general' -ProjectPath $ProjectPath
    $settings = Read-JsonFileAsHashtable -Path $settingsPath -Fallback @{
        mode = 'basic'
    }

    if (-not $settings.ContainsKey('mode')) {
        $settings.mode = 'basic'
    }

    return $settings
}

function Save-GeneralProjectSettingsData {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath,

        [Parameter(Mandatory)]
        [hashtable]$Settings
    )

    $settingsPath = Initialize-ProjectSettingsFile -ModuleId 'general' -ProjectPath $ProjectPath
    Write-JsonFile -Path $settingsPath -InputObject @{
        mode = [string]$Settings.mode
    }
}

function Read-GeneralEffectiveSettings {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    $moduleSettings = Get-GeneralModuleSettingsData
    $projectSettings = Get-GeneralProjectSettingsData -ProjectPath $ProjectPath

    return @{
        mode = [string]$projectSettings.mode
        project = $projectSettings
        module = $moduleSettings
    }
}

function Format-GeneralSettingValue {
    param(
        [string]$Value,
        [string]$EmptyLabel = '(not set)'
    )

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return $EmptyLabel
    }

    return $Value
}

function Read-GeneralStringSetting {
    param(
        [Parameter(Mandatory)]
        [string]$Title,

        [Parameter(Mandatory)]
        [string]$Prompt,

        [string]$CurrentValue = ''
    )

    $raw = (Prompt-ForInput -Title $Title -Prompt ("{0}`nCurrent value: {1}`nLeave blank to cancel. Enter - to clear." -f $Prompt, (Format-GeneralSettingValue -Value $CurrentValue -EmptyLabel '(not set)'))).Trim()

    if ([string]::IsNullOrWhiteSpace($raw)) {
        return [pscustomobject]@{ Cancelled = $true; Value = $CurrentValue }
    }

    if ($raw -eq '-') {
        return [pscustomobject]@{ Cancelled = $false; Value = '' }
    }

    return [pscustomobject]@{ Cancelled = $false; Value = $raw }
}
