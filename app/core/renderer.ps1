function Set-TuiTheme {
    try {
        [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
        $host.UI.RawUI.ForegroundColor = 'Green'
        $host.UI.RawUI.BackgroundColor = 'Black'
        [Console]::ForegroundColor = [System.ConsoleColor]::Green
        [Console]::BackgroundColor = [System.ConsoleColor]::Black
    }
    catch {
        # Ignore theme failures in nonstandard hosts.
    }
}

function Get-MenuDisplayLine {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Item,

        [hashtable]$Menu,

        [int]$MaxWidth = 0
    )

    $line = ''
    switch ($Item.ItemType) {
        'section-header' {
            $indicator = if (Get-MenuSectionExpanded -Menu $Menu -Item $Item) { 'v' } else { '>' }
            $line = ("  {0} [{1}]" -f $indicator, $Item.Label.ToUpperInvariant())
            break
        }
        'separator' {
            $line = ("  {0}" -f $Item.Label)
            break
        }
        default {
            $line = ("  {0}" -f $Item.Label)
            break
        }
    }

    if ($MaxWidth -gt 0 -and $line.Length -gt $MaxWidth) {
        if ($MaxWidth -le 3) {
            return $line.Substring(0, $MaxWidth)
        }

        return ($line.Substring(0, ($MaxWidth - 3)) + '...')
    }

    return $line
}

function Get-MenuItemInfoText {
    param(
        [Parameter(Mandatory)]
        [hashtable]$Item
    )

    if ($Item.ContainsKey('Metadata') -and $null -ne $Item.Metadata -and $Item.Metadata.ContainsKey('InfoText')) {
        return [string]$Item.Metadata.InfoText
    }

    switch ($Item.ItemType) {
        'section-header' { return ("Section: {0}" -f $Item.Label) }
        'separator' { return '' }
        default {
            if (-not [string]::IsNullOrWhiteSpace([string]$Item.Label)) {
                return ("Menu item: {0}" -f $Item.Label)
            }
            return ''
        }
    }
}

function Get-VisibleSelectedMenuItem {
    param(
        [Parameter(Mandatory)]
        [pscustomobject]$MenuState
    )

    return (Get-VisibleMenuItem -MenuState $MenuState -VisibleIndex $MenuState.Index)
}

function Test-MenuInfoPaneVisible {
    param(
        [Parameter(Mandatory)]
        [pscustomobject]$MenuState
    )

    if (-not $script:AppState.InfoPaneVisible) {
        return $false
    }

    $selectedItem = Get-VisibleSelectedMenuItem -MenuState $MenuState
    if ($null -eq $selectedItem) {
        return $false
    }

    return (-not [string]::IsNullOrWhiteSpace((Get-MenuItemInfoText -Item $selectedItem)))
}

function Split-TextIntoWrappedLines {
    param(
        [Parameter(Mandatory)]
        [string]$Text,

        [Parameter(Mandatory)]
        [int]$Width
    )

    if ($Width -le 1) {
        return @('')
    }

    $wrapped = New-Object System.Collections.Generic.List[string]
    $paragraphs = $Text -split "(`r`n|`n|`r)"
    foreach ($paragraph in $paragraphs) {
        if ([string]::IsNullOrWhiteSpace($paragraph)) {
            $wrapped.Add('')
            continue
        }

        $remaining = $paragraph.Trim()
        while ($remaining.Length -gt $Width) {
            $slice = $remaining.Substring(0, $Width)
            $breakIndex = $slice.LastIndexOf(' ')
            if ($breakIndex -le 0) {
                $breakIndex = $Width
            }

            $wrapped.Add($remaining.Substring(0, $breakIndex).Trim())
            $remaining = $remaining.Substring($breakIndex).TrimStart()
        }

        $wrapped.Add($remaining)
    }

    return @($wrapped)
}

function Get-MaxLineLength {
    param(
        [Parameter(Mandatory)]
        [string[]]$Lines
    )

    $maxLength = 0
    foreach ($line in $Lines) {
        $length = ([string]$line).Length
        if ($length -gt $maxLength) {
            $maxLength = $length
        }
    }

    return $maxLength
}

function Get-MenuLayout {
    param(
        [Parameter(Mandatory)]
        [pscustomobject]$MenuState
    )

    $windowWidth = [Console]::WindowWidth
    $infoVisible = Test-MenuInfoPaneVisible -MenuState $MenuState
    $boardLines = @(Get-AsciiBoardLines)
    $boardWidth = if ($boardLines.Count -gt 0) { [int](Get-MaxLineLength -Lines $boardLines) } else { 0 }
    $infoPaneWidth = 0
    $leftPaneWidth = $windowWidth
    $overlayMode = $false
    $boardVisible = $false
    $boardPaneWidth = 0
    $boardPaneLeft = 0

    if ($infoVisible -and $windowWidth -ge 100) {
        $infoPaneWidth = [Math]::Max(32, [int][Math]::Floor($windowWidth * 0.38))
        $leftPaneWidth = [Math]::Max(40, $windowWidth - $infoPaneWidth - 3)
        if ($boardWidth -gt 0) {
            $boardVisible = $true
            $boardPaneWidth = $infoPaneWidth
            $boardPaneLeft = $leftPaneWidth + 3
        }
    }
    elseif ($infoVisible -and $windowWidth -ge 72) {
        $overlayMode = $true
        $infoPaneWidth = [Math]::Max(36, $windowWidth - 4)
    }
    elseif ($boardWidth -gt 0) {
        $proposedBoardPaneWidth = $boardWidth + 2
        $proposedLeftPaneWidth = $windowWidth - $proposedBoardPaneWidth - 2
        if ($windowWidth -ge 80 -and $proposedLeftPaneWidth -ge 40) {
            $boardVisible = $true
            $boardPaneWidth = $proposedBoardPaneWidth
            $leftPaneWidth = $proposedLeftPaneWidth
            $boardPaneLeft = $leftPaneWidth + 2
        }
    }

    return @{
        WindowWidth = $windowWidth
        LeftPaneWidth = $leftPaneWidth
        InfoPaneWidth = $infoPaneWidth
        InfoPaneLeft = if ($overlayMode) { 2 } elseif ($infoPaneWidth -gt 0) { $leftPaneWidth + 3 } else { 0 }
        InfoVisible = $infoVisible
        InfoOverlay = $overlayMode
        BoardVisible = $boardVisible
        BoardPaneWidth = $boardPaneWidth
        BoardPaneLeft = $boardPaneLeft
    }
}

