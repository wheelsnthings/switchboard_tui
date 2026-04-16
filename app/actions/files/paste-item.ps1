function Invoke-FilesPasteItem {
    param($Context)

    if ($null -eq $script:AppState.CopiedItem) {
        Show-Message -Message 'Clipboard is empty.'
        return
    }

    $sourcePath = $script:AppState.CopiedItem.Path
    $sourceIsDirectory = [bool]$script:AppState.CopiedItem.IsDirectory
    if (-not (Test-Path -LiteralPath $sourcePath)) {
        Show-Message -Message 'The copied file or folder could not be found.'
        return
    }

    $operation = 'copy'
    if ($Context.ContainsKey('Operation') -and -not [string]::IsNullOrWhiteSpace([string]$Context.Operation)) {
        $operation = ([string]$Context.Operation).ToLowerInvariant()
    }

    if ($operation -notin @('copy', 'move')) {
        Show-Message -Message 'Unknown placement operation.'
        return
    }

    $namingMode = 'rename'
    if ($Context.ContainsKey('NamingMode') -and -not [string]::IsNullOrWhiteSpace([string]$Context.NamingMode)) {
        $namingMode = ([string]$Context.NamingMode).ToLowerInvariant()
    }

    if ($namingMode -notin @('exact', 'rename')) {
        Show-Message -Message 'Unknown placement naming mode.'
        return
    }

    $name = [string]$script:AppState.CopiedItem.Name
    if ($namingMode -eq 'rename') {
        $verb = if ($operation -eq 'move') { 'Move' } else { 'Copy' }
        $prompt = if ($sourceIsDirectory) { 'Enter the new folder name' } else { 'Enter the new file name' }
        $title = if ($sourceIsDirectory) { "$verb Staged Folder" } else { "$verb Staged File" }
        $name = (Prompt-ForInput -Title $title -Prompt $prompt).Trim()
        if ([string]::IsNullOrWhiteSpace($name)) {
            return
        }
    }

    if (-not (Test-ValidPathLeafName -Name $name)) {
        Show-Message -Message 'That name is invalid. Avoid reserved device names, separators, traversal, and invalid filename characters.'
        return
    }

    $targetPath = Join-Path -Path $Context.Path -ChildPath $name
    if (Test-Path -LiteralPath $targetPath) {
        Show-Message -Message 'An item with that name already exists.'
        return
    }

    if ($sourceIsDirectory -and (Test-PathWithinRoot -Path $targetPath -RootPath $sourcePath)) {
        $actionLabel = if ($operation -eq 'move') { 'Move' } else { 'Copy' }
        Show-Message -Message ("{0} failed: You cannot place a folder inside itself or one of its subfolders." -f $actionLabel)
        return
    }

    try {
        if ($operation -eq 'move') {
            Move-Item -LiteralPath $sourcePath -Destination $targetPath -Force
        }
        elseif ($sourceIsDirectory) {
            Copy-Item -LiteralPath $sourcePath -Destination $targetPath -Recurse -Force
        }
        else {
            Copy-Item -LiteralPath $sourcePath -Destination $targetPath -Force
        }
    }
    catch {
        $actionLabel = if ($operation -eq 'move') { 'Move' } else { 'Copy' }
        Show-Message -Message ("{0} failed: {1}" -f $actionLabel, $_.Exception.Message)
        return
    }

    if ($operation -eq 'move') {
        $script:AppState.CopiedItem = $null
    }

    Pop-Menu
    [void](Refresh-NearestMenuByType -MenuTypes @('DirectoryBrowser'))
}
