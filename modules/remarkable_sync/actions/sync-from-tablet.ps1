function Invoke-RemarkableSyncFromTablet {
    param([hashtable]$Context = @{})

    . (Join-Path (Split-Path -Parent $PSCommandPath) 'helpers.ps1')
    Ensure-RemarkableSyncCoreFiles
    $settings = Get-RemarkableSyncModuleSettingsData
    $mirrorRoot = Get-RemarkableSyncPath -RelativePath 'mirror'
    $archiveRoot = Get-RemarkableSyncPath -RelativePath 'archive'
    $manifest = Read-RemarkableSyncManifest
    $oldDocuments = $manifest.documents
    $newDocuments = @{}
    $seenIds = New-Object System.Collections.Generic.HashSet[string]
    $downloaded = 0
    $unchanged = 0
    $archived = 0

    Write-RemarkableSyncLog -Message ("Starting sync from {0}" -f $settings.tabletBaseUrl)

    try {
        $tree = Get-RemarkableDocumentTree -BaseUrl $settings.tabletBaseUrl -TimeoutSeconds $settings.timeoutSeconds -IgnoredFolderNames @($settings.ignoredFolderNames)
        $documents = @($tree | Where-Object { $_.Type -eq 'DocumentType' })

        foreach ($document in $documents) {
            $null = $seenIds.Add($document.ID)
            $relativeExportPath = "$($document.RelativePath).$($settings.exportFormat)"
            $targetPath = Join-Path $mirrorRoot $relativeExportPath
            Ensure-DirectoryExists -Path (Split-Path -Parent $targetPath)

            $old = $null
            if ($oldDocuments.ContainsKey($document.ID)) { $old = $oldDocuments[$document.ID] }

            $needsDownload = -not (Test-Path -LiteralPath $targetPath -PathType Leaf)
            if ($old) {
                $oldModified = if ($old.ContainsKey('modifiedClient')) { [string]$old.modifiedClient } else { '' }
                $oldPath = if ($old.ContainsKey('path')) { [string]$old.path } else { '' }
                if ($oldModified -ne $document.ModifiedClient -or $oldPath -ne $relativeExportPath) { $needsDownload = $true }
                if ($oldPath -and $oldPath -ne $relativeExportPath) {
                    $oldLocalPath = Join-Path $mirrorRoot $oldPath
                    if (Test-Path -LiteralPath $oldLocalPath -PathType Leaf) {
                        $archivePath = Join-Path $archiveRoot ((Get-Date -Format 'yyyyMMdd-HHmmss') + '\' + $oldPath)
                        Ensure-DirectoryExists -Path (Split-Path -Parent $archivePath)
                        Move-Item -LiteralPath $oldLocalPath -Destination $archivePath -Force
                        $archived++
                    }
                }
            }

            if ($needsDownload) {
                $downloadUri = "{0}/download/{1}/{2}" -f $settings.tabletBaseUrl, $document.ID, $settings.exportFormat
                Invoke-WebRequest -Uri $downloadUri -Method Get -OutFile $targetPath -TimeoutSec $settings.timeoutSeconds | Out-Null
                $downloaded++
                Write-RemarkableSyncLog -Message ("Downloaded {0}" -f $relativeExportPath)
            }
            else {
                $unchanged++
            }

            $newDocuments[$document.ID] = @{
                id = $document.ID
                name = $document.Name
                path = $relativeExportPath
                sourcePath = ($document.PathParts -join '/')
                modifiedClient = $document.ModifiedClient
                fileType = $document.FileType
                syncedAt = (Get-Date).ToString('o')
            }
        }

        foreach ($oldId in @($oldDocuments.Keys)) {
            if ($seenIds.Contains([string]$oldId)) { continue }
            $old = $oldDocuments[$oldId]
            if (-not $old.ContainsKey('path')) { continue }
            $oldLocalPath = Join-Path $mirrorRoot ([string]$old.path)
            if (-not (Test-Path -LiteralPath $oldLocalPath -PathType Leaf)) { continue }
            if ($settings.archiveRemoved) {
                $archivePath = Join-Path $archiveRoot ((Get-Date -Format 'yyyyMMdd-HHmmss') + '\' + [string]$old.path)
                Ensure-DirectoryExists -Path (Split-Path -Parent $archivePath)
                Move-Item -LiteralPath $oldLocalPath -Destination $archivePath -Force
                $archived++
                Write-RemarkableSyncLog -Message ("Archived removed tablet item {0}" -f [string]$old.path)
            }
        }

        Write-JsonFile -Path (Get-RemarkableSyncManifestPath) -InputObject @{
            generatedAt = (Get-Date).ToString('o')
            baseUrl = $settings.tabletBaseUrl
            exportFormat = $settings.exportFormat
            documents = $newDocuments
        } -Depth 30

        $message = "reMarkable sync complete: $downloaded downloaded, $unchanged unchanged, $archived archived"
        Write-RemarkableSyncLog -Message $message
        $script:AppState.Notification = $message
    }
    catch {
        $message = "reMarkable sync failed: $($_.Exception.Message)"
        Write-RemarkableSyncLog -Message $message
        $script:AppState.Notification = $message
    }

    $script:AppState.NotificationDirty = $true
}
