[CmdletBinding()]
param(
    [string]$ProjectRoot = (Get-Location).Path,
    [string]$InboxFolder = "inbox",
    [string]$ContextFile = "context.md",
    [string]$FilePath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Resolve-TargetFolder {
    param(
        [Parameter(Mandatory = $true)]
        [System.IO.FileInfo]$File,
        [Parameter(Mandatory = $true)]
        [string]$Root
    )

    $extension = $File.Extension.ToLowerInvariant()
    $name = $File.Name.ToLowerInvariant()

    $docExtensions    = @(".md", ".txt", ".rtf", ".pdf", ".doc", ".docx")
    $assetExtensions  = @(".png", ".jpg", ".jpeg", ".gif", ".svg", ".webp", ".ico", ".mp4", ".mp3", ".wav", ".ttf", ".otf", ".woff", ".woff2")
    $scriptExtensions = @(".ps1", ".bat", ".cmd", ".sh", ".py")
    $testExtensions   = @(".spec.js", ".test.js", ".spec.ts", ".test.ts", ".spec.tsx", ".test.tsx")
    $codeExtensions   = @(".js", ".jsx", ".ts", ".tsx", ".html", ".css", ".scss", ".json", ".yml", ".yaml", ".xml", ".cs", ".java", ".go", ".rs")

    if ($name -match "(readme|plan|notes|reference|spec)") {
        return Join-Path $Root "docs\references"
    }

    if ($testExtensions | Where-Object { $name.EndsWith($_) }) {
        return Join-Path $Root "tests"
    }

    if ($assetExtensions -contains $extension) {
        return Join-Path $Root "assets"
    }

    if ($scriptExtensions -contains $extension) {
        return Join-Path $Root "scripts"
    }

    if ($docExtensions -contains $extension) {
        return Join-Path $Root "docs\references"
    }

    if ($codeExtensions -contains $extension) {
        return Join-Path $Root "src"
    }

    return Join-Path $Root $InboxFolder
}

function Append-ContextEntry {
    param(
        [Parameter(Mandatory = $true)]
        [string]$ContextPath,
        [Parameter(Mandatory = $true)]
        [string]$Message
    )

    $timestamp = Get-Date -Format "yyyy-MM-dd"
    Add-Content -LiteralPath $ContextPath -Value "- [$timestamp] $Message"
}

$resolvedRoot  = Resolve-Path -LiteralPath $ProjectRoot
$resolvedInbox = Join-Path $resolvedRoot $InboxFolder
$contextPath   = Join-Path $resolvedRoot $ContextFile

if (-not (Test-Path -LiteralPath $resolvedInbox)) {
    throw "Inbox folder not found: $resolvedInbox"
}

if (-not (Test-Path -LiteralPath $contextPath)) {
    throw "Context file not found: $contextPath"
}

if ($FilePath) {
    $candidate = Join-Path $resolvedRoot $FilePath
    if (-not (Test-Path -LiteralPath $candidate)) {
        throw "File not found: $candidate"
    }
    $files = @(Get-Item -LiteralPath $candidate)
}
else {
    $files = @(Get-ChildItem -LiteralPath $resolvedInbox -File)
}

if ($files.Count -eq 0) {
    Write-Host "No inbox files to sort."
    exit 0
}

foreach ($file in $files) {
    $targetFolder = Resolve-TargetFolder -File $file -Root $resolvedRoot

    if (-not (Test-Path -LiteralPath $targetFolder)) {
        New-Item -ItemType Directory -Path $targetFolder | Out-Null
    }

    if ($file.DirectoryName -eq $targetFolder) {
        Write-Host "Keeping $($file.Name) in $targetFolder"
        continue
    }

    $destinationPath = Join-Path $targetFolder $file.Name
    Move-Item -LiteralPath $file.FullName -Destination $destinationPath -Force
    Append-ContextEntry -ContextPath $contextPath -Message "Moved $($file.Name) from $InboxFolder to $([System.IO.Path]::GetRelativePath($resolvedRoot, $destinationPath))."
    Write-Host "Moved $($file.Name) to $targetFolder"
}
