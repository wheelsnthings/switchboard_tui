function Register-ModuleActionsForCurrentModule {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Module
    )

    . (Join-Path $Module.ActionsRoot 'settings-helpers.ps1')
    . (Join-Path $Module.ActionsRoot 'settings-menu-actions.ps1')
    . (Join-Path $Module.ActionsRoot 'dev.ps1')
    . (Join-Path $Module.ActionsRoot 'test.ps1')
    . (Join-Path $Module.ActionsRoot 'run-server.ps1')
    . (Join-Path $Module.ActionsRoot 'launch.ps1')
    . (Join-Path $Module.ActionsRoot 'run-ai.ps1')
    . (Join-Path $Module.ActionsRoot 'project-settings.ps1')
    . (Join-Path $Module.ActionsRoot 'create-project.ps1')

    Register-ModuleAction -ModuleId $Module.Id -Id 'webapp.run-ai'                           -Handler ${function:Invoke-WebAppRunAi}
    Register-ModuleAction -ModuleId $Module.Id -Id 'webapp.set-basic-mode'                   -Handler ${function:Invoke-WebAppSetBasicMode}
    Register-ModuleAction -ModuleId $Module.Id -Id 'webapp.set-orchestrator-mode'            -Handler ${function:Invoke-WebAppSetOrchestratorMode}
    Register-ModuleAction -ModuleId $Module.Id -Id 'webapp.dev'                              -Handler ${function:Invoke-WebAppDev}
    Register-ModuleAction -ModuleId $Module.Id -Id 'webapp.test'                             -Handler ${function:Invoke-WebAppTest}
    Register-ModuleAction -ModuleId $Module.Id -Id 'webapp.run-server'                       -Handler ${function:Invoke-WebAppRunServer}
    Register-ModuleAction -ModuleId $Module.Id -Id 'webapp.launch'                           -Handler ${function:Invoke-WebAppLaunch}
    Register-ModuleAction -ModuleId $Module.Id -Id 'webapp.project-settings'                 -Handler ${function:Invoke-WebAppProjectSettings}
    Register-ModuleAction -ModuleId $Module.Id -Id 'webapp.create-project'                   -Handler ${function:Invoke-WebAppCreateProject}
    Register-ModuleAction -ModuleId $Module.Id -Id 'webapp.module-settings'                  -Handler ${function:Invoke-WebAppModuleSettings}
    Register-ModuleAction -ModuleId $Module.Id -Id 'webapp.module-settings.set-ai-tool'      -Handler ${function:Invoke-WebAppSetModuleAiTool}
    Register-ModuleAction -ModuleId $Module.Id -Id 'webapp.module-settings.set-package-manager' -Handler ${function:Invoke-WebAppSetModulePackageManager}
    Register-ModuleAction -ModuleId $Module.Id -Id 'webapp.module-settings.set-dev-command'  -Handler ${function:Invoke-WebAppSetModuleDevCommand}
    Register-ModuleAction -ModuleId $Module.Id -Id 'webapp.module-settings.open-json'        -Handler ${function:Invoke-WebAppOpenModuleSettingsJson}
    Register-ModuleAction -ModuleId $Module.Id -Id 'webapp.project-settings.set-dev-command'   -Handler ${function:Invoke-WebAppSetProjectDevCommand}
    Register-ModuleAction -ModuleId $Module.Id -Id 'webapp.project-settings.set-test-command'  -Handler ${function:Invoke-WebAppSetProjectTestCommand}
    Register-ModuleAction -ModuleId $Module.Id -Id 'webapp.project-settings.set-build-command' -Handler ${function:Invoke-WebAppSetProjectBuildCommand}
    Register-ModuleAction -ModuleId $Module.Id -Id 'webapp.project-settings.open-json'        -Handler ${function:Invoke-WebAppOpenProjectSettingsJson}
    Register-ModuleAction -ModuleId $Module.Id -Id 'webapp.project-settings.switch-mode'      -Handler ${function:Invoke-WebAppSwitchMode}
}