function Write-At {
    param(
        [Parameter(Mandatory)]
        [int]$Column,

        [Parameter(Mandatory)]
        [int]$Row,

        [Parameter(Mandatory)]
        [string]$Text
    )

    $safeRow = [Math]::Max(0, [Math]::Min($Row, [Console]::BufferHeight - 1))
    $safeColumn = [Math]::Max(0, [Math]::Min($Column, [Console]::BufferWidth - 1))
    [Console]::SetCursorPosition($safeColumn, $safeRow)
    [Console]::Write($Text)
}

function Get-AsciiBoardLines {
    if ($script:AppState.ContainsKey('AsciiBoardLines') -and $script:AppState.AsciiBoardLines) {
        return $script:AppState.AsciiBoardLines
    }

    $boardPath = Join-Path (Get-PlatformRoot) 'ascii_board.md'
    if (Test-Path -LiteralPath $boardPath) {
        $script:AppState.AsciiBoardLines = @(Get-Content -LiteralPath $boardPath -Encoding UTF8)
    }
    else {
        $script:AppState.AsciiBoardLines = @()
    }

    return $script:AppState.AsciiBoardLines
}

function Get-AsciiBoardConnectionPoints {
    if ($script:AppState.ContainsKey('AsciiBoardConnectionPoints') -and $script:AppState.AsciiBoardConnectionPoints) {
        return $script:AppState.AsciiBoardConnectionPoints
    }

    $boardLines = @(Get-AsciiBoardLines)
    $points = @()

    for ($lineIndex = 1; $lineIndex -lt ($boardLines.Count - 1); $lineIndex++) {
        $line = [string]$boardLines[$lineIndex]
        for ($columnIndex = 1; $columnIndex -lt ($line.Length - 1); $columnIndex++) {
            $character = [char]$line[$columnIndex]
            $codePoint = [int]$character
            if ($codePoint -in @(9474, 9585, 9586)) {
                $points += [pscustomobject]@{
                    LineIndex = $lineIndex
                    ColumnIndex = $columnIndex
                    Character = [string]$character
                }
            }
        }
    }

    $script:AppState.AsciiBoardConnectionPoints = @($points)
    return $script:AppState.AsciiBoardConnectionPoints
}

function Get-AsciiBoardFlickerPattern {
    param(
        [Parameter(Mandatory)]
        [bool]$TargetDisabled
    )

    if ($TargetDisabled) {
        return @($true, $false, $true, $false, $false)
    }

    return @($false, $true, $false, $true, $true)
}

function Test-AsciiBoardConnectionVisible {
    param(
        [Parameter(Mandatory)]
        [int]$ConnectionIndex
    )

    $isVisible = (-not (@($script:AppState.BoardDisabledConnectionIndices) -contains $ConnectionIndex))
    if ($ConnectionIndex -eq [int]$script:AppState.BoardFlickerConnectionIndex -and [int]$script:AppState.BoardFlickerStepIndex -ge 0) {
        $pattern = @(Get-AsciiBoardFlickerPattern -TargetDisabled ([bool]$script:AppState.BoardFlickerTargetDisabled))
        $stepIndex = [int]$script:AppState.BoardFlickerStepIndex
        if ($stepIndex -lt $pattern.Count) {
            return [bool]$pattern[$stepIndex]
        }
    }

    return $isVisible
}

function Update-AsciiBoardAnimationState {
    $connectionPoints = @(Get-AsciiBoardConnectionPoints)
    if ($connectionPoints.Count -eq 0) {
        return @()
    }

    $now = Get-Date
    if ([int]$script:AppState.BoardFlickerConnectionIndex -ge 0) {
        if ($now -lt [datetime]$script:AppState.BoardNextFlickerAt) {
            return @()
        }

        $targetIndex = [int]$script:AppState.BoardFlickerConnectionIndex
        $nextStepIndex = [int]$script:AppState.BoardFlickerStepIndex + 1
        $pattern = @(Get-AsciiBoardFlickerPattern -TargetDisabled ([bool]$script:AppState.BoardFlickerTargetDisabled))

        if ($nextStepIndex -ge $pattern.Count) {
            $disabledIndices = @($script:AppState.BoardDisabledConnectionIndices)
            if ([bool]$script:AppState.BoardFlickerTargetDisabled) {
                if (-not ($disabledIndices -contains $targetIndex)) {
                    $script:AppState.BoardDisabledConnectionIndices = @($disabledIndices + $targetIndex)
                }
            }
            else {
                $script:AppState.BoardDisabledConnectionIndices = @($disabledIndices | Where-Object { $_ -ne $targetIndex })
            }

            $script:AppState.BoardFlickerConnectionIndex = -1
            $script:AppState.BoardFlickerStepIndex = -1
            $script:AppState.BoardLastConnectionChange = $now
            return @($targetIndex)
        }

        $intervals = @($script:AppState.BoardFlickerStepIntervalsMs)
        $intervalIndex = [Math]::Min($nextStepIndex, ($intervals.Count - 1))
        $script:AppState.BoardFlickerStepIndex = $nextStepIndex
        $script:AppState.BoardNextFlickerAt = $now.AddMilliseconds([int]$intervals[$intervalIndex])
        return @($targetIndex)
    }

    if ((($now - $script:AppState.BoardLastConnectionChange).TotalMilliseconds) -lt $script:AppState.BoardAnimationConnectionIntervalMs) {
        return @()
    }

    $candidates = @(0..($connectionPoints.Count - 1))
    if ($connectionPoints.Count -gt 1 -and $script:AppState.BoardLastChangedConnectionIndex -ge 0) {
        $candidates = @($candidates | Where-Object { $_ -ne $script:AppState.BoardLastChangedConnectionIndex })
    }

    if ($candidates.Count -eq 0) {
        return @()
    }

    $targetIndex = [int](Get-Random -InputObject $candidates)
    $currentlyDisabled = (@($script:AppState.BoardDisabledConnectionIndices) -contains $targetIndex)
    $script:AppState.BoardLastChangedConnectionIndex = $targetIndex
    $script:AppState.BoardFlickerConnectionIndex = $targetIndex
    $script:AppState.BoardFlickerTargetDisabled = (-not $currentlyDisabled)
    $script:AppState.BoardFlickerStepIndex = 0
    $intervals = @($script:AppState.BoardFlickerStepIntervalsMs)
    $script:AppState.BoardNextFlickerAt = $now.AddMilliseconds([int]$intervals[0])
    return @($targetIndex)
}

