function Invoke-FilesCopyItem {
    param($Context)

    $path = $Context.Path
    if (-not (Test-Path -LiteralPath $path)) {
        Show-Message -Message "Copy failed. Path not found: $path"
        return
    }

    $script:AppState.CopiedItem = [pscustomobject]@{
        Path = $path
        IsDirectory = [bool]$Context.IsDirectory
        Name = Split-Path -Path $path -Leaf
    }
}
