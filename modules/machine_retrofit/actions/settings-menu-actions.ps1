function Get-MachineRetrofitSettingsMenuPath {
    return Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').MenusRoot 'settings.ps1'
}

function Open-MachineRetrofitModuleSettingsMenu {
    . (Get-MachineRetrofitSettingsMenuPath)
    Open-Menu -Menu (New-MachineRetrofitModuleSettingsMenuDefinition)
}

function Replace-WithMachineRetrofitModuleSettingsMenu {
    . (Get-MachineRetrofitSettingsMenuPath)
    Replace-CurrentMenu -Menu (New-MachineRetrofitModuleSettingsMenuDefinition)
}

function Open-MachineRetrofitProjectSettingsMenu {
    param([Parameter(Mandatory)][string]$ProjectPath)
    . (Get-MachineRetrofitSettingsMenuPath)
    Open-Menu -Menu (New-MachineRetrofitProjectSettingsMenuDefinition -ProjectPath $ProjectPath)
}

function Replace-WithMachineRetrofitProjectSettingsMenu {
    param([Parameter(Mandatory)][string]$ProjectPath)
    . (Get-MachineRetrofitSettingsMenuPath)
    Replace-CurrentMenu -Menu (New-MachineRetrofitProjectSettingsMenuDefinition -ProjectPath $ProjectPath)
}

function Replace-WithMachineRetrofitProjectMenuPreservingSelection {
    param([Parameter(Mandatory)][string]$ProjectPath)

    $currentMenuState = Get-CurrentMenu
    $selectedIndex = 0
    $scrollOffset = 0
    if ($null -ne $currentMenuState) {
        $selectedIndex = [int]$currentMenuState.Index
        $scrollOffset = [int]$currentMenuState.ScrollOffset
    }

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').MenusRoot 'project.ps1')
    Replace-CurrentMenu -Menu (New-MachineRetrofitProjectMenu -Module (Get-ModuleInfo -ModuleId 'machine_retrofit') -ProjectPath $ProjectPath)

    $updatedMenuState = Get-CurrentMenu
    if ($null -eq $updatedMenuState) { return }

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

    if ($selectedIndex -gt ($visibleIndices.Count - 1)) { $selectedIndex = $visibleIndices.Count - 1 }
    if (-not ($selectableVisibleIndices -contains $selectedIndex)) { $selectedIndex = [int]$selectableVisibleIndices[0] }
    $updatedMenuState.Index = $selectedIndex
    $updatedMenuState.ScrollOffset = [Math]::Max(0, [Math]::Min($scrollOffset, $selectedIndex))
}

function Invoke-MachineRetrofitSetModuleAiTool {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')
    $settings = Get-MachineRetrofitModuleSettingsData
    $result = Read-MachineRetrofitStringSetting -Title 'Machine Retrofit Module Settings' -Prompt 'AI tool for Run AI (e.g. codex, claude, gemini)' -CurrentValue ([string]$settings.aiTool)
    if ($result.Cancelled) { return }
    $settings.aiTool = [string]$result.Value
    Save-MachineRetrofitModuleSettingsData -Settings $settings
    Replace-WithMachineRetrofitModuleSettingsMenu
}

function Invoke-MachineRetrofitOpenModuleSettingsJson {
    param($Context)
    $settingsPath = Initialize-ModuleSettingsFile -ModuleId 'machine_retrofit'
    Invoke-ActionById -Id 'files.open-in-tui' -Context @{ Path = $settingsPath }
}

function Invoke-MachineRetrofitOpenProjectSettingsJson {
    param($Context)
    $projectPath = $Context.ProjectPath
    $settingsPath = Initialize-ProjectSettingsFile -ModuleId 'machine_retrofit' -ProjectPath $projectPath
    Invoke-ActionById -Id 'files.open-in-tui' -Context @{ Path = $settingsPath }
}

function Get-MachineRetrofitModeTemplatePath {
    param([Parameter(Mandatory)][string]$Mode)

    $blueprintRoot = (Get-ModuleInfo -ModuleId 'machine_retrofit').BlueprintRoot
    if ($Mode -eq 'orchestrator') {
        return Join-Path $blueprintRoot 'agents-orchestrator.md'
    }

    return Join-Path $blueprintRoot 'AGENTS.md'
}

function Get-MachineRetrofitCustomizedAgentsMdState {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][string]$CurrentMode
    )

    $agentsMdPath = Join-Path $ProjectPath 'AGENTS.md'
    if (-not (Test-Path -LiteralPath $agentsMdPath -PathType Leaf)) {
        return [pscustomobject]@{
            Path = $agentsMdPath
            Exists = $false
            IsCustomized = $false
        }
    }

    $currentContent = Get-Content -LiteralPath $agentsMdPath -Raw
    $currentTemplatePath = Get-MachineRetrofitModeTemplatePath -Mode $CurrentMode
    if (-not (Test-Path -LiteralPath $currentTemplatePath -PathType Leaf)) {
        return [pscustomobject]@{
            Path = $agentsMdPath
            Exists = $true
            IsCustomized = $true
            Content = $currentContent
        }
    }

    $templateContent = Get-Content -LiteralPath $currentTemplatePath -Raw
    return [pscustomobject]@{
        Path = $agentsMdPath
        Exists = $true
        IsCustomized = ($currentContent -ne $templateContent)
        Content = $currentContent
    }
}

function Confirm-MachineRetrofitModeSwitch {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][string]$CurrentMode,
        [Parameter(Mandatory)][string]$TargetMode
    )

    $projectName = Split-Path -Path $ProjectPath -Leaf
    $confirmed = (Prompt-ForInput -Title 'Switch Mode' -Prompt ("Switch {0} from {1} to {2}?`nType yes to confirm or leave blank to cancel." -f $projectName, $CurrentMode, $TargetMode)).Trim()
    if ($confirmed -ne 'yes') {
        return $false
    }

    return $true
}

