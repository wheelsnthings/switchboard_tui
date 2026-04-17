Add-Type -AssemblyName System.Windows.Forms

Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;

public static class TuiWindowNative
{
    [DllImport("kernel32.dll")]
    public static extern IntPtr GetConsoleWindow();

    [DllImport("user32.dll")]
    public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);

    [DllImport("user32.dll")]
    public static extern IntPtr GetForegroundWindow();

    [DllImport("user32.dll")]
    public static extern bool MoveWindow(IntPtr hWnd, int X, int Y, int nWidth, int nHeight, bool bRepaint);

    [DllImport("user32.dll")]
    public static extern bool SetForegroundWindow(IntPtr hWnd);

    [DllImport("user32.dll")]
    public static extern bool BringWindowToTop(IntPtr hWnd);

    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern int GetWindowText(IntPtr hWnd, System.Text.StringBuilder text, int maxCount);

    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern int GetWindowTextLength(IntPtr hWnd);
}
"@

function Get-OrderedScreens {
    return [System.Windows.Forms.Screen]::AllScreens | Sort-Object `
        @{ Expression = { $_.Bounds.X } }, `
        @{ Expression = { $_.Bounds.Y } }
}

function Get-PreferredTuiScreen {
    $screens = @(Get-OrderedScreens)
    if ($screens.Count -eq 0) {
        return $null
    }

    if ($screens.Count -eq 1) {
        return $screens[0]
    }

    if ($screens.Count -eq 2) {
        return $screens[0]
    }

    return $screens[[math]::Floor($screens.Count / 2)]
}

function Get-LeftScreen {
    param(
        [Parameter(Mandatory)]
        $ReferenceScreen
    )

    $referenceCenterX = $ReferenceScreen.Bounds.X + ($ReferenceScreen.Bounds.Width / 2)
    $screensToLeft = @(Get-OrderedScreens | Where-Object {
        ($_.Bounds.X + ($_.Bounds.Width / 2)) -lt $referenceCenterX
    })

    if ($screensToLeft.Count -gt 0) {
        return $screensToLeft[$screensToLeft.Count - 1]
    }

    return $null
}

function Get-RightScreen {
    param(
        [Parameter(Mandatory)]
        $ReferenceScreen
    )

    $referenceCenterX = $ReferenceScreen.Bounds.X + ($ReferenceScreen.Bounds.Width / 2)
    $screensToRight = @(Get-OrderedScreens | Where-Object {
        ($_.Bounds.X + ($_.Bounds.Width / 2)) -gt $referenceCenterX
    })

    if ($screensToRight.Count -gt 0) {
        return $screensToRight[0]
    }

    return $null
}

function Get-ProcessWindowHandle {
    param(
        [Parameter(Mandatory)]
        [System.Diagnostics.Process]$Process
    )

    $Process.Refresh()
    if ($null -eq $Process.MainWindowHandle) {
        return [IntPtr]::Zero
    }

    return [IntPtr]$Process.MainWindowHandle
}

function Get-TuiWindowHandle {
    $handle = [TuiWindowNative]::GetForegroundWindow()
    if ($handle -eq [IntPtr]::Zero) {
        $handle = [TuiWindowNative]::GetConsoleWindow()
    }

    return $handle
}

function Set-TuiWindowTitle {
    param(
        [string]$Title = 'Switchboard'
    )

    try {
        $host.UI.RawUI.WindowTitle = $Title
        if ($script:AppState) {
            $script:AppState.WindowTitle = $Title
        }
    }
    catch {
        # Ignore hosts that do not allow title updates.
    }
}

function Get-WindowTitle {
    param(
        [Parameter(Mandatory)]
        [IntPtr]$WindowHandle
    )

    if ($WindowHandle -eq [IntPtr]::Zero) {
        return ''
    }

    $length = [TuiWindowNative]::GetWindowTextLength($WindowHandle)
    if ($length -le 0) {
        return ''
    }

    $builder = New-Object System.Text.StringBuilder ($length + 1)
    [void][TuiWindowNative]::GetWindowText($WindowHandle, $builder, $builder.Capacity)
    return $builder.ToString()
}

