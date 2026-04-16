function New-Esp32BoardSelectionMenuDefinition {
    param(
        [Parameter(Mandatory)]
        [string]$Scope,

        [string]$ProjectPath,

        [string]$Filter = ''
    )

    $isProject = $Scope -eq 'project'
    $currentValue = ''
    $titlePrefix = 'Module'
    $searchActionId = 'esp32.module-settings.search-default-board'
    $chooseActionId = 'esp32.module-settings.choose-default-board'
    $manualActionId = 'esp32.module-settings.manual-default-board'
    $backMenuActionId = 'esp32.module-settings'
    $clearContext = @{}

    if ($isProject) {
        $currentValue = [string](Get-Esp32ProjectSettingsData -ProjectPath $ProjectPath).board
        $titlePrefix = Split-Path -Path $ProjectPath -Leaf
        $searchActionId = 'esp32.project-settings.search-board'
        $chooseActionId = 'esp32.project-settings.choose-board'
        $manualActionId = 'esp32.project-settings.manual-board'
        $backMenuActionId = 'esp32.project-settings'
        $clearContext = @{ ProjectPath = $ProjectPath }
    }
    else {
        $currentValue = [string](Get-Esp32ModuleSettingsData).defaultBoard
    }

    $items = @(
        (New-SectionHeader -Label 'Board Search')
        (New-MenuItem -Label ("Search Filter: {0}" -f (Format-Esp32SettingValue -Value $Filter -EmptyLabel '(all installed ESP32 boards)')) -ActionId $searchActionId -ActionContext $clearContext)
        (New-MenuItem -Label ("Current Value: {0}" -f (Format-Esp32SettingValue -Value $currentValue -EmptyLabel '(not set)')) -ItemType 'separator')
        (New-MenuItem -Label 'Enter Board Id Manually' -ActionId $manualActionId -ActionContext $clearContext)
        (New-MenuItem -Label 'Clear Board Value' -ActionId $chooseActionId -ActionContext (@{ Value = '' } + $clearContext))
    )

    $pioAvailable = Test-Esp32PlatformIoCliAvailable
    $boards = @(Get-Esp32InstalledBoards -Filter $Filter)
    $items += New-SeparatorItem
    $items += New-SectionHeader -Label 'Installed Boards'

    if (-not $pioAvailable) {
        $configuredPath = [string](Get-Esp32ModuleSettingsData).platformIoExePath
        if (-not [string]::IsNullOrWhiteSpace($configuredPath)) {
            $items += New-MenuItem -Label ("(Configured PlatformIO path not found: {0})" -f $configuredPath) -ItemType 'separator'
        }
        else {
            $items += New-MenuItem -Label '(PlatformIO CLI not found. Set PlatformIO Executable in ESP32 module settings if auto-detect is wrong.)' -ItemType 'separator'
        }
    }
    elseif ($boards.Count -eq 0) {
        $items += New-MenuItem -Label '(No matching installed ESP32 boards found)' -ItemType 'separator'
        $items += New-MenuItem -Label 'Install ESP32 Platform Support' -ActionId 'esp32.install-platform-support' -ActionContext $clearContext
    }
    else {
        foreach ($board in $boards) {
            $boardId = [string]$board.id
            $boardName = [string]$board.name
            if ([string]::IsNullOrWhiteSpace($boardName)) {
                $boardName = $boardId
            }

            $items += New-MenuItem -Label ("{0} [{1}]" -f $boardName, $boardId) -ActionId $chooseActionId -ActionContext (@{ Value = $boardId } + $clearContext)
        }
    }

    $items += New-SeparatorItem
    $items += New-SectionHeader -Label 'Navigation'
    $items += New-MenuItem -Label 'Back To Settings' -ActionId $backMenuActionId -ActionContext $clearContext

    return @{
        Title = ("ESP32 Board Selection: {0}" -f $titlePrefix)
        MenuKey = ("esp32-board-selection|{0}|{1}|{2}" -f $Scope, $ProjectPath, $Filter)
        Items = $items
    }
}

function New-Esp32PortSelectionMenuDefinition {
    param(
        [Parameter(Mandatory)]
        [string]$Scope,

        [string]$ProjectPath
    )

    $isProject = $Scope -eq 'project'
    $currentValue = ''
    $titlePrefix = 'Module'
    $chooseActionId = 'esp32.module-settings.choose-default-port'
    $manualActionId = 'esp32.module-settings.manual-default-port'
    $backMenuActionId = 'esp32.module-settings'
    $sharedContext = @{}

    if ($isProject) {
        $currentValue = [string](Get-Esp32ProjectSettingsData -ProjectPath $ProjectPath).port
        $titlePrefix = Split-Path -Path $ProjectPath -Leaf
        $chooseActionId = 'esp32.project-settings.choose-port'
        $manualActionId = 'esp32.project-settings.manual-port'
        $backMenuActionId = 'esp32.project-settings'
        $sharedContext = @{ ProjectPath = $ProjectPath }
    }
    else {
        $currentValue = [string](Get-Esp32ModuleSettingsData).defaultPort
    }

    $ports = @(Get-Esp32SerialPorts)

    $items = @(
        (New-SectionHeader -Label 'Port Selection')
        (New-MenuItem -Label ("Current Value: {0}" -f (Format-Esp32SettingValue -Value $currentValue -EmptyLabel '(not set)')) -ItemType 'separator')
        (New-MenuItem -Label 'Refresh Port Scan' -ActionId $backMenuActionId -ActionContext $sharedContext)
        (New-MenuItem -Label 'Enter Port Manually' -ActionId $manualActionId -ActionContext $sharedContext)
        (New-MenuItem -Label 'Clear Port Value' -ActionId $chooseActionId -ActionContext (@{ Value = '' } + $sharedContext))
    )

    $items += New-SeparatorItem
    $items += New-SectionHeader -Label 'Detected Serial Ports'

    if ($ports.Count -eq 0) {
        $items += New-MenuItem -Label '(No serial ports detected)' -ItemType 'separator'
    }
    else {
        foreach ($port in $ports) {
            $description = Format-Esp32SettingValue -Value ([string]$port.Description) -EmptyLabel '(no description)'
            $items += New-MenuItem -Label ("{0} [{1}]" -f $port.Port, $description) -ActionId $chooseActionId -ActionContext (@{ Value = [string]$port.Port } + $sharedContext)
        }
    }

    $items += New-SeparatorItem
    $items += New-SectionHeader -Label 'Navigation'
    $items += New-MenuItem -Label 'Back To Settings' -ActionId $backMenuActionId -ActionContext $sharedContext

    return @{
        Title = ("ESP32 Port Selection: {0}" -f $titlePrefix)
        MenuKey = ("esp32-port-selection|{0}|{1}" -f $Scope, $ProjectPath)
        Items = $items
    }
}
