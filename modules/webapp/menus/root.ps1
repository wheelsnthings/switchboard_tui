function New-WebAppRootMenu {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Module
    )

    $items = @(
        (New-SectionHeader -Label 'Module Actions')
        (New-MenuItem -Label 'Launch Web App' -SubMenu (New-WebAppLauncherMenu -Module $Module) -Metadata @{ InfoText = 'Opens a manually maintained list of local web apps and starts the selected app with its configured launch command.' })
        (New-MenuItem -Label 'Create New Project' -ActionId 'project.create' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Creates a new web app project inside the managed webapp projects folder using the webapp blueprint.' })
        (New-MenuItem -Label 'Dependencies' -ActionId 'settings.open-dependencies' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Opens dependency checks for web app tooling.' })
        (New-MenuItem -Label 'Module Settings' -ActionId 'settings.open-module-settings' -ActionContext @{ ModuleId = $Module.Id } -Metadata @{ InfoText = 'Opens shared web app module settings that affect defaults across web app projects.' })
        (New-MenuItem -Label 'Open Projects Root' -ActionId 'project.reveal-in-explorer' -ActionContext @{ Path = $Module.ProjectsRoot } -Metadata @{ InfoText = 'Opens the managed webapp projects root in Windows Explorer.' })
        (New-SeparatorItem)
        (New-SectionHeader -Label 'Projects')
    )

    $projects = @(Get-ModuleProjects -ModuleId $Module.Id)
    foreach ($project in $projects) {
        $projectInfo = if ($project.Source -eq 'indexed') {
            ("Opens the project menu for {0}. This project is indexed from an external or imported location." -f $project.Name)
        }
        else {
            ("Opens the project menu for {0}." -f $project.Name)
        }

        $items += New-MenuItem -Label $project.Name -SubMenu (New-ProjectMenu -ModuleId $Module.Id -ProjectPath $project.FullName) -Metadata @{ InfoText = $projectInfo }
    }

    if ($projects.Count -eq 0) {
        $items += New-MenuItem -Label '(No Projects Yet)' -ItemType 'separator'
    }

    return @{
        Title = 'Web App Projects'
        Items = $items
        Path = $Module.ProjectsRoot
        MenuType = 'WebAppRootMenu'
    }
}

function New-WebAppLauncherMenu {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Module
    )

    $items = @(
        (New-SectionHeader -Label 'Launchers')
    )

    $launchers = @(Get-WebAppLauncherEntries)
    foreach ($launcher in $launchers) {
        $label = [string]$launcher.label
        if ([string]::IsNullOrWhiteSpace($label)) {
            $label = [string]$launcher.id
        }

        $info = [string]$launcher.description
        if ([string]::IsNullOrWhiteSpace($info)) {
            $info = ("Starts {0} with its configured command and opens its URL." -f $label)
        }

        $items += New-MenuItem -Label $label -ActionId 'webapp.launch' -ActionContext @{ LauncherId = [string]$launcher.id } -Metadata @{ InfoText = $info }
    }

    if ($launchers.Count -eq 0) {
        $items += New-MenuItem -Label '(No Web Apps Configured)' -ItemType 'separator'
    }

    $items += New-SeparatorItem
    $items += New-SectionHeader -Label 'Settings'
    $items += New-MenuItem -Label 'Open Launcher List JSON' -ActionId 'browser.open-file-menu' -ActionContext @{ Path = (Get-WebAppLaunchersPath) } -Metadata @{ InfoText = 'Opens the manual web app launcher registry. Add entries here when an app needs a custom launch command.' }

    return @{
        Title = 'Launch Web App'
        Items = $items
        Path = (Get-WebAppLaunchersPath)
        MenuType = 'WebAppLauncherMenu'
    }
}

function Get-WebAppLaunchersPath {
    return (Join-Path (Get-DataRoot) 'webapp-launchers.json')
}

function Get-WebAppLauncherEntries {
    $path = Get-WebAppLaunchersPath
    Ensure-FileExists -Path $path -DefaultContent "[]"

    $raw = Get-Content -LiteralPath $path -Raw
    if ([string]::IsNullOrWhiteSpace($raw)) {
        return @()
    }

    try {
        $parsed = $raw | ConvertFrom-Json
    }
    catch {
        Write-TuiLog -Message ("Invalid webapp-launchers.json. Falling back to an empty launcher list.`n`n{0}" -f $_.Exception.Message)
        return @()
    }

    if ($parsed -is [System.Array]) {
        return @($parsed)
    }

    if ($null -eq $parsed) {
        return @()
    }

    return @($parsed)
}
