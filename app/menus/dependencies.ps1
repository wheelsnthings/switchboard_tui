function New-DependenciesMenuDefinition {
    param(
        [string]$ModuleId
    )

    $title = 'Dependencies'
    if (-not [string]::IsNullOrWhiteSpace($ModuleId)) {
        $module = Get-ModuleInfo -ModuleId $ModuleId
        $title = ("{0} Dependencies" -f $module.Name)
    }

    $items = @()
    $statuses = @(Get-AllDependencyStatuses -ModuleId $ModuleId)
    $categoryOrder = @()
    $statusesByCategory = @{}

    foreach ($status in $statuses) {
        $definition = Get-DependencyDefinition -DependencyId ([string]$status.Id)
        $category = 'Dependencies'
        if ($null -ne $definition -and -not [string]::IsNullOrWhiteSpace([string]$definition.Category)) {
            $category = [string]$definition.Category
        }

        if (-not $statusesByCategory.ContainsKey($category)) {
            $statusesByCategory[$category] = New-Object System.Collections.Generic.List[object]
            $categoryOrder += $category
        }

        $null = $statusesByCategory[$category].Add($status)
    }

    foreach ($category in $categoryOrder) {
        if ($items.Count -gt 0) {
            $items += New-SeparatorItem
        }

        $items += New-SectionHeader -Label $category

        foreach ($status in [object[]]$statusesByCategory[$category].ToArray()) {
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

            $items += New-MenuItem -Label ("{0} {1}: {2}" -f $indicator, $status.Label, $summary) -ActionId 'settings.open-dependency-details' -ActionContext @{ DependencyId = [string]$status.Id; ModuleId = $ModuleId } -Metadata @{ InfoText = $infoText }
        }
    }

    if ($items.Count -eq 0) {
        $items = @(
            (New-SectionHeader -Label 'Dependencies')
            (New-MenuItem -Label '(No Dependencies Registered)' -ItemType 'separator')
        )
    }

    return @{
        Title = $title
        Items = $items
        MenuType = 'DependenciesMenu'
        MenuKey = ("dependencies|{0}" -f $(if ([string]::IsNullOrWhiteSpace($ModuleId)) { 'global' } else { $ModuleId }))
    }
}