function Invoke-MachineRetrofitSetBasicMode {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')
    $projectPath = $Context.ProjectPath
    $settings = Get-MachineRetrofitProjectSettingsData -ProjectPath $projectPath
    $currentMode = [string]$settings.mode
    if ([string]::IsNullOrWhiteSpace($currentMode)) { $currentMode = 'basic' }
    if (-not (Confirm-MachineRetrofitModeSwitch -ProjectPath $projectPath -CurrentMode $currentMode -TargetMode 'basic')) { return }

    Invoke-MachineRetrofitApplyMode -ProjectPath $projectPath -TargetMode 'basic'
    Replace-WithMachineRetrofitProjectMenuPreservingSelection -ProjectPath $Context.ProjectPath
}

function Invoke-MachineRetrofitSetOrchestratorMode {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')
    $projectPath = $Context.ProjectPath
    $settings = Get-MachineRetrofitProjectSettingsData -ProjectPath $projectPath
    $currentMode = [string]$settings.mode
    if ([string]::IsNullOrWhiteSpace($currentMode)) { $currentMode = 'basic' }
    if (-not (Confirm-MachineRetrofitModeSwitch -ProjectPath $projectPath -CurrentMode $currentMode -TargetMode 'orchestrator')) { return }

    Invoke-MachineRetrofitApplyMode -ProjectPath $projectPath -TargetMode 'orchestrator'
    Replace-WithMachineRetrofitProjectMenuPreservingSelection -ProjectPath $Context.ProjectPath
}

function Invoke-MachineRetrofitApplyMode {
    param(
        [Parameter(Mandatory)][string]$ProjectPath,
        [Parameter(Mandatory)][string]$TargetMode
    )

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')

    $settings = Get-MachineRetrofitProjectSettingsData -ProjectPath $ProjectPath
    $currentMode = [string]$settings.mode
    if ([string]::IsNullOrWhiteSpace($currentMode)) { $currentMode = 'basic' }
    if ($currentMode -eq $TargetMode) {
        $projectName = Split-Path -Path $ProjectPath -Leaf
        Set-TuiNotification -Message ("Already in $TargetMode mode: $projectName") -DurationMs 2000
        return
    }

    $blueprintRoot = (Get-ModuleInfo -ModuleId 'machine_retrofit').BlueprintRoot
    $agentsMdTemplatePath = Get-MachineRetrofitModeTemplatePath -Mode $TargetMode
    if (-not (Test-Path -LiteralPath $agentsMdTemplatePath -PathType Leaf)) {
        Show-Message -Message ("AGENTS.md template not found for mode: {0}`n`nExpected at: {1}" -f $TargetMode, $agentsMdTemplatePath)
        return
    }

    $agentsMdPath = Join-Path $ProjectPath 'AGENTS.md'
    $agentsMdState = Get-MachineRetrofitCustomizedAgentsMdState -ProjectPath $ProjectPath -CurrentMode $currentMode
    if ($agentsMdState.Exists -and $agentsMdState.IsCustomized) {
        $backupPrompt = "AGENTS.md has project-specific edits and switching modes will replace it.`nType backup to save a copy and continue, or leave blank to cancel."
        $backupDecision = (Prompt-ForInput -Title 'Switch Mode' -Prompt $backupPrompt).Trim().ToLowerInvariant()
        if ($backupDecision -ne 'backup') {
            Set-TuiNotification -Message 'Mode switch cancelled.' -DurationMs 2000
            return
        }

        $backupPath = Join-Path $ProjectPath ("AGENTS.backup-{0}.md" -f (Get-Date -Format 'yyyyMMddHHmmss'))
        Write-TextFile -Path $backupPath -Value ([string]$agentsMdState.Content)
    }

    Write-TextFile -Path $agentsMdPath -Value (Get-Content -LiteralPath $agentsMdTemplatePath -Raw)

    if ($TargetMode -eq 'orchestrator') {
        $orchestratorDest = Join-Path $ProjectPath 'orchestrator'
        $orchestratorSource = Join-Path $blueprintRoot 'orchestrator'
        if (-not (Test-Path -LiteralPath $orchestratorDest -PathType Container) -and (Test-Path -LiteralPath $orchestratorSource -PathType Container)) {
            Copy-DirectoryContents -Source $orchestratorSource -Destination $orchestratorDest
        }
    }

    $settings.mode = $TargetMode
    Save-MachineRetrofitProjectSettingsData -ProjectPath $ProjectPath -Settings $settings
    $projectName = Split-Path -Path $ProjectPath -Leaf
    Set-TuiNotification -Message ("Switched to $TargetMode mode: $projectName") -DurationMs 3000
}

function Invoke-MachineRetrofitSwitchMode {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'machine_retrofit').ActionsRoot 'settings-helpers.ps1')
    $projectPath = $Context.ProjectPath
    $settings = Get-MachineRetrofitProjectSettingsData -ProjectPath $projectPath
    $currentMode = [string]$settings.mode
    if ([string]::IsNullOrWhiteSpace($currentMode)) { $currentMode = 'basic' }
    $targetMode = if ($currentMode -eq 'basic') { 'orchestrator' } else { 'basic' }

    if (-not (Confirm-MachineRetrofitModeSwitch -ProjectPath $projectPath -CurrentMode $currentMode -TargetMode $targetMode)) { return }

    Invoke-MachineRetrofitApplyMode -ProjectPath $projectPath -TargetMode $targetMode
    Replace-WithMachineRetrofitProjectSettingsMenu -ProjectPath $projectPath
}
