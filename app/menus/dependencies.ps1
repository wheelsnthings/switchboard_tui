function New-DependenciesMenuDefinition {
    $items = @(
        (New-SectionHeader -Label 'Dependencies')
    )

    foreach ($status in (Get-AllDependencyStatuses)) {
        $indicator = Get-DependencyIndicator -Found ([bool]$status.Found)
        $summary = Format-DependencySummary -Status $status
        $items += New-MenuItem -Label ("{0} {1}: {2}" -f $indicator, $status.Label, $summary) -ActionId 'settings.open-dependency-details' -ActionContext @{ DependencyId = [string]$status.Id }
    }

    return @{
        Title = 'Dependencies'
        Items = $items
        MenuType = 'DependenciesMenu'
    }
}