function Get-AsciiBoardRenderInfo {
    param(
        [Parameter(Mandatory)]
        [pscustomobject]$MenuState
    )

    $menu = $MenuState.Menu
    if (-not $menu.RenderState) {
        return $null
    }

    $boardLeft = [int]$menu.RenderState.BoardPaneLeft
    $boardPaneWidth = [int]$menu.RenderState.BoardPaneWidth
    $firstRow = [int]$menu.RenderState.FirstItemRow
    $lastRow = [int]$menu.RenderState.HelpRow2
    if ($boardPaneWidth -le 0 -or $boardLeft -lt 0 -or -not $menu.RenderState.BoardVisible) {
        return $null
    }

    $boardLines = @(Get-AsciiBoardLines)
    if ($boardLines.Count -eq 0) {
        return $null
    }

    $boardHeight = [int]$boardLines.Count
    $boardTop = [int][Math]::Max(($lastRow - $boardHeight + 1), $firstRow)
    if ($menu.RenderState.InfoVisible -and -not $menu.RenderState.InfoOverlay) {
        $boardTop = [int][Math]::Max($boardTop, ([int]$menu.RenderState.InfoPaneBottom + 1))
    }
    if (($boardTop + $boardHeight - 1) -gt $lastRow) {
        return $null
    }

    $boardWidth = [int](Get-MaxLineLength -Lines $boardLines)
    $boardColumn = [int]($boardLeft + [Math]::Max(0, [int](($boardPaneWidth - $boardWidth) / 2)))

    return @{
        BoardLines = $boardLines
        BoardTop = $boardTop
        BoardColumn = $boardColumn
        ConnectionPoints = @(Get-AsciiBoardConnectionPoints)
    }
}

function Render-AsciiBoardConnectionChanges {
    param(
        [Parameter(Mandatory)]
        [pscustomobject]$MenuState,

        [Parameter(Mandatory)]
        [int[]]$ConnectionIndices
    )

    try {
        $renderInfo = Get-AsciiBoardRenderInfo -MenuState $MenuState
        if ($null -eq $renderInfo) {
            return
        }

        $connectionPoints = @($renderInfo.ConnectionPoints)
        foreach ($connectionIndex in @($ConnectionIndices | Select-Object -Unique)) {
            if ($connectionIndex -lt 0 -or $connectionIndex -ge $connectionPoints.Count) {
                continue
            }

            $point = $connectionPoints[$connectionIndex]
            $character = if (Test-AsciiBoardConnectionVisible -ConnectionIndex $connectionIndex) {
                [string]$point.Character
            }
            else {
                ' '
            }

            Write-At -Column ($renderInfo.BoardColumn + [int]$point.ColumnIndex) -Row ($renderInfo.BoardTop + [int]$point.LineIndex) -Text $character
        }

        [Console]::SetCursorPosition(0, [Math]::Min([Console]::BufferHeight - 1, [int]$MenuState.Menu.RenderState.FooterRow))
    }
    catch {
        Write-TuiLog -Message ("Render-AsciiBoardConnectionChanges: {0}" -f ($_ | Out-String))
    }
}

function Render-InfoPane {
    param(
        [Parameter(Mandatory)]
        [pscustomobject]$MenuState
    )

    $menu = $MenuState.Menu
    if (-not $menu.RenderState.InfoVisible) {
        return
    }

    $selectedItem = Get-VisibleSelectedMenuItem -MenuState $MenuState
    $title = if ($null -ne $selectedItem -and -not [string]::IsNullOrWhiteSpace([string]$selectedItem.Label)) {
        [string]$selectedItem.Label
    }
    else {
        'Info'
    }

    $body = if ($null -ne $selectedItem) { Get-MenuItemInfoText -Item $selectedItem } else { '' }
    $paneLeft = [int]$menu.RenderState.InfoPaneLeft
    $paneWidth = [int]$menu.RenderState.InfoPaneWidth
    $contentWidth = [Math]::Max(1, $paneWidth - 4)
    $firstRow = if ($menu.RenderState.InfoOverlay) { [int]$menu.RenderState.FirstItemRow + 1 } else { [int]$menu.RenderState.FirstItemRow }
    $clearLastRow = [int]$menu.RenderState.HelpRow2
    $wrappedLines = Split-TextIntoWrappedLines -Text $body -Width $contentWidth
    $bodyLineCount = [Math]::Max(1, @($wrappedLines).Count)
    $availableHeight = [Math]::Max(1, $clearLastRow - $firstRow + 1)
    $desiredHeight = [Math]::Max(8, $bodyLineCount + 5)
    if ($menu.RenderState.InfoOverlay) {
        $desiredHeight = [Math]::Min($desiredHeight, 12)
    }

    $paneHeight = [Math]::Min($availableHeight, $desiredHeight)
    $lastRow = $firstRow + $paneHeight - 1

    for ($row = $firstRow; $row -le $clearLastRow; $row++) {
        Write-At -Column $paneLeft -Row $row -Text (' ' * $paneWidth)
    }

    $topBorder = '+' + ('-' * ($paneWidth - 2)) + '+'
    $bottomBorder = $topBorder
    Write-At -Column $paneLeft -Row $firstRow -Text $topBorder

    $titleRowText = ("| INFO: {0}" -f $title)
    if ($titleRowText.Length -gt ($paneWidth - 1)) {
        $titleRowText = $titleRowText.Substring(0, $paneWidth - 1)
    }
    Write-At -Column $paneLeft -Row ($firstRow + 1) -Text ($titleRowText.PadRight($paneWidth - 1) + '|')

    $hintText = '| Press I to hide'
    Write-At -Column $paneLeft -Row ($firstRow + 2) -Text ($hintText.PadRight($paneWidth - 1) + '|')

    $rowIndex = $firstRow + 4
    foreach ($line in $wrappedLines) {
        if ($rowIndex -ge $lastRow) {
            break
        }

        $contentLine = ("| {0}" -f $line)
        if ($contentLine.Length -gt ($paneWidth - 1)) {
            $contentLine = $contentLine.Substring(0, $paneWidth - 1)
        }
        Write-At -Column $paneLeft -Row $rowIndex -Text ($contentLine.PadRight($paneWidth - 1) + '|')
        $rowIndex++
    }

    while ($rowIndex -lt $lastRow) {
        Write-At -Column $paneLeft -Row $rowIndex -Text (('|').PadRight($paneWidth - 1) + '|')
        $rowIndex++
    }

    Write-At -Column $paneLeft -Row $lastRow -Text $bottomBorder
    $menu.RenderState.InfoPaneBottom = $lastRow
}

