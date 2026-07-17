function Invoke-PriorityWorkspaceExportDelegation {
    param($Context)

    . (Join-Path (Get-ModuleInfo -ModuleId 'priority_workspace').ActionsRoot 'helpers.ps1')

    Ensure-PriorityWorkspaceCoreFiles
    $prioritiesPath = Get-PriorityWorkspacePath -RelativePath '02_priorities\priorities.json'
    $exportJsonPath = Get-PriorityWorkspacePath -RelativePath '03_exports\delegation-app-ready.json'
    $exportMdPath = Get-PriorityWorkspacePath -RelativePath '03_exports\delegation-app-ready.md'

    $raw = Get-Content -LiteralPath $prioritiesPath -Raw
    if ([string]::IsNullOrWhiteSpace($raw)) {
        $items = @()
    }
    else {
        try {
            $parsed = $raw | ConvertFrom-Json
            $items = @($parsed)
        }
        catch {
            Show-Message -Message ("Could not read priorities JSON.`n`nPath: {0}`nError: {1}" -f $prioritiesPath, $_.Exception.Message)
            return
        }
    }
    $readyItems = @($items | Where-Object {
        $status = [string]$_.status
        $status -eq 'ready_to_delegate' -or $status -eq 'open'
    })

    Write-JsonFile -Path $exportJsonPath -InputObject $readyItems

    $lines = New-Object System.Collections.Generic.List[string]
    $lines.Add('# Delegation App Ready')
    $lines.Add("")
    $lines.Add("Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm')")
    $lines.Add("")
    if ($readyItems.Count -eq 0) {
        $lines.Add("No open or ready_to_delegate priorities were found.")
    }
    else {
        foreach ($item in $readyItems) {
            $title = [string]$item.title
            if ([string]::IsNullOrWhiteSpace($title)) { $title = '(untitled task)' }
            $owner = [string]$item.owner
            $priority = [string]$item.priority
            $due = [string]$item.due
            $notes = [string]$item.notes

            $lines.Add("## $title")
            $lines.Add("")
            $lines.Add("- Owner: $(if ([string]::IsNullOrWhiteSpace($owner)) { 'Unassigned' } else { $owner })")
            $lines.Add("- Priority: $(if ([string]::IsNullOrWhiteSpace($priority)) { 'normal' } else { $priority })")
            $lines.Add("- Due: $(if ([string]::IsNullOrWhiteSpace($due)) { 'Not set' } else { $due })")
            if (-not [string]::IsNullOrWhiteSpace($notes)) {
                $lines.Add("- Notes: $notes")
            }
            $lines.Add("")
        }
    }

    Write-TextFile -Path $exportMdPath -Value ($lines -join [Environment]::NewLine)
    Set-TuiNotification -Message ("Exported {0} delegation item(s)" -f $readyItems.Count) -DurationMs 3000
    Open-Menu -Menu (New-DirectoryBrowserMenu -Path (Split-Path -Parent $exportMdPath))
}
