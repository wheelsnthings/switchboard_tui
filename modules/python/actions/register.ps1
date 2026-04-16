function Register-ModuleActionsForCurrentModule {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Module
    )

    . (Join-Path $Module.ActionsRoot 'run.ps1')
    . (Join-Path $Module.ActionsRoot 'test.ps1')
    . (Join-Path $Module.ActionsRoot 'project-settings.ps1')
    . (Join-Path $Module.ActionsRoot 'create-project.ps1')

    Register-ModuleAction -ModuleId $Module.Id -Id 'python.run' -Handler ${function:Invoke-PythonRun}
    Register-ModuleAction -ModuleId $Module.Id -Id 'python.test' -Handler ${function:Invoke-PythonTest}
    Register-ModuleAction -ModuleId $Module.Id -Id 'python.project-settings' -Handler ${function:Invoke-PythonProjectSettings}
    Register-ModuleAction -ModuleId $Module.Id -Id 'python.create-project' -Handler ${function:Invoke-PythonCreateProject}
}
