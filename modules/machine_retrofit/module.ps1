param()

$moduleRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

return @{
    Id = 'machine_retrofit'
    Name = 'Machine Retrofit'
    ActionsEntryPath = (Join-Path $moduleRoot 'actions\register.ps1')
    MenusRoot = (Join-Path $moduleRoot 'menus')
    SchemaRoot = (Join-Path $moduleRoot 'schema')
    ProjectsRoot = (Join-Path (Get-ProjectsRoot) 'machine_retrofit')
    BlueprintPath = (Join-Path $moduleRoot 'blueprint')
    BlueprintRoot = (Join-Path $moduleRoot 'blueprint')
    ModuleSettingsSchema = (Join-Path $moduleRoot 'schema\module-settings.json')
    ProjectSettingsSchema = (Join-Path $moduleRoot 'schema\project-settings.json')
    CreateProjectActionId = 'machine_retrofit.create-project'
    ModuleSettingsActionId = 'machine_retrofit.module-settings'
    RootMenuFactory = $null
    ProjectMenuFactory = {
        param($module, $projectPath)
        . (Join-Path $module.MenusRoot 'project.ps1')
        New-MachineRetrofitProjectMenu -Module $module -ProjectPath $projectPath
    }
    ProjectActions = @(
        @{ Label = 'Run AI'; ActionId = 'machine_retrofit.run-ai' }
        @{ Label = 'Project Settings'; ActionId = 'machine_retrofit.project-settings' }
    )
}
