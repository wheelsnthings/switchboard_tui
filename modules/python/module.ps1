param()

$moduleRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

return @{
    Id = 'python'
    Name = 'Python'
    ActionsEntryPath = (Join-Path $moduleRoot 'actions\register.ps1')
    MenusRoot = (Join-Path $moduleRoot 'menus')
    SchemaRoot = (Join-Path $moduleRoot 'schema')
    ProjectsRoot = (Join-Path (Get-ProjectsRoot) 'python')
    BlueprintPath = (Join-Path $moduleRoot 'blueprint')
    ModuleSettingsSchema = (Join-Path $moduleRoot 'schema\module-settings.json')
    ProjectSettingsSchema = (Join-Path $moduleRoot 'schema\project-settings.json')
    CreateProjectActionId = 'python.create-project'
    RootMenuFactory = $null
    ProjectActions = @(
        @{ Label = 'Run Python Workflow'; ActionId = 'python.run' }
        @{ Label = 'Run Tests'; ActionId = 'python.test' }
        @{ Label = 'Project Settings'; ActionId = 'python.project-settings' }
    )
}
