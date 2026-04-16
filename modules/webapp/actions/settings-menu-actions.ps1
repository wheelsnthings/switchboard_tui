function Get-WebAppSettingsMenuPath {
    return Join-Path (Get-ModuleInfo -ModuleId 'webapp').MenusRoot 'settings.ps1'
}

function Open-WebAppModuleSettingsMenu {
    . (Get-WebAppSettingsMenuPath)
    Open-Menu -Menu (New-WebAppModuleSettingsMenuDefinition)
}

function Replace-WithWebAppModuleSettingsMenu {
    . (Get-WebAppSettingsMenuPath)
    Replace-CurrentMenu -Menu (New-WebAppModuleSettingsMenuDefinition)
}

function Open-WebAppProjectSettingsMenu {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    . (Get-WebAppSettingsMenuPath)
    Open-Menu -Menu (New-WebAppProjectSettingsMenuDefinition -ProjectPath $ProjectPath)
}

function Replace-WithWebAppProjectSettingsMenu {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    . (Get-WebAppSettingsMenuPath)
    Replace-CurrentMenu -Menu (New-WebAppProjectSettingsMenuDefinition -ProjectPath $ProjectPath)
}

function Replace-WithWebAppProjectMenuPreservingSelection {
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

    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').MenusRoot 'project.ps1')
    Replace-CurrentMenu -Menu (New-WebAppProjectMenu -Module (Get-ModuleInfo -ModuleId 'webapp') -ProjectPath $ProjectPath)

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

# --- Module settings actions ---

function Invoke-WebAppModuleSettings {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-menu-actions.ps1')
    Open-WebAppModuleSettingsMenu
}

function Invoke-WebAppSetModulePackageManager {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-menu-actions.ps1')

    $settings = Get-WebAppModuleSettingsData
    $result = Read-WebAppStringSetting -Title 'Web App Module Settings' -Prompt 'Package manager (e.g. npm, yarn, pnpm)' -CurrentValue ([string]$settings.packageManager)
    if ($result.Cancelled) { return }

    $settings.packageManager = [string]$result.Value
    Save-WebAppModuleSettingsData -Settings $settings
    Replace-WithWebAppModuleSettingsMenu
}

function Invoke-WebAppSetModuleDevCommand {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-menu-actions.ps1')

    $settings = Get-WebAppModuleSettingsData
    $result = Read-WebAppStringSetting -Title 'Web App Module Settings' -Prompt 'Default dev command (e.g. npm run dev)' -CurrentValue ([string]$settings.devCommand)
    if ($result.Cancelled) { return }

    $settings.devCommand = [string]$result.Value
    Save-WebAppModuleSettingsData -Settings $settings
    Replace-WithWebAppModuleSettingsMenu
}

function Invoke-WebAppSetModuleAiTool {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-menu-actions.ps1')

    $settings = Get-WebAppModuleSettingsData
    $result = Read-WebAppStringSetting -Title 'Web App Module Settings' -Prompt 'AI tool for Run AI (e.g. codex, claude, gemini)' -CurrentValue ([string]$settings.aiTool)
    if ($result.Cancelled) { return }

    $settings.aiTool = [string]$result.Value
    Save-WebAppModuleSettingsData -Settings $settings
    Replace-WithWebAppModuleSettingsMenu
}

function Invoke-WebAppOpenModuleSettingsJson {
    param($Context)

    $settingsPath = Initialize-ModuleSettingsFile -ModuleId 'webapp'
    Invoke-ActionById -Id 'files.open-in-tui' -Context @{ Path = $settingsPath }
}

# --- Project settings actions ---

function Invoke-WebAppSetProjectDevCommand {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-menu-actions.ps1')

    $projectPath = $Context.ProjectPath
    $settings = Get-WebAppProjectSettingsData -ProjectPath $projectPath
    $result = Read-WebAppStringSetting -Title 'Web App Project Settings' -Prompt 'Dev command override (e.g. npm run dev)' -CurrentValue ([string]$settings.devCommand)
    if ($result.Cancelled) { return }

    $settings.devCommand = [string]$result.Value
    Save-WebAppProjectSettingsData -ProjectPath $projectPath -Settings $settings
    Replace-WithWebAppProjectSettingsMenu -ProjectPath $projectPath
}

function Invoke-WebAppSetProjectTestCommand {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-menu-actions.ps1')

    $projectPath = $Context.ProjectPath
    $settings = Get-WebAppProjectSettingsData -ProjectPath $projectPath
    $result = Read-WebAppStringSetting -Title 'Web App Project Settings' -Prompt 'Test command (e.g. npm test)' -CurrentValue ([string]$settings.testCommand)
    if ($result.Cancelled) { return }

    $settings.testCommand = [string]$result.Value
    Save-WebAppProjectSettingsData -ProjectPath $projectPath -Settings $settings
    Replace-WithWebAppProjectSettingsMenu -ProjectPath $projectPath
}

function Invoke-WebAppSetProjectBuildCommand {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-menu-actions.ps1')

    $projectPath = $Context.ProjectPath
    $settings = Get-WebAppProjectSettingsData -ProjectPath $projectPath
    $result = Read-WebAppStringSetting -Title 'Web App Project Settings' -Prompt 'Build command (e.g. npm run build)' -CurrentValue ([string]$settings.buildCommand)
    if ($result.Cancelled) { return }

    $settings.buildCommand = [string]$result.Value
    Save-WebAppProjectSettingsData -ProjectPath $projectPath -Settings $settings
    Replace-WithWebAppProjectSettingsMenu -ProjectPath $projectPath
}

function Invoke-WebAppOpenProjectSettingsJson {
    param($Context)

    $projectPath  = $Context.ProjectPath
    $settingsPath = Initialize-ProjectSettingsFile -ModuleId 'webapp' -ProjectPath $projectPath
    Invoke-ActionById -Id 'files.open-in-tui' -Context @{ Path = $settingsPath }
}

function Invoke-WebAppSetBasicMode {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-menu-actions.ps1')
    $projectPath = $Context.ProjectPath
    Invoke-WebAppApplyMode -ProjectPath $projectPath -TargetMode 'basic'
    Replace-WithWebAppProjectMenuPreservingSelection -ProjectPath $projectPath
}

function Invoke-WebAppSetOrchestratorMode {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-menu-actions.ps1')
    $projectPath = $Context.ProjectPath
    Invoke-WebAppApplyMode -ProjectPath $projectPath -TargetMode 'orchestrator'
    Replace-WithWebAppProjectMenuPreservingSelection -ProjectPath $projectPath
}

function Invoke-WebAppApplyMode {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath,

        [Parameter(Mandatory)]
        [string]$TargetMode
    )

    $settings    = Get-WebAppProjectSettingsData -ProjectPath $ProjectPath
    $currentMode = [string]$settings.mode
    if ([string]::IsNullOrWhiteSpace($currentMode)) { $currentMode = 'basic' }

    if ($currentMode -eq $TargetMode) {
        $projectName = Split-Path -Path $ProjectPath -Leaf
        Set-TuiNotification -Message ("Already in $TargetMode mode: $projectName") -DurationMs 2000
        return
    }

    $blueprintRoot = (Get-ModuleInfo -ModuleId 'webapp').BlueprintRoot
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
    $newContent   = Get-Content -LiteralPath $agentsMdTemplatePath -Raw
    Write-TextFile -Path $agentsMdPath -Value $newContent

    if ($TargetMode -eq 'orchestrator') {
        $orchestratorDest   = Join-Path $ProjectPath 'orchestrator'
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
    Save-WebAppProjectSettingsData -ProjectPath $ProjectPath -Settings $settings

    $projectName = Split-Path -Path $ProjectPath -Leaf
    Set-TuiNotification -Message ("Switched to $TargetMode mode: $projectName") -DurationMs 3000
}

function Invoke-WebAppSwitchMode {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-helpers.ps1')
    . (Join-Path (Get-ModuleInfo -ModuleId 'webapp').ActionsRoot 'settings-menu-actions.ps1')

    $projectPath = $Context.ProjectPath
    $settings    = Get-WebAppProjectSettingsData -ProjectPath $projectPath
    $currentMode = [string]$settings.mode
    if ([string]::IsNullOrWhiteSpace($currentMode)) { $currentMode = 'basic' }
    $targetMode  = if ($currentMode -eq 'basic') { 'orchestrator' } else { 'basic' }

    $projectName = Split-Path -Path $projectPath -Leaf
    $confirmed   = (Prompt-ForInput -Title 'Switch Mode' -Prompt ("Switch {0} from {1} to {2}?`nType yes to confirm or leave blank to cancel." -f $projectName, $currentMode, $targetMode)).Trim()
    if ($confirmed -ne 'yes') { return }

    Invoke-WebAppApplyMode -ProjectPath $projectPath -TargetMode $targetMode
    Replace-WithWebAppProjectSettingsMenu -ProjectPath $projectPath
}
