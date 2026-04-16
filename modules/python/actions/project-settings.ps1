function Invoke-PythonProjectSettings {
    param($Context)

    Invoke-ActionById -Id 'settings.open-project-settings' -Context @{ ModuleId = 'python'; ProjectPath = $Context.ProjectPath }
}
