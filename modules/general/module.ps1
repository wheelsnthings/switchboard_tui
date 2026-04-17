param()

$moduleRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

return @{
    Id = 'general'
    Name = 'General Work'
    ActionsEntryPath = (Join-Path $moduleRoot 'actions\register.ps1')
    MenusRoot = (Join-Path $moduleRoot 'menus')
    SchemaRoot = (Join-Path $moduleRoot 'schema')
    ProjectsRoot = (Join-Path (Get-ProjectsRoot) 'general')
    BlueprintPath = (Join-Path $moduleRoot 'blueprint')
    BlueprintRoot = (Join-Path $moduleRoot 'blueprint')
    ModuleSettingsSchema = (Join-Path $moduleRoot 'schema\module-settings.json')
    ProjectSettingsSchema = (Join-Path $moduleRoot 'schema\project-settings.json')
    CreateProjectActionId = 'general.create-project'
    ModuleSettingsActionId = 'general.module-settings'
    RootMenuFactory = $null
    ProjectMenuFactory = {
        param($module, $projectPath)
        . (Join-Path $module.MenusRoot 'project.ps1')
        New-GeneralProjectMenu -Module $module -ProjectPath $projectPath
    }
    ProjectActions = @(
        @{ Label = 'Run AI'; ActionId = 'general.run-ai' }
        @{ Label = 'Project Settings'; ActionId = 'general.project-settings' }
    )
}
