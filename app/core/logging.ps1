function Get-PlatformRoot {
    return (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
}

function Get-LogFilePath {
    return Join-Path (Get-LogsRoot) 'tui-error.log'
}

function Write-TuiLog {
    param(
        [Parameter(Mandatory)]
        [string]$Message
    )

    $path = Get-LogFilePath
    $parent = Split-Path -Parent $path
    if ($parent -and -not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Force -Path $parent | Out-Null
    }
    $line = "[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Message
    Add-Content -Path $path -Value $line
}
