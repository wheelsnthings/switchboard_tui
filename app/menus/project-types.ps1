function New-ProjectTypesMenu {
    $items = @(
        (New-SectionHeader -Label 'Available Modules')
    )

    foreach ($module in (Get-RegisteredModules)) {
        $visibilityKey = "project-types.$($module.Id)"
        if (Test-MenuVisibilityEnabled -Key $visibilityKey) {
            $moduleInfoText = switch ($module.Id) {
                'esp32' { 'ESP32 firmware projects built around PlatformIO, upload workflows, serial monitoring, and firmware-specific AI assistance.' }
                'webapp' { 'Web application projects with server/dev/test workflows and optional orchestrator mode.' }
                'general' { 'General work projects for document-heavy, research, extraction, and curated-knowledge workflows.' }
                'python' { 'Python projects with run/test workflows and lightweight project settings.' }
                'maintenance_knowledge' { 'Wrapped ai_cli maintenance workspace with governed knowledge, inbox/archive zones, and index/search actions.' }
                'priority_workspace' { 'Local meeting intake and priority tracking workspace for recordings, whiteboard photos, AI extraction, and delegation exports.' }
                'meeting_archive' { 'Local production meeting archive with transcription, AI summaries, and searchable meeting browser.' }
                'remarkable_sync' { 'Local mirror for reMarkable tablet documents with pull sync, folder matching, and archived replaced exports.' }
                default { ("Projects for the {0} module." -f $module.Name) }
            }

            $items += New-MenuItem -Label $module.Name -SubMenu (New-ModuleMenu -ModuleId $module.Id) -Metadata @{ InfoText = $moduleInfoText }
        }
    }

    $items += New-SeparatorItem
    $items += New-SectionHeader -Label 'Settings'
    $items += New-MenuItem -Label 'Project Types Settings' -ActionId 'settings.open-project-types-settings' -Metadata @{ InfoText = 'Opens visibility settings for the project-type list so you can hide or show modules on this screen.' }

    return @{
        Title = 'Project Types'
        Items = $items
        MenuType = 'ProjectTypesMenu'
    }
}
