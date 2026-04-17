function Get-GeneralSettingsMenuPath {
    return Join-Path (Get-ModuleInfo -ModuleId 'general').MenusRoot 'settings.ps1'
}

function Open-GeneralModuleSettingsMenu {
    . (Get-GeneralSettingsMenuPath)
    Open-Menu -Menu (New-GeneralModuleSettingsMenuDefinition)
}

function Replace-WithGeneralModuleSettingsMenu {
    . (Get-GeneralSettingsMenuPath)
    Replace-CurrentMenu -Menu (New-GeneralModuleSettingsMenuDefinition)
}

function Open-GeneralProjectSettingsMenu {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    . (Get-GeneralSettingsMenuPath)
    Open-Menu -Menu (New-GeneralProjectSettingsMenuDefinition -ProjectPath $ProjectPath)
}

function Replace-WithGeneralProjectSettingsMenu {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    . (Get-GeneralSettingsMenuPath)
    Replace-CurrentMenu -Menu (New-GeneralProjectSettingsMenuDefinition -ProjectPath $ProjectPath)
}

function Replace-WithGeneralProjectMenuPreservingSelection {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    $currentMenuState = Get-CurrentMenu
    $selectedIndex = 0
    $scrollOffset = 0

    if ($null -ne $currentMenuState) {
        $selectedIndex = [int]$currentMenuState.Index
        $scrollOffset = [int]$currentMenuState.ScrollOffset
    }

    . (Join-Path (Get-ModuleInfo -ModuleId 'general').MenusRoot 'project.ps1')
    Replace-CurrentMenu -Menu (New-GeneralProjectMenu -Module (Get-ModuleInfo -ModuleId 'general') -ProjectPath $ProjectPath)

    $updatedMenuState = Get-CurrentMenu
    if ($null -eq $updatedMenuState) {
        return
    }

    $visibleIndices = Get-VisibleMenuIndices -Menu $updatedMenuState.Menu
    if ($visibleIndices.Count -eq 0) {
        $updatedMenuState.Index = 0
        $updatedMenuState.ScrollOffset = 0
        return
    }

    $selectableVisibleIndices = Get-SelectableVisibleIndices -Menu $updatedMenuState.Menu
    if ($selectableVisibleIndices.Count -eq 0) {
        $updatedMenuState.Index = 0
        $updatedMenuState.ScrollOffset = 0
        return
    }

    if ($selectedIndex -gt ($visibleIndices.Count - 1)) {
        $selectedIndex = $visibleIndices.Count - 1
    }

    if (-not ($selectableVisibleIndices -contains $selectedIndex)) {
        $selectedIndex = [int]$selectableVisibleIndices[0]
    }

    $updatedMenuState.Index = $selectedIndex
    $updatedMenuState.ScrollOffset = [Math]::Max(0, [Math]::Min($scrollOffset, $selectedIndex))
}

function Invoke-GeneralModuleSettings {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-menu-actions.ps1')
    Open-GeneralModuleSettingsMenu
}

function Invoke-GeneralSetModuleAiTool {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-menu-actions.ps1')

    $settings = Get-GeneralModuleSettingsData
    $result = Read-GeneralStringSetting -Title 'General Work Module Settings' -Prompt 'AI tool for Run AI (e.g. codex, claude, gemini)' -CurrentValue ([string]$settings.aiTool)
    if ($result.Cancelled) { return }

    $settings.aiTool = [string]$result.Value
    Save-GeneralModuleSettingsData -Settings $settings
    Replace-WithGeneralModuleSettingsMenu
}

function Invoke-GeneralOpenModuleSettingsJson {
    param($Context)

    $settingsPath = Initialize-ModuleSettingsFile -ModuleId 'general'
    Invoke-ActionById -Id 'files.open-in-tui' -Context @{ Path = $settingsPath }
}

function Invoke-GeneralOpenProjectSettingsJson {
    param($Context)

    $projectPath = $Context.ProjectPath
    $settingsPath = Initialize-ProjectSettingsFile -ModuleId 'general' -ProjectPath $projectPath
    Invoke-ActionById -Id 'files.open-in-tui' -Context @{ Path = $settingsPath }
}

