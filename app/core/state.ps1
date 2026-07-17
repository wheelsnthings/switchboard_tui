function ConvertTo-HashtableRecursive {
    param(
        [Parameter(Mandatory)]
        $InputObject
    )

    if ($null -eq $InputObject) {
        return $null
    }

    if ($InputObject -is [System.Collections.IDictionary]) {
        $result = @{}
        foreach ($key in $InputObject.Keys) {
            $result[$key] = ConvertTo-HashtableRecursive -InputObject $InputObject[$key]
        }
        return $result
    }

    if ($InputObject -is [System.Management.Automation.PSCustomObject]) {
        $result = @{}
        foreach ($property in $InputObject.PSObject.Properties) {
            $result[$property.Name] = ConvertTo-HashtableRecursive -InputObject $property.Value
        }
        return $result
    }

    if (($InputObject -is [System.Collections.IEnumerable]) -and -not ($InputObject -is [string])) {
        $items = @()
        foreach ($item in $InputObject) {
            $items += ConvertTo-HashtableRecursive -InputObject $item
        }
        return $items
    }

    return $InputObject
}

function Get-SavedAppStateData {
    $path = Get-AppStatePath
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        return @{}
    }

    $raw = Get-Content -LiteralPath $path -Raw
    if ([string]::IsNullOrWhiteSpace($raw)) {
        return @{}
    }

    try {
        $parsed = $raw | ConvertFrom-Json
    }
    catch {
        return @{}
    }

    $converted = ConvertTo-HashtableRecursive -InputObject $parsed
    if ($null -eq $converted) {
        return @{}
    }

    return $converted
}

function Save-AppStateSnapshot {
    if (-not $script:AppState) {
        return
    }

    $path = Get-AppStatePath
    $snapshot = @{
        SectionStates = $script:AppState.PersistedSectionStates
        MenuVisibility = $script:AppState.MenuVisibility
        InfoPaneVisible = [bool]$script:AppState.InfoPaneVisible
    }

    $json = ConvertTo-Json -InputObject $snapshot -Depth 10
    Write-TextFile -Path $path -Value $json
}

function Test-PersistedSectionStateKeyValid {
    param(
        [Parameter(Mandatory)]
        [string]$Key
    )

    $parts = $Key.Split('|')
    if ($parts.Count -lt 3) {
        return $true
    }

    $path = $parts[1]
    if ([string]::IsNullOrWhiteSpace($path)) {
        return $true
    }

    return (Test-Path -LiteralPath $path)
}

