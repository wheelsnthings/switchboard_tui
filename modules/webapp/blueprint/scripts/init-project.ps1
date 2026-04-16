[CmdletBinding()]
param(
    [string]$ProjectRoot = (Get-Location).Path,
    [string]$ContextFile = "context.md",
    [string]$InitialCommitMessage = "Initial project scaffold"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Get-IsBlankOrFreshProject {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    if (-not (Test-Path -LiteralPath $Path)) {
        return $true
    }

    $content = Get-Content -LiteralPath $Path -Raw
    if ([string]::IsNullOrWhiteSpace($content)) {
        return $true
    }

    return $content -match '\[Empty - fresh project\]'
}

$resolvedRoot = Resolve-Path -LiteralPath $ProjectRoot
$contextPath = Join-Path $resolvedRoot $ContextFile
$gitPath = Join-Path $resolvedRoot ".git"

if (-not (Test-Path -LiteralPath $contextPath)) {
    throw "Context file not found: $contextPath"
}

if (-not (Get-IsBlankOrFreshProject -Path $contextPath)) {
    Write-Host "Skipping git initialization because context.md is not in a fresh-project state."
    exit 0
}

if (Test-Path -LiteralPath $gitPath) {
    Write-Host "Skipping git initialization because .git already exists."
    exit 0
}

$gitCommand = Get-Command git -ErrorAction SilentlyContinue
if (-not $gitCommand) {
    throw "Git is not installed or not available in PATH."
}

Push-Location $resolvedRoot
try {
    & git init | Out-Host
    & git add .
    & git commit -m $InitialCommitMessage | Out-Host
    Write-Host "Initialized git repository and created initial commit."
}
finally {
    Pop-Location
}