function Invoke-GeneralSetBasicMode {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-menu-actions.ps1')
    $projectPath = $Context.ProjectPath
    Invoke-GeneralApplyMode -ProjectPath $projectPath -TargetMode 'basic'
    Replace-WithGeneralProjectMenuPreservingSelection -ProjectPath $projectPath
}

function Invoke-GeneralSetOrchestratorMode {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-menu-actions.ps1')
    $projectPath = $Context.ProjectPath
    Invoke-GeneralApplyMode -ProjectPath $projectPath -TargetMode 'orchestrator'
    Replace-WithGeneralProjectMenuPreservingSelection -ProjectPath $projectPath
}

function Invoke-GeneralApplyMode {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath,

        [Parameter(Mandatory)]
        [string]$TargetMode
    )

    $settings = Get-GeneralProjectSettingsData -ProjectPath $ProjectPath
    $currentMode = [string]$settings.mode
    if ([string]::IsNullOrWhiteSpace($currentMode)) { $currentMode = 'basic' }

    if ($currentMode -eq $TargetMode) {
        $projectName = Split-Path -Path $ProjectPath -Leaf
        Set-TuiNotification -Message ("Already in $TargetMode mode: $projectName") -DurationMs 2000
        return
    }

    $blueprintRoot = (Get-ModuleInfo -ModuleId 'general').BlueprintRoot
    if ($TargetMode -eq 'orchestrator') {
        $agentsMdTemplatePath = Join-Path $blueprintRoot 'agents-orchestrator.md'
    }
    else {
        $agentsMdTemplatePath = Join-Path $blueprintRoot 'AGENTS.md'
    }

    if (-not (Test-Path -LiteralPath $agentsMdTemplatePath -PathType Leaf)) {
        Show-Message -Message ("AGENTS.md template not found for mode: {0}`n`nExpected at: {1}" -f $TargetMode, $agentsMdTemplatePath)
        return
    }

    $agentsMdPath = Join-Path $ProjectPath 'AGENTS.md'
    $newContent = Get-Content -LiteralPath $agentsMdTemplatePath -Raw
    Write-TextFile -Path $agentsMdPath -Value $newContent

    if ($TargetMode -eq 'orchestrator') {
        $orchestratorDest = Join-Path $ProjectPath 'orchestrator'
        $orchestratorSource = Join-Path $blueprintRoot 'orchestrator'
        if (-not (Test-Path -LiteralPath $orchestratorDest -PathType Container)) {
            if (Test-Path -LiteralPath $orchestratorSource -PathType Container) {
                Copy-DirectoryContents -Source $orchestratorSource -Destination $orchestratorDest
            }
            else {
                Show-Message -Message ("Orchestrator files could not be found in the blueprint.`n`nExpected at: {0}`n`nAGENTS.md has been updated but orchestrator files were not copied." -f $orchestratorSource)
            }
        }
    }

    $settings.mode = $TargetMode
    Save-GeneralProjectSettingsData -ProjectPath $ProjectPath -Settings $settings

    $projectName = Split-Path -Path $ProjectPath -Leaf
    Set-TuiNotification -Message ("Switched to $TargetMode mode: $projectName") -DurationMs 3000
}

function Invoke-GeneralSwitchMode {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'general').ActionsRoot 'settings-menu-actions.ps1')

    $projectPath = $Context.ProjectPath
    $settings = Get-GeneralProjectSettingsData -ProjectPath $projectPath
    $currentMode = [string]$settings.mode
    if ([string]::IsNullOrWhiteSpace($currentMode)) { $currentMode = 'basic' }
    $targetMode = if ($currentMode -eq 'basic') { 'orchestrator' } else { 'basic' }

    $projectName = Split-Path -Path $projectPath -Leaf
    $confirmed = (Prompt-ForInput -Title 'Switch Mode' -Prompt ("Switch {0} from {1} to {2}?`nType yes to confirm or leave blank to cancel." -f $projectName, $currentMode, $targetMode)).Trim()
    if ($confirmed -ne 'yes') { return }

    Invoke-GeneralApplyMode -ProjectPath $projectPath -TargetMode $targetMode
    Replace-WithGeneralProjectSettingsMenu -ProjectPath $projectPath
}
