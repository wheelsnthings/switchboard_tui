function Get-PlatformRoot {
    return (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
}

function Get-LogFilePath {
    return Join-Path (Get-PlatformRoot) 'logs\tui-error.log'
}

function Write-TuiLog {
    param(
        [Parameter(Mandatory)]
        [string]$Message
    )

    $path = Get-LogFilePath
    $line = "[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Message
    Add-Content -Path $path -Value $line
}
