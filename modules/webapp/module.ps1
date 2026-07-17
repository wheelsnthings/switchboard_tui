param()

$moduleRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

return @{
    Id = 'webapp'
    Name = 'Web App'
    ActionsEntryPath = (Join-Path $moduleRoot 'actions\register.ps1')
    MenusRoot = (Join-Path $moduleRoot 'menus')
    SchemaRoot = (Join-Path $moduleRoot 'schema')
    ProjectsRoot = (Join-Path (Get-ProjectsRoot) 'webapp')
    BlueprintPath = (Join-Path $moduleRoot 'blueprint')
    BlueprintRoot = (Join-Path $moduleRoot 'blueprint')
    ModuleSettingsSchema = (Join-Path $moduleRoot 'schema\module-settings.json')
    ProjectSettingsSchema = (Join-Path $moduleRoot 'schema\project-settings.json')
    CreateProjectActionId = 'webapp.create-project'
    ModuleSettingsActionId = 'webapp.module-settings'
    RootMenuFactory = {
        param($module)
        . (Join-Path $module.MenusRoot 'root.ps1')
        New-WebAppRootMenu -Module $module
    }
    ProjectMenuFactory = {
        param($module, $projectPath)
        . (Join-Path $module.MenusRoot 'project.ps1')
        New-WebAppProjectMenu -Module $module -ProjectPath $projectPath
    }
    ProjectActions = @()
}