function Render-AsciiBoard {
    param(
        [Parameter(Mandatory)]
        [pscustomobject]$MenuState
    )

    try {
        $menu = $MenuState.Menu
        if (-not $menu.RenderState) {
            return
        }

        $boardLeft = [int]$menu.RenderState.BoardPaneLeft
        $boardPaneWidth = [int]$menu.RenderState.BoardPaneWidth
        $firstRow = [int]$menu.RenderState.FirstItemRow
        $lastRow = [int]$menu.RenderState.HelpRow2

        if ($boardPaneWidth -le 0 -or $boardLeft -lt 0) {
            return
        }

        $clearStartRow = $firstRow
        if ($menu.RenderState.InfoVisible -and -not $menu.RenderState.InfoOverlay) {
            $clearStartRow = [Math]::Max($clearStartRow, ([int]$menu.RenderState.InfoPaneBottom + 1))
        }

        for ($row = $clearStartRow; $row -le $lastRow; $row++) {
            Write-At -Column $boardLeft -Row $row -Text (' ' * $boardPaneWidth)
        }

        $renderInfo = Get-AsciiBoardRenderInfo -MenuState $MenuState
        if ($null -eq $renderInfo) {
            return
        }

        $boardLines = @($renderInfo.BoardLines)
        $connectionPoints = @($renderInfo.ConnectionPoints)
        $connectionIndexMap = @{}
        for ($connectionIndex = 0; $connectionIndex -lt $connectionPoints.Count; $connectionIndex++) {
            $point = $connectionPoints[$connectionIndex]
            $connectionIndexMap[('{0}:{1}' -f $point.LineIndex, $point.ColumnIndex)] = $connectionIndex
        }

        for ($lineIndex = 0; $lineIndex -lt $boardLines.Count; $lineIndex++) {
            $characters = ([string]$boardLines[$lineIndex]).ToCharArray()
            for ($columnIndex = 0; $columnIndex -lt $characters.Length; $columnIndex++) {
                $key = ('{0}:{1}' -f $lineIndex, $columnIndex)
                if ($connectionIndexMap.ContainsKey($key) -and -not (Test-AsciiBoardConnectionVisible -ConnectionIndex ([int]$connectionIndexMap[$key]))) {
                    $characters[$columnIndex] = ' '
                }
            }
            Write-At -Column $renderInfo.BoardColumn -Row ($renderInfo.BoardTop + $lineIndex) -Text (-join $characters)
        }

        [Console]::SetCursorPosition(0, [Math]::Min([Console]::BufferHeight - 1, [int]$menu.RenderState.FooterRow))
    }
    catch {
        Write-TuiLog -Message ("Render-AsciiBoard: {0}" -f ($_ | Out-String))
    }
}

function Set-CursorVisibility {
    param(
        [Parameter(Mandatory)]
        [bool]$Visible
    )

    try {
        [Console]::CursorVisible = $Visible
    }
    catch {
        # Ignore hosts without a valid console handle.
    }
}

function Get-HeaderLines {
    if ($script:AppState.ContainsKey('HeaderLines') -and $script:AppState.HeaderLines) {
        return $script:AppState.HeaderLines
    }

    $logoPath = Join-Path (Get-PlatformRoot) 'assets\ascii\logo.txt'
    if (Test-Path -LiteralPath $logoPath) {
        $script:AppState.HeaderLines = @(Get-Content -LiteralPath $logoPath -Encoding UTF8)
    }
    else {
        $script:AppState.HeaderLines = @('NEXUS')
    }

    return $script:AppState.HeaderLines
}

function Get-HeaderStatusValue {
    param(
        [Parameter(Mandatory)]
        [bool]$IsActive
    )

    $value = if ($IsActive) {
        [string]$script:AppState.HeaderStatusActiveValue
    }
    else {
        [string]$script:AppState.HeaderStatusInactiveValue
    }

    $width = [Math]::Max(1, [int]$script:AppState.HeaderStatusWidth)
    if ($value.Length -gt $width) {
        return $value.Substring(0, $width)
    }

    return $value.PadRight($width)
}

function Get-HeaderTimeValue {
    $value = (Get-Date).ToString('h:mm tt', [System.Globalization.CultureInfo]::InvariantCulture).ToUpperInvariant()
    $width = [Math]::Max(1, [int]$script:AppState.HeaderTimeWidth)
    if ($value.Length -gt $width) {
        return $value.Substring(0, $width)
    }

    return $value.PadRight($width)
}

function Get-HeaderClipValue {
    $value = 'EMPTY'
    if ($script:AppState -and $script:AppState.ContainsKey('CopiedItem') -and $null -ne $script:AppState.CopiedItem) {
        $value = if ([bool]$script:AppState.CopiedItem.IsDirectory) { 'DIR' } else { 'FILE' }
    }

    $width = [Math]::Max(1, [int]$script:AppState.HeaderClipWidth)
    if ($value.Length -gt $width) {
        return $value.Substring(0, $width)
    }

    return $value.PadRight($width)
}

function Set-FixedHeaderFieldValue {
    param(
        [Parameter(Mandatory)]
        [string]$Line,

        [Parameter(Mandatory)]
        [string]$FieldLabel,

        [Parameter(Mandatory)]
        [int]$FieldWidth,

        [Parameter(Mandatory)]
        [string]$Value
    )

    $escapedLabel = [regex]::Escape($FieldLabel)
    $pattern = "($escapedLabel\s*)(.{$FieldWidth})"
    return [regex]::Replace(
        $Line,
        $pattern,
        {
            param($match)
            return ($match.Groups[1].Value + $Value)
        },
        1
    )
}

