function Invoke-DirectoriesAddCustom {
    param($Context)

    $path = (Prompt-ForInput -Title 'Add Directory' -Prompt 'Enter the directory path').Trim()
    if ([string]::IsNullOrWhiteSpace($path)) {
        Show-Message -Message 'Add directory cancelled.'
        return
    }

    if (-not (Test-Path -LiteralPath $path -PathType Container)) {
        Show-Message -Message "Directory not found: $path"
        return
    }

    $normalizedPath = Normalize-DirectoryPath -Path $path

    $label = (Prompt-ForInput -Title 'Add Directory' -Prompt 'Enter a label (leave blank to auto-name)').Trim()
    if ([string]::IsNullOrWhiteSpace($label)) {
        $label = Split-Path -Path $path -Leaf
        if ([string]::IsNullOrWhiteSpace($label)) {
            $label = $path
        }
    }

    $directories = @(Get-CustomDirectories)
    foreach ($directory in $directories) {
        $existingNormalizedPath = Normalize-DirectoryPath -Path $directory.path
        if ($existingNormalizedPath -eq $normalizedPath) {
            Show-Message -Message 'Directory already exists in saved directories.'
            return
        }
    }

    $directories += [pscustomobject]@{
        label = $label
        path = $normalizedPath
    }

    Save-CustomDirectories -Directories $directories
    Refresh-CurrentBrowserMenu
}
