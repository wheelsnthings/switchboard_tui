$script:ActionRegistry = @{}

function Register-Action {
    param(
        [Parameter(Mandatory)]
        [string]$Id,

        [Parameter(Mandatory)]
        [scriptblock]$Handler
    )

    $script:ActionRegistry[$Id] = $Handler
}

function Invoke-ActionById {
    param(
        [Parameter(Mandatory)]
        [string]$Id,

        [hashtable]$Context = @{}
    )

    if (-not $script:ActionRegistry.ContainsKey($Id)) {
        throw "Action not registered: $Id"
    }

    & $script:ActionRegistry[$Id] $Context
}

function Register-ModuleAction {
    param(
        [Parameter(Mandatory)]
        [string]$ModuleId,

        [Parameter(Mandatory)]
        [string]$Id,

        [Parameter(Mandatory)]
        [scriptblock]$Handler
    )

    if ([string]::IsNullOrWhiteSpace($ModuleId)) {
        throw "Module action registration requires a ModuleId: $Id"
    }

    Register-Action -Id $Id -Handler $Handler
}

function Register-BuiltInActions {
    . (Join-Path $PSScriptRoot '..\actions\app\exit.ps1')
    . (Join-Path $PSScriptRoot '..\actions\app\open-switchboard-explainer.ps1')
    . (Join-Path $PSScriptRoot '..\actions\app\open-settings.ps1')
    . (Join-Path $PSScriptRoot '..\actions\browser\open-directories-menu.ps1')
    . (Join-Path $PSScriptRoot '..\actions\browser\open-directory-menu.ps1')
    . (Join-Path $PSScriptRoot '..\actions\browser\open-file-menu.ps1')
    . (Join-Path $PSScriptRoot '..\actions\directories\add-custom-directory.ps1')
    . (Join-Path $PSScriptRoot '..\actions\directories\remove-custom-directory.ps1')
    . (Join-Path $PSScriptRoot '..\actions\project\create.ps1')
    . (Join-Path $PSScriptRoot '..\actions\project\browse.ps1')
    . (Join-Path $PSScriptRoot '..\actions\project\open-terminal.ps1')
    . (Join-Path $PSScriptRoot '..\actions\project\reveal-in-explorer.ps1')
    . (Join-Path $PSScriptRoot '..\actions\settings\clear-platformio-explicit-path.ps1')
    . (Join-Path $PSScriptRoot '..\actions\settings\install-git.ps1')
    . (Join-Path $PSScriptRoot '..\actions\settings\install-micro.ps1')
    . (Join-Path $PSScriptRoot '..\actions\settings\install-platformio.ps1')
    . (Join-Path (Get-ModulesRoot) 'esp32\actions\settings-menu-actions.ps1')
    . (Join-Path $PSScriptRoot '..\actions\settings\open-dependencies.ps1')
    . (Join-Path $PSScriptRoot '..\actions\settings\open-dependency-details.ps1')
    . (Join-Path $PSScriptRoot '..\actions\settings\open-global-settings.ps1')
    . (Join-Path $PSScriptRoot '..\actions\settings\open-main-menu-visibility.ps1')
    . (Join-Path $PSScriptRoot '..\actions\settings\open-module-settings.ps1')
    . (Join-Path $PSScriptRoot '..\actions\settings\open-project-types-settings.ps1')
    . (Join-Path $PSScriptRoot '..\actions\settings\open-project-settings.ps1')
    . (Join-Path $PSScriptRoot '..\actions\settings\refresh-dependency-details.ps1')
    . (Join-Path $PSScriptRoot '..\actions\settings\set-platformio-explicit-path.ps1')
    . (Join-Path $PSScriptRoot '..\actions\settings\toggle-kiosk-mode.ps1')
    . (Join-Path $PSScriptRoot '..\actions\settings\toggle-main-menu-visibility.ps1')
    . (Join-Path $PSScriptRoot '..\actions\settings\toggle-project-type-visibility.ps1')
    . (Join-Path $PSScriptRoot '..\actions\files\open-native.ps1')
    . (Join-Path $PSScriptRoot '..\actions\files\copy-item.ps1')
    . (Join-Path $PSScriptRoot '..\actions\files\create-file.ps1')
    . (Join-Path $PSScriptRoot '..\actions\files\create-folder.ps1')
    . (Join-Path $PSScriptRoot '..\actions\files\delete-item.ps1')
    . (Join-Path $PSScriptRoot '..\actions\files\open-in-tui.ps1')
    . (Join-Path $PSScriptRoot '..\actions\files\paste-item.ps1')

    Register-Action -Id 'app.exit' -Handler ${function:Invoke-AppExit}
    Register-Action -Id 'app.open-switchboard-explainer' -Handler ${function:Invoke-AppOpenSwitchboardExplainer}
    Register-Action -Id 'app.open-settings' -Handler ${function:Invoke-AppOpenSettings}
    Register-Action -Id 'browser.open-directories-menu' -Handler ${function:Invoke-BrowserOpenDirectoriesMenu}
    Register-Action -Id 'browser.open-directory-menu' -Handler ${function:Invoke-BrowserOpenDirectoryMenu}
    Register-Action -Id 'browser.open-file-menu' -Handler ${function:Invoke-BrowserOpenFileMenu}
    Register-Action -Id 'directories.add-custom' -Handler ${function:Invoke-DirectoriesAddCustom}
    Register-Action -Id 'directories.remove-custom' -Handler ${function:Invoke-DirectoriesRemoveCustom}
    Register-Action -Id 'project.create' -Handler ${function:Invoke-ProjectCreate}
    Register-Action -Id 'project.browse' -Handler ${function:Invoke-ProjectBrowse}
    Register-Action -Id 'project.open-terminal' -Handler ${function:Invoke-ProjectOpenTerminal}
    Register-Action -Id 'project.reveal-in-explorer' -Handler ${function:Invoke-ProjectRevealInExplorer}
    Register-Action -Id 'esp32.install-platform-support' -Handler ${function:Invoke-Esp32InstallPlatformSupport}
    Register-Action -Id 'settings.clear-platformio-explicit-path' -Handler ${function:Invoke-SettingsClearPlatformIoExplicitPath}
    Register-Action -Id 'settings.install-git' -Handler ${function:Invoke-SettingsInstallGit}
    Register-Action -Id 'settings.install-micro' -Handler ${function:Invoke-SettingsInstallMicro}
    Register-Action -Id 'settings.install-platformio' -Handler ${function:Invoke-SettingsInstallPlatformIo}
    Register-Action -Id 'settings.open-dependencies' -Handler ${function:Invoke-SettingsOpenDependencies}
    Register-Action -Id 'settings.open-dependency-details' -Handler ${function:Invoke-SettingsOpenDependencyDetails}
    Register-Action -Id 'settings.open-global-settings' -Handler ${function:Invoke-SettingsOpenGlobal}
    Register-Action -Id 'settings.open-main-menu-visibility' -Handler ${function:Invoke-SettingsOpenMainMenuVisibility}
    Register-Action -Id 'settings.open-module-settings' -Handler ${function:Invoke-SettingsOpenModule}
    Register-Action -Id 'settings.open-project-types-settings' -Handler ${function:Invoke-SettingsOpenProjectTypesSettings}
    Register-Action -Id 'settings.open-project-settings' -Handler ${function:Invoke-SettingsOpenProject}
    Register-Action -Id 'settings.refresh-dependency-details' -Handler ${function:Invoke-SettingsRefreshDependencyDetails}
    Register-Action -Id 'settings.set-platformio-explicit-path' -Handler ${function:Invoke-SettingsSetPlatformIoExplicitPath}
    Register-Action -Id 'settings.toggle-kiosk-mode' -Handler ${function:Invoke-SettingsToggleKioskMode}
    Register-Action -Id 'settings.toggle-main-menu-visibility' -Handler ${function:Invoke-SettingsToggleMainMenuVisibility}
    Register-Action -Id 'settings.toggle-project-type-visibility' -Handler ${function:Invoke-SettingsToggleProjectTypeVisibility}
    Register-Action -Id 'files.open-native' -Handler ${function:Invoke-FilesOpenNative}
    Register-Action -Id 'files.open-in-tui' -Handler ${function:Invoke-FilesOpenInTui}
    Register-Action -Id 'files.copy-item' -Handler ${function:Invoke-FilesCopyItem}
    Register-Action -Id 'files.create-file' -Handler ${function:Invoke-FilesCreateFile}
    Register-Action -Id 'files.create-folder' -Handler ${function:Invoke-FilesCreateFolder}
    Register-Action -Id 'files.delete-item' -Handler ${function:Invoke-FilesDeleteItem}
    Register-Action -Id 'files.paste-item' -Handler ${function:Invoke-FilesPasteItem}
}

function Register-ModuleActions {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Module
    )

    $actionsEntryPath = $Module.ActionsEntryPath
    if ([string]::IsNullOrWhiteSpace($actionsEntryPath)) {
        return
    }

    if (-not (Test-Path -LiteralPath $actionsEntryPath -PathType Leaf)) {
        throw "Module actions entry path not found: $actionsEntryPath"
    }

    . $actionsEntryPath

    if (-not (Get-Command Register-ModuleActionsForCurrentModule -ErrorAction SilentlyContinue)) {
        throw "Module actions entry did not define Register-ModuleActionsForCurrentModule: $actionsEntryPath"
    }

    Register-ModuleActionsForCurrentModule -Module $Module

    Remove-Item -Path Function:\Register-ModuleActionsForCurrentModule -ErrorAction SilentlyContinue
}