function Get-RenderedHeaderLines {
    $isActive = $true
    try {
        $isActive = Test-TuiWindowActive
    }
    catch {
        $isActive = $true
    }

    $script:AppState.LastKnownFocusState = $isActive
    $statusValue = Get-HeaderStatusValue -IsActive $isActive
    $timeValue = Get-HeaderTimeValue
    $clipValue = Get-HeaderClipValue
    $script:AppState.LastKnownHeaderTime = $timeValue
    $script:AppState.LastKnownHeaderClip = $clipValue
    $renderedLines = @()

    foreach ($line in (Get-HeaderLines)) {
        if ($line -match 'STATUS:') {
            $updatedLine = Set-FixedHeaderFieldValue -Line $line -FieldLabel 'STATUS:' -FieldWidth ([int]$script:AppState.HeaderStatusWidth) -Value $statusValue
            $updatedLine = Set-FixedHeaderFieldValue -Line $updatedLine -FieldLabel 'TIME:' -FieldWidth ([int]$script:AppState.HeaderTimeWidth) -Value $timeValue
            $updatedLine = Set-FixedHeaderFieldValue -Line $updatedLine -FieldLabel 'CLIP:' -FieldWidth ([int]$script:AppState.HeaderClipWidth) -Value $clipValue
            $renderedLines += $updatedLine
        }
        else {
            $renderedLines += $line
        }
    }

    return $renderedLines
}

function Write-CenteredLine {
    param(
        [Parameter(Mandatory)]
        [string]$Line,

        [Parameter(Mandatory)]
        [int]$WindowWidth
    )

    $renderLine = $Line
    if ($WindowWidth -gt 0 -and $renderLine.Length -gt $WindowWidth) {
        $renderLine = $renderLine.Substring(0, $WindowWidth)
    }

    if ($WindowWidth -gt 0 -and $renderLine.Length -lt $WindowWidth) {
        $leftPad = [Math]::Max(0, [Math]::Floor(($WindowWidth - $renderLine.Length) / 2))
        if ($leftPad -gt 0) {
            $renderLine = (' ' * $leftPad) + $renderLine
        }
    }

    Write-Host $renderLine
}

function Write-HeaderBlock {
    $windowWidth = [Console]::WindowWidth
    $headerTop = [Math]::Max(0, [int]$script:AppState.HeaderTopPadding)
    for ($pad = 0; $pad -lt $headerTop; $pad++) {
        Write-Host
    }
    $headerRows = @()
    foreach ($line in (Get-RenderedHeaderLines)) {
        $headerRows += [Console]::CursorTop
        Write-CenteredLine -Line $line -WindowWidth $windowWidth
    }
    $script:AppState.HeaderRenderRows = @($headerRows)
    $headerBottom = [Math]::Max(0, [int]$script:AppState.HeaderBottomPadding)
    for ($pad = 0; $pad -lt $headerBottom; $pad++) {
        Write-Host
    }
    Write-Host
}

function Set-TuiNotification {
    param(
        [Parameter(Mandatory)]
        [string]$Message,

        [int]$DurationMs = 0
    )

    $normalized = ($Message -replace "(`r`n|`n|`r)+", ' | ').Trim()
    if ([string]::IsNullOrWhiteSpace($normalized)) {
        $script:AppState.Notification = $null
        $script:AppState.NotificationDirty = $true
        return
    }

    $notification = [pscustomobject]@{
        Message = $normalized
    }
    if ($DurationMs -gt 0) {
        $notification | Add-Member -NotePropertyName ExpiresAt -NotePropertyValue ((Get-Date).AddMilliseconds($DurationMs))
    }

    $script:AppState.Notification = $notification
    $script:AppState.NotificationDirty = $true
}

function Clear-TuiNotification {
    $script:AppState.Notification = $null
    $script:AppState.NotificationDirty = $true
}

function Get-TuiNotificationLine {
    param(
        [Parameter(Mandatory)]
        [int]$Width
    )

    if (-not $script:AppState -or -not $script:AppState.ContainsKey('Notification') -or $null -eq $script:AppState.Notification) {
        return ''.PadRight($Width)
    }

    $line = ("Notice: {0}" -f [string]$script:AppState.Notification.Message)
    if ($line.Length -gt $Width) {
        return $line.Substring(0, $Width)
    }

    return $line.PadRight($Width)
}

function Update-HeaderFocusStatus {
    if (-not $script:AppState.ContainsKey('HeaderRenderRows') -or -not $script:AppState.HeaderRenderRows) {
        return
    }

    $windowWidth = [Console]::WindowWidth
    $renderedLines = @(Get-RenderedHeaderLines)
    $headerRows = @($script:AppState.HeaderRenderRows)
    $lineCount = [Math]::Min($renderedLines.Count, $headerRows.Count)

    for ($i = 0; $i -lt $lineCount; $i++) {
        $line = [string]$renderedLines[$i]
        if ($line -notmatch 'STATUS:') {
            continue
        }

        $renderLine = $line
        if ($windowWidth -gt 0 -and $renderLine.Length -gt $windowWidth) {
            $renderLine = $renderLine.Substring(0, $windowWidth)
        }

        if ($windowWidth -gt 0 -and $renderLine.Length -lt $windowWidth) {
            $leftPad = [Math]::Max(0, [Math]::Floor(($windowWidth - $renderLine.Length) / 2))
            if ($leftPad -gt 0) {
                $renderLine = ((' ' * $leftPad) + $renderLine).PadRight($windowWidth)
            }
            else {
                $renderLine = $renderLine.PadRight($windowWidth)
            }
        }

        [Console]::SetCursorPosition(0, [int]$headerRows[$i])
        [Console]::Write($renderLine)

        $menuState = Get-CurrentMenu
        if ($null -ne $menuState -and $menuState.Menu -and $menuState.Menu.RenderState) {
            [Console]::SetCursorPosition(0, [Math]::Min([Console]::BufferHeight - 1, [int]$menuState.Menu.RenderState.FooterRow))
        }
        return
    }
}

function Update-HeaderDynamicStatus {
    $currentFocusState = $true
    try {
        $currentFocusState = Test-TuiWindowActive
    }
    catch {
        $currentFocusState = $script:AppState.LastKnownFocusState
    }

    $currentTimeValue = Get-HeaderTimeValue
    $currentClipValue = Get-HeaderClipValue
    $focusChanged = ($currentFocusState -ne [bool]$script:AppState.LastKnownFocusState)
    $timeChanged = ($currentTimeValue -ne [string]$script:AppState.LastKnownHeaderTime)
    $clipChanged = ($currentClipValue -ne [string]$script:AppState.LastKnownHeaderClip)

    if (-not $focusChanged -and -not $timeChanged -and -not $clipChanged) {
        return
    }

    Update-HeaderFocusStatus
}

