function Invoke-ProjectRevealInExplorer {
    param($Context)

    $path = $Context.Path
    if (-not (Test-Path -LiteralPath $path)) {
        Show-Message -Message "Path not found: $path"
        return
    }

    Start-Process explorer.exe $path | Out-Null
}
