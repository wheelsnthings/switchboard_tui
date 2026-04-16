function Get-CustomDirectoriesPath {
    return Join-Path (Get-DataRoot) 'custom-directories.json'
}

function Initialize-CustomDirectoriesFile {
    Ensure-FileExists -Path (Get-CustomDirectoriesPath) -DefaultContent "[]"
}

function Get-CustomDirectories {
    Initialize-CustomDirectoriesFile

    $raw = Get-Content -LiteralPath (Get-CustomDirectoriesPath) -Raw
    if ([string]::IsNullOrWhiteSpace($raw)) {
        return ,@()
    }

    try {
        $parsed = $raw | ConvertFrom-Json
    }
    catch {
        Write-TuiLog -Message ("Invalid custom-directories.json. Falling back to an empty list.`n`n{0}" -f $_.Exception.Message)
        return ,@()
    }

    if ($parsed -is [System.Array]) {
        return ,@($parsed)
    }

    if ($null -eq $parsed) {
        return ,@()
    }

    return ,@($parsed)
}

function Save-CustomDirectories {
    param(
        [Parameter(Mandatory)]
        [object[]]$Directories
    )

    $json = ConvertTo-Json -InputObject @($Directories)
    Write-TextFile -Path (Get-CustomDirectoriesPath) -Value $json
}

function Get-UserFolderDirectories {
    $userProfile = [Environment]::GetFolderPath('UserProfile')

    $candidates = @(
        [pscustomobject]@{ Label = 'Desktop';   Path = [Environment]::GetFolderPath('Desktop') },
        [pscustomobject]@{ Label = 'Downloads'; Path = (Join-Path $userProfile 'Downloads') },
        [pscustomobject]@{ Label = 'Documents'; Path = [Environment]::GetFolderPath('MyDocuments') },
        [pscustomobject]@{ Label = 'Pictures';  Path = [Environment]::GetFolderPath('MyPictures') },
        [pscustomobject]@{ Label = 'Music';     Path = [Environment]::GetFolderPath('MyMusic') },
        [pscustomobject]@{ Label = 'Videos';    Path = [Environment]::GetFolderPath('MyVideos') }
    )

    $results = @()
    foreach ($candidate in $candidates) {
        if (-not [string]::IsNullOrWhiteSpace($candidate.Path) -and (Test-Path -LiteralPath $candidate.Path -PathType Container)) {
            $results += $candidate
        }
    }

    return $results
}

function Get-ScannedRootDirectories {
    $roots = @()
    foreach ($drive in (Get-PSDrive -PSProvider FileSystem | Sort-Object Name)) {
        $rootPath = $drive.Root
        if (-not [string]::IsNullOrWhiteSpace($rootPath)) {
            $roots += [pscustomobject]@{
                Label = $rootPath
                Path = $rootPath
                IsReady = $true
            }
        }
    }

    return $roots
}

function Get-DirectoryEntries {
    param(
        [Parameter(Mandatory)]
        [string]$Path,

        [int]$MaxItems = 1000
    )

    $dirEntries = @()
    $fileEntries = @()

    $result = @{
        Directories = @()
        Files = @()
        DriveReady = $true
        EnumerationFailed = $false
        ErrorMessage = $null
    }

    $pathRoot = [System.IO.Path]::GetPathRoot($Path)
    if ($Path -eq $pathRoot) {
        try {
            $driveInfo = New-Object System.IO.DriveInfo($pathRoot)
            if (-not $driveInfo.IsReady) {
                $result.DriveReady = $false
                return $result
            }
        }
        catch {
            $result.DriveReady = $false
            return $result
        }
    }

    try {
        $directories = @(Get-ChildItem -LiteralPath $Path -Directory -Force -ErrorAction Stop)
        foreach ($dir in $directories) {
            $dirEntries += [pscustomobject]@{
                Name = $dir.Name
                FullName = $dir.FullName
                IsDirectory = $true
            }
            if (($dirEntries.Count + $fileEntries.Count) -ge $MaxItems) {
                break
            }
        }

        if (($dirEntries.Count + $fileEntries.Count) -lt $MaxItems) {
            $files = @(Get-ChildItem -LiteralPath $Path -File -Force -ErrorAction Stop)
            foreach ($file in $files) {
                $fileEntries += [pscustomobject]@{
                    Name = $file.Name
                    FullName = $file.FullName
                    IsDirectory = $false
                }
                if (($dirEntries.Count + $fileEntries.Count) -ge $MaxItems) {
                    break
                }
            }
        }
    }
    catch {
        $result.EnumerationFailed = $true
        $result.ErrorMessage = $_.Exception.Message
        Write-TuiLog -Message ("Directory enumeration failed for: {0}`n`n{1}" -f $Path, $result.ErrorMessage)
        return $result
    }

    $result.Directories = @($dirEntries | Sort-Object Name)
    $result.Files = @($fileEntries | Sort-Object Name)
    return $result
}

function Refresh-CurrentBrowserMenu {
    [void](Refresh-CurrentMenuState)
}