function Draw-SelectionMarker {
    param(
        [Parameter(Mandatory)]
        [int]$Row,

        [Parameter(Mandatory)]
        [string]$Character
    )

    $safeRow = [Math]::Max(0, [Math]::Min($Row, [Console]::BufferHeight - 1))
    [Console]::SetCursorPosition(0, $safeRow)
    [Console]::Write($Character)
}

function Get-BlinkCharacter {
    return [string]$script:AppState.BlinkFrames[$script:AppState.BlinkFrameIndex]
}

function Update-SelectionCursor {
    param(
        [Parameter(Mandatory)]
        [pscustomobject]$MenuState,

        [Parameter(Mandatory)]
        [int]$PreviousIndex
    )

    $menu = $MenuState.Menu
    $visibleIndices = @($menu.RenderState.VisibleIndices)
    $selectableVisibleIndices = @($menu.RenderState.SelectableVisibleIndices)
    if (-not $menu.Items -or $visibleIndices.Count -eq 0 -or $selectableVisibleIndices.Count -eq 0) {
        return
    }

    if (-not ($selectableVisibleIndices -contains $MenuState.Index)) {
        return
    }

    $baseRow = [int]$menu.RenderState.FirstItemRow
    $cursorOffset = [int]$script:AppState.GlobalCursorRowOffset
    if ($menu.ContainsKey('CursorOffset')) {
        $cursorOffset += [int]$menu.CursorOffset
    }
    $previousVisibleIndex = $PreviousIndex - $MenuState.ScrollOffset
    $currentVisibleIndex = $MenuState.Index - $MenuState.ScrollOffset

    if ($previousVisibleIndex -ge 0 -and $previousVisibleIndex -lt $menu.RenderState.MaxVisibleItems) {
        Draw-SelectionMarker -Row ($baseRow + $previousVisibleIndex + $cursorOffset) -Character ' '
    }
    if ($currentVisibleIndex -ge 0 -and $currentVisibleIndex -lt $menu.RenderState.MaxVisibleItems) {
        Draw-SelectionMarker -Row ($baseRow + $currentVisibleIndex + $cursorOffset) -Character (Get-BlinkCharacter)
    }

    [Console]::SetCursorPosition(0, [Math]::Min([Console]::BufferHeight - 1, $menu.RenderState.FooterRow))
}

function Refresh-BlinkCursor {
    param(
        [Parameter(Mandatory)]
        [pscustomobject]$MenuState
    )

    $menu = $MenuState.Menu
    $visibleIndices = @($menu.RenderState.VisibleIndices)
    $selectableVisibleIndices = @($menu.RenderState.SelectableVisibleIndices)
    if (-not $menu.Items -or $visibleIndices.Count -eq 0 -or $selectableVisibleIndices.Count -eq 0) {
        return
    }

    if (-not ($selectableVisibleIndices -contains $MenuState.Index)) {
        return
    }

    $baseRow = [int]$menu.RenderState.FirstItemRow
    $cursorOffset = [int]$script:AppState.GlobalCursorRowOffset
    if ($menu.ContainsKey('CursorOffset')) {
        $cursorOffset += [int]$menu.CursorOffset
    }
    $currentVisibleIndex = $MenuState.Index - $MenuState.ScrollOffset
    if ($currentVisibleIndex -ge 0 -and $currentVisibleIndex -lt $menu.RenderState.MaxVisibleItems) {
        Draw-SelectionMarker -Row ($baseRow + $currentVisibleIndex + $cursorOffset) -Character (Get-BlinkCharacter)
    }
    [Console]::SetCursorPosition(0, [Math]::Min([Console]::BufferHeight - 1, $menu.RenderState.FooterRow))
}

function Redraw-MenuViewport {
    param(
        [Parameter(Mandatory)]
        [pscustomobject]$MenuState
    )

    $menu = $MenuState.Menu
    if (-not $menu.RenderState) {
        return
    }

    $bufferHeight = [Console]::BufferHeight
    if ($bufferHeight -le 0) {
        return
    }

    $renderRows = @(
        [int]$menu.RenderState.FirstItemRow
        [int]$menu.RenderState.NotificationRow
        [int]$menu.RenderState.HelpRow1
        [int]$menu.RenderState.HelpRow2
        [int]$menu.RenderState.FooterRow
    )
    $maxRenderRow = ($renderRows | Measure-Object -Maximum).Maximum
    if ($maxRenderRow -ge $bufferHeight) {
        Show-Menu -MenuState $MenuState
        return
    }

    $firstItemRow = [int]$menu.RenderState.FirstItemRow
    $maxVisibleItems = [int]$menu.RenderState.MaxVisibleItems
    $windowWidth = [int]$menu.RenderState.LeftPaneWidth
    $notificationRow = [int]$menu.RenderState.NotificationRow
    $helpRow1 = [int]$menu.RenderState.HelpRow1
    $helpRow2 = [int]$menu.RenderState.HelpRow2
    $visibleIndices = @($menu.RenderState.VisibleIndices)

    $endIndex = [Math]::Min($visibleIndices.Count, $MenuState.ScrollOffset + $maxVisibleItems)
    for ($i = $MenuState.ScrollOffset; $i -lt $endIndex; $i++) {
        $row = $firstItemRow + ($i - $MenuState.ScrollOffset)
        [Console]::SetCursorPosition(0, $row)

        $item = $menu.Items[[int]$visibleIndices[$i]]
        $line = (Get-MenuDisplayLine -Item $item -Menu $menu -MaxWidth $windowWidth).PadRight($windowWidth)
        [Console]::Write($line)
    }

    $visibleCount = $endIndex - $MenuState.ScrollOffset
    for ($offset = $visibleCount; $offset -lt $maxVisibleItems; $offset++) {
        $row = $firstItemRow + $offset
        [Console]::SetCursorPosition(0, $row)
        [Console]::Write((' ' * $windowWidth))
    }

    $spacerRow = $firstItemRow + $maxVisibleItems
    if ($spacerRow -lt [Console]::BufferHeight) {
        [Console]::SetCursorPosition(0, $spacerRow)
        [Console]::Write((' ' * $windowWidth))
    }

    [Console]::SetCursorPosition(0, $notificationRow)
    [Console]::Write((Get-TuiNotificationLine -Width $windowWidth))
    [Console]::SetCursorPosition(0, $helpRow1)
    [Console]::Write("Up/Down: Move   Enter/Right: Select   Backspace/Left: Back".PadRight($windowWidth))
    [Console]::SetCursorPosition(0, $helpRow2)
    [Console]::Write("Ctrl+T: Terminal   Ctrl+N: New/Paste   Ctrl+Y: Copy   I: Info   Esc/Q: Quit".PadRight($windowWidth))

    Render-InfoPane -MenuState $MenuState
    Render-AsciiBoard -MenuState $MenuState
    Refresh-BlinkCursor -MenuState $MenuState
}

