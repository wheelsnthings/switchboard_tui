param()

$moduleRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

return @{
    Id = 'esp32'
    Name = 'ESP32'
    ActionsEntryPath = (Join-Path $moduleRoot 'actions\register.ps1')
    MenusRoot = (Join-Path $moduleRoot 'menus')
    SchemaRoot = (Join-Path $moduleRoot 'schema')
    ProjectsRoot = (Join-Path (Get-ProjectsRoot) 'esp32')
    BlueprintPath = (Join-Path $moduleRoot 'blueprint')
    BlueprintRoot = (Join-Path $moduleRoot 'blueprint')
    ModuleSettingsSchema = (Join-Path $moduleRoot 'schema\module-settings.json')
    ProjectSettingsSchema = (Join-Path $moduleRoot 'schema\project-settings.json')
    CreateProjectActionId = 'esp32.create-project'
    ModuleSettingsActionId = 'esp32.module-settings'
    RootMenuFactory = {
        param($module)
        . (Join-Path $module.MenusRoot 'root.ps1')
        New-Esp32ModuleMenu -Module $module
    }
    ProjectMenuFactory = {
        param($module, $projectPath)
        . (Join-Path $module.MenusRoot 'project.ps1')
        New-Esp32ProjectMenu -Module $module -ProjectPath $projectPath
    }
    ProjectActions = @(
        @{ Label = 'Run AI'; ActionId = 'esp32.run-ai' }
        @{ Label = 'Upload via PlatformIO'; ActionId = 'esp32.upload' }
        @{ Label = 'Open Serial Monitor'; ActionId = 'esp32.serial-monitor' }
        @{ Label = 'Project Settings'; ActionId = 'esp32.project-settings' }
    )
}
