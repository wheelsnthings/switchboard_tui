function Invoke-FilesOpenNative {
    param($Context)

    $path = $Context.Path
    if (-not (Test-Path -LiteralPath $path)) {
        Show-Message -Message "Path not found: $path"
        return
    }

    if (Test-Path -LiteralPath $path -PathType Container) {
        Start-Process explorer.exe $path | Out-Null
    }
    else {
        Start-Process -FilePath $path | Out-Null
    }
}