function Show-Menu {
    param(
        [Parameter(Mandatory)]
        [pscustomobject]$MenuState
    )

    $menu = $MenuState.Menu
    $selectedIndex = $MenuState.Index
    $visibleIndices = Get-VisibleMenuIndices -Menu $menu
    $selectableVisibleIndices = Get-SelectableVisibleIndices -Menu $menu

    Clear-Host
    Set-TuiTheme
    Write-HeaderBlock
    Write-Host "=== $($Menu.Title) ==="
    Write-Host
    if ($menu.Path) {
        Write-CenteredLine -Line ("PATH: {0}" -f $menu.Path) -WindowWidth ([Console]::WindowWidth)
        Write-Host
    }

    $globalPadding = [Math]::Max(0, [int]$script:AppState.GlobalMenuTopPadding)
    $localPadding = 0
    if ($menu.ContainsKey('TopPadding')) {
        $localPadding = [Math]::Max(0, [int]$menu.TopPadding)
    }
    $totalPadding = $globalPadding + $localPadding
    for ($pad = 0; $pad -lt $totalPadding; $pad++) {
        Write-Host
    }

    $firstItemRow = [Console]::CursorTop
    $windowHeight = [Console]::WindowHeight
    $layout = Get-MenuLayout -MenuState $MenuState
    $windowWidth = [int]$layout.LeftPaneWidth
    $footerLines = 3
    $maxVisibleItems = [Math]::Max(1, $windowHeight - $firstItemRow - ($footerLines + 1))
    $notificationRow = $firstItemRow + $maxVisibleItems + 1
    $helpRow1 = $notificationRow + 1
    $helpRow2 = $helpRow1 + 1
    if ($helpRow2 -ge $windowHeight) {
        $helpRow1 = $windowHeight - 2
        $helpRow2 = $helpRow1 + 1
        $notificationRow = $helpRow1 - 1
        $maxVisibleItems = [Math]::Max(1, $notificationRow - $firstItemRow - 1)
    }

    if ($visibleIndices.Count -eq 0) {
        $selectedIndex = 0
        $MenuState.Index = 0
        $MenuState.ScrollOffset = 0
    }
    elseif ($selectableVisibleIndices.Count -eq 0) {
        $selectedIndex = 0
        $MenuState.Index = 0
        $MenuState.ScrollOffset = 0
    }
    elseif ($selectedIndex -gt ($visibleIndices.Count - 1)) {
        $selectedIndex = [int]$selectableVisibleIndices[$selectableVisibleIndices.Count - 1]
        $MenuState.Index = $selectedIndex
    }
    elseif (-not ($selectableVisibleIndices -contains $selectedIndex)) {
        $selectedIndex = [int]$selectableVisibleIndices[0]
        $MenuState.Index = $selectedIndex
    }

    if ($selectedIndex -lt $MenuState.ScrollOffset) {
        $MenuState.ScrollOffset = $selectedIndex
    }
    elseif ($selectedIndex -ge ($MenuState.ScrollOffset + $maxVisibleItems)) {
        $MenuState.ScrollOffset = $selectedIndex - $maxVisibleItems + 1
    }

    $endIndex = [Math]::Min($visibleIndices.Count, $MenuState.ScrollOffset + $maxVisibleItems)
    for ($i = $MenuState.ScrollOffset; $i -lt $endIndex; $i++) {
        $item = $menu.Items[[int]$visibleIndices[$i]]
        Write-Host ((Get-MenuDisplayLine -Item $item -Menu $menu -MaxWidth $windowWidth).PadRight($windowWidth))
    }

    $visibleCount = $endIndex - $MenuState.ScrollOffset
    for ($i = $visibleCount; $i -lt $maxVisibleItems; $i++) {
        $row = $firstItemRow + $i
        [Console]::SetCursorPosition(0, $row)
        [Console]::Write((' ' * $windowWidth))
    }

    $spacerRow = $firstItemRow + $maxVisibleItems
    if ($spacerRow -lt [Console]::BufferHeight) {
        [Console]::SetCursorPosition(0, $spacerRow)
        [Console]::Write((' ' * $windowWidth))
    }
    [Console]::SetCursorPosition(0, $notificationRow)
    [Console]::Write((Get-TuiNotificationLine -Width $windowWidth))
    [Console]::SetCursorPosition(0, $helpRow1)
    [Console]::Write("Up/Down: Move   Enter/Right: Select   Backspace/Left: Back".PadRight($windowWidth))
    [Console]::SetCursorPosition(0, $helpRow2)
    [Console]::Write("Ctrl+T: Terminal   Ctrl+N: New/Paste   Ctrl+Y: Copy   I: Info   Esc/Q: Quit".PadRight($windowWidth))
    $footerRow = [Math]::Min([Console]::BufferHeight - 1, $helpRow2 + 1)
    [Console]::SetCursorPosition(0, $footerRow)

    $menu.RenderState = @{
        FirstItemRow = $firstItemRow
        FooterRow = $footerRow
        MaxVisibleItems = $maxVisibleItems
        WindowWidth = [int]$layout.WindowWidth
        LeftPaneWidth = [int]$layout.LeftPaneWidth
        InfoPaneWidth = [int]$layout.InfoPaneWidth
        InfoPaneLeft = [int]$layout.InfoPaneLeft
        InfoVisible = [bool]$layout.InfoVisible
        InfoOverlay = [bool]$layout.InfoOverlay
        InfoPaneBottom = ($firstItemRow - 1)
        BoardVisible = [bool]$layout.BoardVisible
        BoardPaneWidth = [int]$layout.BoardPaneWidth
        BoardPaneLeft = [int]$layout.BoardPaneLeft
        NotificationRow = $notificationRow
        HelpRow1 = $helpRow1
        HelpRow2 = $helpRow2
        VisibleIndices = @($visibleIndices)
        SelectableVisibleIndices = @($selectableVisibleIndices)
    }

    Render-InfoPane -MenuState $MenuState
    Render-AsciiBoard -MenuState $MenuState
    if ($selectableVisibleIndices.Count -gt 0) {
        Refresh-BlinkCursor -MenuState $MenuState
    }
}