function Initialize-AppState {
    $savedState = Get-SavedAppStateData
    $persistedSectionStates = @{}
    $menuVisibility = @{}
    if ($savedState.ContainsKey('SectionStates') -and $savedState.SectionStates -is [System.Collections.IDictionary]) {
        foreach ($key in $savedState.SectionStates.Keys) {
            if (Test-PersistedSectionStateKeyValid -Key ([string]$key)) {
                $persistedSectionStates[$key] = ConvertTo-HashtableRecursive -InputObject $savedState.SectionStates[$key]
            }
        }
    }
    if ($savedState.ContainsKey('MenuVisibility') -and $savedState.MenuVisibility -is [System.Collections.IDictionary]) {
        foreach ($key in $savedState.MenuVisibility.Keys) {
            $menuVisibility[[string]$key] = [bool]$savedState.MenuVisibility[$key]
        }
    }
    $infoPaneVisible = $false
    if ($savedState.ContainsKey('InfoPaneVisible')) {
        $infoPaneVisible = [bool]$savedState.InfoPaneVisible
    }

    $script:AppState = @{
        Running = $true
        MenuStack = New-Object System.Collections.Generic.List[object]
        Modules = @{}
        CurrentModuleId = $null
        CurrentProjectPath = $null
        CopiedItem = $null
        WindowHandle = [IntPtr]::Zero
        KioskModeEnabled = $false
        KioskApplied = $false
        KioskOriginalTaskbarAutoHideKnown = $false
        KioskOriginalTaskbarAutoHide = $false
        KioskBlankScreenProcesses = @{}
        PersistedSectionStates = $persistedSectionStates
        MenuVisibility = $menuVisibility
        HeaderTopPadding = 1
        HeaderBottomPadding = 0
        GlobalMenuTopPadding = 0
        GlobalCursorRowOffset = 0
        BlinkFrames = @(
            [string][char]0x2588
            [string][char]0x2593
            [string][char]0x2592
            [string][char]0x2591
            ' '
        )
        BlinkFrameIndex = 0
        BlinkDirection = 1
        BlinkIntervalMs = 90
        LastBlinkUpdate = Get-Date
        BoardAnimationConnectionIntervalMs = 5000
        BoardFlickerStepIntervalsMs = @(70, 110, 80, 140, 90)
        BoardLastConnectionChange = Get-Date
        BoardDisabledConnectionIndices = @()
        BoardLastChangedConnectionIndex = -1
        BoardFlickerConnectionIndex = -1
        BoardFlickerTargetDisabled = $false
        BoardFlickerStepIndex = -1
        BoardNextFlickerAt = Get-Date
        HeaderStatusActiveValue = 'ACTIVE'
        HeaderStatusInactiveValue = 'DESELECTED'
        HeaderStatusWidth = 10
        HeaderTimeWidth = 8
        HeaderClipWidth = 5
        LastKnownFocusState = $true
        LastFocusPoll = Get-Date
        FocusPollIntervalMs = 120
        LastKnownHeaderTime = ''
        LastKnownHeaderClip = 'EMPTY'
        LastHeaderTimePoll = Get-Date
        HeaderTimePollIntervalMs = 250
        Notification = $null
        NotificationDurationMs = 5000
        NotificationDirty = $false
        InfoPaneVisible = $infoPaneVisible
    }
}

function Get-MenuVisibilitySettings {
    if (-not $script:AppState.ContainsKey('MenuVisibility') -or $null -eq $script:AppState.MenuVisibility) {
        $script:AppState.MenuVisibility = @{}
    }

    return $script:AppState.MenuVisibility
}

function Test-MenuVisibilityEnabled {
    param(
        [Parameter(Mandatory)]
        [string]$Key
    )

    $settings = Get-MenuVisibilitySettings
    if (-not $settings.ContainsKey($Key)) {
        return $true
    }

    return [bool]$settings[$Key]
}

function Add-MenuVisibilityDefault {
    param(
        [Parameter(Mandatory)]
        [string]$Key,

        [bool]$Enabled = $true
    )

    $settings = Get-MenuVisibilitySettings
    if ($settings.ContainsKey($Key)) {
        return $false
    }

    $settings[$Key] = $Enabled
    return $true
}

function Sync-MenuVisibilityDefaults {
    $changed = $false

    $changed = (Add-MenuVisibilityDefault -Key 'main.directories' -Enabled $true) -or $changed
    $changed = (Add-MenuVisibilityDefault -Key 'main.project-types' -Enabled $true) -or $changed

    foreach ($module in (Get-RegisteredModules)) {
        $key = "project-types.$($module.Id)"
        $changed = (Add-MenuVisibilityDefault -Key $key -Enabled $true) -or $changed
    }

    if ($changed) {
        Save-AppStateSnapshot
    }
}

function Set-MenuVisibilityEnabled {
    param(
        [Parameter(Mandatory)]
        [string]$Key,

        [Parameter(Mandatory)]
        [bool]$Enabled
    )

    $settings = Get-MenuVisibilitySettings
    $settings[$Key] = $Enabled
    Save-AppStateSnapshot
}

function Push-Menu {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Menu
    )

    $state = [pscustomobject]@{
        Menu = $Menu
        Index = 0
        ScrollOffset = 0
    }

    Initialize-MenuSectionState -Menu $Menu
    $null = $script:AppState.MenuStack.Add($state)
}

function Pop-Menu {
    if ($script:AppState.MenuStack.Count -gt 1) {
        $script:AppState.MenuStack.RemoveAt($script:AppState.MenuStack.Count - 1)
    }
}

function Get-CurrentMenu {
    if ($script:AppState.MenuStack.Count -eq 0) {
        return $null
    }

    return $script:AppState.MenuStack[$script:AppState.MenuStack.Count - 1]
}