function Test-TuiWindowActive {
    $foregroundHandle = [TuiWindowNative]::GetForegroundWindow()
    if ($foregroundHandle -eq [IntPtr]::Zero) {
        return $false
    }

    $knownWindowHandle = [IntPtr]::Zero
    if ($script:AppState -and $script:AppState.ContainsKey('WindowHandle')) {
        $knownWindowHandle = [IntPtr]$script:AppState.WindowHandle
    }

    if ($knownWindowHandle -ne [IntPtr]::Zero) {
        return ($foregroundHandle -eq $knownWindowHandle)
    }

    $expectedTitle = ''
    if ($script:AppState -and $script:AppState.ContainsKey('WindowTitle')) {
        $expectedTitle = [string]$script:AppState.WindowTitle
    }
    if ([string]::IsNullOrWhiteSpace($expectedTitle)) {
        try {
            $expectedTitle = [string]$host.UI.RawUI.WindowTitle
        }
        catch {
            $expectedTitle = ''
        }
    }

    if (-not [string]::IsNullOrWhiteSpace($expectedTitle)) {
        $foregroundTitle = Get-WindowTitle -WindowHandle $foregroundHandle
        if (-not [string]::IsNullOrWhiteSpace($foregroundTitle)) {
            return ($foregroundTitle -eq $expectedTitle)
        }
    }

    $consoleHandle = [TuiWindowNative]::GetConsoleWindow()
    if ($consoleHandle -eq [IntPtr]::Zero) {
        return $false
    }

    return ($foregroundHandle -eq $consoleHandle)
}

function Move-WindowToScreen {
    param(
        [Parameter(Mandatory)]
        [IntPtr]$WindowHandle,

        [Parameter(Mandatory)]
        $Screen
    )

    if ($WindowHandle -eq [IntPtr]::Zero -or $null -eq $Screen) {
        return
    }

    [void][TuiWindowNative]::ShowWindow($WindowHandle, 9)
    [void][TuiWindowNative]::MoveWindow(
        $WindowHandle,
        $Screen.Bounds.X,
        $Screen.Bounds.Y,
        $Screen.Bounds.Width,
        $Screen.Bounds.Height,
        $true
    )
    [void][TuiWindowNative]::ShowWindow($WindowHandle, 3)
}

function Ensure-WindowInFront {
    param(
        [Parameter(Mandatory)]
        [IntPtr]$WindowHandle,

        [int]$RetryMilliseconds = 2500
    )

    $deadline = (Get-Date).AddMilliseconds($RetryMilliseconds)
    while ((Get-Date) -lt $deadline) {
        if ($WindowHandle -ne [IntPtr]::Zero) {
            [void][TuiWindowNative]::BringWindowToTop($WindowHandle)
            [void][TuiWindowNative]::SetForegroundWindow($WindowHandle)
        }
        Start-Sleep -Milliseconds 150
    }
}

function Set-TuiWindowPlacement {
    $screen = Get-PreferredTuiScreen
    if ($null -eq $screen) {
        return
    }

    $windowHandle = [IntPtr]::Zero
    for ($attempt = 0; $attempt -lt 12; $attempt++) {
        $windowHandle = Get-TuiWindowHandle
        if ($windowHandle -ne [IntPtr]::Zero) {
            break
        }
        Start-Sleep -Milliseconds 150
    }

    if ($windowHandle -eq [IntPtr]::Zero) {
        return
    }

    if ($script:AppState) {
        $script:AppState.WindowHandle = $windowHandle
    }

    Move-WindowToScreen -WindowHandle $windowHandle -Screen $screen
    Ensure-WindowInFront -WindowHandle $windowHandle
}
