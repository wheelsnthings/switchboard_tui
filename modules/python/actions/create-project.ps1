function Invoke-PythonCreateProject {
    param($Context)

    $readmePath = Join-Path $Context.ProjectPath 'README.md'
    if (-not (Test-Path -LiteralPath $readmePath -PathType Leaf)) {
        $content = @"
# $($Context.ProjectName)

Python project created by the TUI platform.
"@
        Write-TextFileIfMissing -Path $readmePath -Value $content.TrimStart()
    }
}