function Read-MenuKey {
    return [Console]::ReadKey($true)
}

function Show-Message {
    param(
        [Parameter(Mandatory)]
        [string]$Message
    )

    if ($script:AppState -and $script:AppState.ContainsKey('MenuStack') -and $script:AppState.MenuStack.Count -gt 0) {
        Set-TuiNotification -Message $Message
        return
    }

    Clear-Host
    Set-TuiTheme
    Set-CursorVisibility -Visible $false
    Write-HeaderBlock
    Write-Host '=== Message ==='
    Write-Host
    Write-Host $Message
    Write-Host
    Write-Host 'Press Enter to continue...'

    while ($true) {
        $key = [Console]::ReadKey($true)
        if ($key.Key -eq 'Enter' -or $key.Key -eq 'Escape') {
            break
        }
    }
}

function Prompt-ForInput {
    param(
        [Parameter(Mandatory)]
        [string]$Title,

        [Parameter(Mandatory)]
        [string]$Prompt
    )

    Clear-Host
    Set-TuiTheme
    Set-CursorVisibility -Visible $false
    Write-HeaderBlock
    Write-Host "=== $Title ==="
    Write-Host
    Write-Host $Prompt
    Write-Host

    $promptLabel = '> '
    $input = ''
    $cursorIndex = 0
    $inputRow = [Console]::CursorTop
    $inputCol = $promptLabel.Length
    $windowWidth = [Console]::WindowWidth
    $lastBlink = Get-Date
    $blinkIndex = [int]$script:AppState.BlinkFrameIndex
    $blinkDirection = [int]$script:AppState.BlinkDirection
    $blinkChar = [string]$script:AppState.BlinkFrames[$blinkIndex]

    function Write-TuiPromptInputLine {
        param(
            [string]$PromptText,
            [string]$Value,
            [int]$CursorPosition,
            [string]$CursorCharacter,
            [int]$Width
        )

        $safeCursorPosition = [Math]::Max(0, [Math]::Min($CursorPosition, $Value.Length))
        $displayValue = $Value.Insert($safeCursorPosition, $CursorCharacter)
        $line = ($PromptText + $displayValue)
        if ($line.Length -gt $Width) {
            $line = $line.Substring(0, $Width)
        }
        elseif ($line.Length -lt $Width) {
            $line = $line.PadRight($Width)
        }

        [Console]::SetCursorPosition(0, $inputRow)
        [Console]::Write($line)
    }

    Write-TuiPromptInputLine -PromptText $promptLabel -Value $input -CursorPosition $cursorIndex -CursorCharacter $blinkChar -Width $windowWidth

    while ($true) {
        if ([Console]::KeyAvailable) {
            $key = [Console]::ReadKey($true)
            switch ($key.Key) {
                'Enter' {
                    [Console]::SetCursorPosition(0, $inputRow + 1)
                    return $input
                }
                'Escape' {
                    [Console]::SetCursorPosition(0, $inputRow + 1)
                    return ''
                }
                'Backspace' {
                    if ($cursorIndex -gt 0) {
                        $input = $input.Remove($cursorIndex - 1, 1)
                        $cursorIndex--
                    }
                }
                'Delete' {
                    if ($cursorIndex -lt $input.Length) {
                        $input = $input.Remove($cursorIndex, 1)
                    }
                }
                'LeftArrow' {
                    if ($cursorIndex -gt 0) {
                        $cursorIndex--
                    }
                }
                'RightArrow' {
                    if ($cursorIndex -lt $input.Length) {
                        $cursorIndex++
                    }
                }
                'Home' {
                    $cursorIndex = 0
                }
                'End' {
                    $cursorIndex = $input.Length
                }
                default {
                    if (-not [char]::IsControl($key.KeyChar)) {
                        $input = $input.Insert($cursorIndex, [string]$key.KeyChar)
                        $cursorIndex++
                    }
                }
            }

            Write-TuiPromptInputLine -PromptText $promptLabel -Value $input -CursorPosition $cursorIndex -CursorCharacter $blinkChar -Width $windowWidth
            $lastBlink = Get-Date
            continue
        }

        $now = Get-Date
        if ((($now - $lastBlink).TotalMilliseconds) -ge $script:AppState.BlinkIntervalMs) {
            $nextIndex = $blinkIndex + $blinkDirection
            $maxIndex = $script:AppState.BlinkFrames.Count - 1

            if ($nextIndex -gt $maxIndex) {
                $blinkDirection = -1
                $nextIndex = $maxIndex - 1
            }
            elseif ($nextIndex -lt 0) {
                $blinkDirection = 1
                $nextIndex = 1
            }

            $blinkIndex = $nextIndex
            $blinkChar = [string]$script:AppState.BlinkFrames[$blinkIndex]
            Write-TuiPromptInputLine -PromptText $promptLabel -Value $input -CursorPosition $cursorIndex -CursorCharacter $blinkChar -Width $windowWidth
            $lastBlink = $now
        }

        Start-Sleep -Milliseconds 20
    }
}

function Prompt-ForSide {
    param(
        [string]$Title = 'Choose Screen',

        [string]$Prompt = 'Choose where to open it:'
    )

    Set-CursorVisibility -Visible $true
    Clear-Host
    Set-TuiTheme
    Write-HeaderBlock
    Write-Host "=== $Title ==="
    Write-Host
    Write-Host $Prompt
    Write-Host 'Left (L or Left Arrow)  |  Right (R or Right Arrow)  |  Esc to cancel'
    Write-Host

    while ($true) {
        $key = [Console]::ReadKey($true)
        if ($key.Key -eq 'Escape') {
            Set-CursorVisibility -Visible $false
            return $null
        }
        if ($key.Key -eq 'LeftArrow' -or $key.KeyChar -eq 'l' -or $key.KeyChar -eq 'L') {
            Set-CursorVisibility -Visible $false
            return 'Left'
        }
        if ($key.Key -eq 'RightArrow' -or $key.KeyChar -eq 'r' -or $key.KeyChar -eq 'R') {
            Set-CursorVisibility -Visible $false
            return 'Right'
        }
    }
}
