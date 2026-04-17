function New-DependenciesMenuDefinition {
    $items = @(
        (New-SectionHeader -Label 'Dependencies')
    )

    foreach ($status in (Get-AllDependencyStatuses)) {
        $indicator = Get-DependencyIndicator -Found ([bool]$status.Found)
        $summary = Format-DependencySummary -Status $status
        $infoText = @(
            ("Dependency: {0}" -f $status.Label)
            ''
            ("Status summary: {0}" -f $summary)
            ''
            ([string]$status.UsageNote)
            ''
            'Press Enter to open the detailed dependency screen with install, refresh, and module-specific actions.'
        ) -join "`n"

        $items += New-MenuItem -Label ("{0} {1}: {2}" -f $indicator, $status.Label, $summary) -ActionId 'settings.open-dependency-details' -ActionContext @{ DependencyId = [string]$status.Id } -Metadata @{ InfoText = $infoText }
    }

    return @{
        Title = 'Dependencies'
        Items = $items
        MenuType = 'DependenciesMenu'
    }
}
