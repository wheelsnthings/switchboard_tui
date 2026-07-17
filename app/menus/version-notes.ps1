function Convert-VersionNotesLineToMenuLabel {
    param(
        [AllowNull()]
        [string]$Line
    )

    if ([string]::IsNullOrWhiteSpace($Line)) {
        return ' '
    }

    return $Line.TrimEnd()
}

function New-VersionNotesMenuDefinition {
    $notesPath = Join-Path (Get-PlatformRoot) 'VERSION_NOTES.md'
    $items = @(
        (New-MenuItem -Label 'Release Notes - Use Backspace To Return' -ItemType 'action' -Metadata @{ InfoText = 'This is a read-only release notes screen. Use Backspace or Left Arrow to return to the main menu.' })
        (New-MenuItem -Label ' ' -Metadata @{ InfoText = 'Blank line in the release notes.' })
    )

    if (Test-Path -LiteralPath $notesPath -PathType Leaf) {
        $lines = Get-Content -LiteralPath $notesPath
        foreach ($line in $lines) {
            $items += New-MenuItem -Label (Convert-VersionNotesLineToMenuLabel -Line $line) -Metadata @{ InfoText = 'Release note text. Use Up and Down to scroll, Backspace to return.' }
        }
    }
    else {
        $items += New-MenuItem -Label 'No version notes file was found.' -Metadata @{ InfoText = 'The release notes file is missing.' }
        $items += New-MenuItem -Label $notesPath -Metadata @{ InfoText = 'Expected release notes file path.' }
    }

    return @{
        Title = 'Version 2.7 Notes'
        Items = $items
        MenuType = 'VersionNotesMenu'
    }
}
