param()

$moduleRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$workspaceRoot = Get-ModuleWorkspaceRoot -ModuleId 'remarkable_sync'

return @{
    Id = 'remarkable_sync'
    Name = 'reMarkable Sync'
    ActionsEntryPath = (Join-Path $moduleRoot 'actions\register.ps1')
    MenusRoot = (Join-Path $moduleRoot 'menus')
    SchemaRoot = (Join-Path $moduleRoot 'schema')
    ProjectsRoot = $workspaceRoot
    BlueprintPath = (Join-Path $moduleRoot 'blueprint')
    BlueprintRoot = (Join-Path $moduleRoot 'blueprint')
    WorkspaceRoot = $workspaceRoot
    WorkspaceTemplateRoot = (Join-Path $moduleRoot 'workspace')
    ModuleSettingsSchema = (Join-Path $moduleRoot 'schema\module-settings.json')
    ProjectSettingsSchema = (Join-Path $moduleRoot 'schema\project-settings.json')
    CreateProjectActionId = $null
    ModuleSettingsActionId = $null
    RootMenuFactory = {
        param($module)
        . (Join-Path $module.MenusRoot 'root.ps1')
        New-RemarkableSyncRootMenu -Module $module
    }
    ProjectMenuFactory = $null
    ProjectActions = @()
}
