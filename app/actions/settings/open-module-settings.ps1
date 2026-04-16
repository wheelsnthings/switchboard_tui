function Invoke-SettingsOpenModule {
    param($Context)

    $moduleId = $Context.ModuleId
    if ([string]::IsNullOrWhiteSpace($moduleId)) {
        Show-Message -Message 'Module settings could not be opened because no module was provided.'
        return
    }

    $module = Get-ModuleInfo -ModuleId $moduleId
    if ($module.ContainsKey('ModuleSettingsActionId') -and -not [string]::IsNullOrWhiteSpace($module.ModuleSettingsActionId)) {
        Invoke-ActionById -Id $module.ModuleSettingsActionId -Context $Context
        return
    }

    $settingsPath = Initialize-ModuleSettingsFile -ModuleId $moduleId
    Invoke-ActionById -Id 'files.open-in-tui' -Context @{ Path = $settingsPath }
}
