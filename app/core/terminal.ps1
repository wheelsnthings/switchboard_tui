function Wait-ForNewTerminalWindow {
    param(
        [int[]]$ExistingProcessIds = @(),
        [int]$TimeoutMilliseconds = 8000
    )

    $deadline = (Get-Date).AddMilliseconds($TimeoutMilliseconds)

    while ((Get-Date) -lt $deadline) {
        $candidate = Get-Process -Name 'WindowsTerminal' -ErrorAction SilentlyContinue |
            Where-Object { $_.Id -notin $ExistingProcessIds } |
            Sort-Object StartTime -Descending |
            Select-Object -First 1

        if ($null -ne $candidate) {
            $handle = Get-ProcessWindowHandle -Process $candidate
            if ($handle -ne [IntPtr]::Zero) {
                return [pscustomobject]@{
                    Process = $candidate
                    Handle = $handle
                }
            }
        }

        Start-Sleep -Milliseconds 150
    }

    return $null
}

function Get-TerminalTargetScreen {
    param(
        [string]$Title = 'Open Terminal',

        [string]$Prompt = 'Choose where to open the terminal:'
    )

    $anchorScreen = Get-PreferredTuiScreen
    if ($null -eq $anchorScreen) {
        return $null
    }

    $leftScreen = Get-LeftScreen -ReferenceScreen $anchorScreen
    $rightScreen = Get-RightScreen -ReferenceScreen $anchorScreen

    if ($null -eq $leftScreen -and $null -eq $rightScreen) {
        return $anchorScreen
    }

    $side = Prompt-ForSide -Title $Title -Prompt $Prompt
    if ($null -eq $side) {
        return $null
    }

    if ($side -eq 'Left') {
        if ($null -ne $leftScreen) {
            return $leftScreen
        }

        Show-Message -Message 'No left screen is available.'
        return $null
    }

    if ($null -ne $rightScreen) {
        return $rightScreen
    }

    Show-Message -Message 'No right screen is available.'
    return $null
}

function Start-GreenTerminalWindowOnScreen {
    param(
        [Parameter(Mandatory)]
        [string]$StartupCommand,

        [Parameter(Mandatory)]
        $Screen
    )

    $encodedStartupCommand = [Convert]::ToBase64String(
        [System.Text.Encoding]::Unicode.GetBytes($StartupCommand)
    )

    $wtCommand = Get-Command wt.exe -ErrorAction SilentlyContinue
    $windowHandle = [IntPtr]::Zero
    $launchAttempted = $false

    if ($null -ne $wtCommand) {
        $existingProcessIds = @((Get-Process -Name 'WindowsTerminal' -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Id))
        $screenPosition = '{0},{1}' -f $Screen.Bounds.X, $Screen.Bounds.Y
        Start-Process -FilePath $wtCommand.Source -ArgumentList @(
            '-w'
            'new'
            '--pos'
            $screenPosition
            '-f'
            '-M'
            'powershell.exe'
            '-NoLogo'
            '-NoProfile'
            '-NoExit'
            '-EncodedCommand'
            $encodedStartupCommand
        ) | Out-Null
        $launchAttempted = $true

        $terminalWindow = Wait-ForNewTerminalWindow -ExistingProcessIds $existingProcessIds
        if ($null -eq $terminalWindow) {
            return $launchAttempted
        }

        $windowHandle = [IntPtr]$terminalWindow.Handle
    }
    else {
        $process = Start-Process -FilePath 'powershell.exe' -ArgumentList @(
            '-NoExit'
            '-NoLogo'
            '-NoProfile'
            '-EncodedCommand'
            $encodedStartupCommand
        ) -WindowStyle Maximized -PassThru
        $launchAttempted = $true

        for ($attempt = 0; $attempt -lt 40; $attempt++) {
            Start-Sleep -Milliseconds 150
            $windowHandle = Get-ProcessWindowHandle -Process $process
            if ($windowHandle -ne [IntPtr]::Zero) {
                break
            }
        }
    }

    if ($windowHandle -eq [IntPtr]::Zero) {
        return $launchAttempted
    }

    for ($attempt = 0; $attempt -lt 8; $attempt++) {
        Move-WindowToScreen -WindowHandle $windowHandle -Screen $Screen
        Start-Sleep -Milliseconds 120
    }
    Ensure-WindowInFront -WindowHandle $windowHandle
    return $true
}

function Start-PlatformTerminalAtPath {
    param(
        [Parameter(Mandatory)]
        [string]$Path,

        [string]$Title = 'Open Terminal',

        [string]$Prompt = 'Choose where to open the terminal:'
    )

    if (-not (Test-Path -LiteralPath $Path -PathType Container)) {
        Show-Message -Message "Path not found: $Path"
        return $false
    }

    $targetScreen = Get-TerminalTargetScreen -Title $Title -Prompt $Prompt
    if ($null -eq $targetScreen) {
        return $false
    }

    $escapedPath = $Path.Replace("'", "''")
    $startupCommand = "& { " +
        "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; " +
        '$host.UI.RawUI.ForegroundColor = ''Green''; ' +
        '$host.UI.RawUI.BackgroundColor = ''Black''; ' +
        "[Console]::ForegroundColor = [System.ConsoleColor]::Green; " +
        "[Console]::BackgroundColor = [System.ConsoleColor]::Black; " +
        "Clear-Host; " +
        "Set-Location -LiteralPath '$escapedPath' }"

    return (Start-GreenTerminalWindowOnScreen -StartupCommand $startupCommand -Screen $targetScreen)
}

function Start-PlatformTerminalCommand {
    param(
        [Parameter(Mandatory)]
        [string]$StartupCommand,

        [string]$Title = 'Open Terminal',

        [string]$Prompt = 'Choose where to open the terminal:'
    )

    $targetScreen = Get-TerminalTargetScreen -Title $Title -Prompt $Prompt
    if ($null -eq $targetScreen) {
        return $false
    }

    return (Start-GreenTerminalWindowOnScreen -StartupCommand $StartupCommand -Screen $targetScreen)
}
