function Invoke-SettingsOpenGlobal {
    param($Context)

    $settingsPath = Get-GlobalSettingsPath
    Ensure-JsonFileFromTemplate -Path $settingsPath -Fallback "{}"
    Invoke-ActionById -Id 'files.open-in-tui' -Context @{ Path = $settingsPath }
}
