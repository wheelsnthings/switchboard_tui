Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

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

    [DllImport("user32.dll")]
    public static extern bool SetWindowPos(IntPtr hWnd, IntPtr hWndInsertAfter, int X, int Y, int cx, int cy, uint uFlags);

    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern int GetWindowText(IntPtr hWnd, System.Text.StringBuilder text, int maxCount);

    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern int GetWindowTextLength(IntPtr hWnd);

    [DllImport("shell32.dll")]
    public static extern uint SHAppBarMessage(uint dwMessage, ref APPBARDATA pData);
}

[StructLayout(LayoutKind.Sequential)]
public struct APPBARDATA
{
    public uint cbSize;
    public IntPtr hWnd;
    public uint uCallbackMessage;
    public uint uEdge;
    public RECT rc;
    public int lParam;
}

[StructLayout(LayoutKind.Sequential)]
public struct RECT
{
    public int left;
    public int top;
    public int right;
    public int bottom;
}
"@

$script:AbmGetState = 0x00000004
$script:AbmSetState = 0x0000000A
$script:AbsAutoHide = 0x00000001
$script:AbsAlwaysOnTop = 0x00000002
$script:HwndTopMost = [IntPtr](-1)
$script:HwndNoTopMost = [IntPtr](-2)
$script:SwpNoMove = 0x0002
$script:SwpNoSize = 0x0001
$script:SwpShowWindow = 0x0040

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

function Get-AppBarData {
    $data = New-Object APPBARDATA
    $data.cbSize = [System.Runtime.InteropServices.Marshal]::SizeOf($data)
    return $data
}

function Get-TaskbarAutoHideEnabled {
    $data = Get-AppBarData
    $state = [TuiWindowNative]::SHAppBarMessage($script:AbmGetState, [ref]$data)
    return (($state -band $script:AbsAutoHide) -ne 0)
}

function Set-TaskbarAutoHideEnabled {
    param(
        [Parameter(Mandatory)]
        [bool]$Enabled
    )

    $data = Get-AppBarData
    if ($Enabled) {
        $data.lParam = $script:AbsAutoHide
    }
    else {
        $data.lParam = $script:AbsAlwaysOnTop
    }

    [void][TuiWindowNative]::SHAppBarMessage($script:AbmSetState, [ref]$data)
}

function Set-WindowTopMost {
    param(
        [Parameter(Mandatory)]
        [IntPtr]$WindowHandle,

        [Parameter(Mandatory)]
        [bool]$Enabled
    )

    if ($WindowHandle -eq [IntPtr]::Zero) {
        return
    }

    $insertAfter = if ($Enabled) { $script:HwndTopMost } else { $script:HwndNoTopMost }
    [void][TuiWindowNative]::SetWindowPos(
        $WindowHandle,
        $insertAfter,
        0,
        0,
        0,
        0,
        ($script:SwpNoMove -bor $script:SwpNoSize -bor $script:SwpShowWindow)
    )
}

function Get-KioskBlankScreenProcesses {
    if (-not $script:AppState) {
        return @{}
    }

    if (-not $script:AppState.ContainsKey('KioskBlankScreenProcesses') -or $null -eq $script:AppState.KioskBlankScreenProcesses) {
        $script:AppState.KioskBlankScreenProcesses = @{}
    }

    return $script:AppState.KioskBlankScreenProcesses
}

function Get-KioskOverlayScriptPath {
    return (Join-Path (Get-PlatformRoot) 'app\tools\kiosk-overlay.ps1')
}

function Stop-OrphanedKioskOverlayProcesses {
    $overlayScriptPath = Get-KioskOverlayScriptPath
    if (-not (Test-Path -LiteralPath $overlayScriptPath -PathType Leaf)) {
        return
    }

    $normalizedOverlayPath = [System.IO.Path]::GetFullPath($overlayScriptPath).ToLowerInvariant()
    $targets = @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object {
        $_.Name -ieq 'powershell.exe' -and
        -not [string]::IsNullOrWhiteSpace($_.CommandLine) -and
        ($_.CommandLine.ToLowerInvariant().Contains($normalizedOverlayPath))
    })

    foreach ($target in $targets) {
        try {
            Stop-Process -Id $target.ProcessId -Force -ErrorAction SilentlyContinue
        }
        catch {
            # Ignore failures while cleaning up orphan overlay processes.
        }
    }
}

function Start-BlankScreenForMonitor {
    param(
        [Parameter(Mandatory)]
        $Screen,

        [bool]$TopMost = $true
    )

    $processes = Get-KioskBlankScreenProcesses
    if ($processes.ContainsKey($Screen.DeviceName)) {
        return
    }

    $overlayScript = @'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class OverlayNativeMethods {
    [DllImport("user32.dll")]
    public static extern bool SetWindowPos(IntPtr hWnd, IntPtr hWndInsertAfter, int X, int Y, int cx, int cy, uint uFlags);
}
"@

[System.Windows.Forms.Application]::EnableVisualStyles()
$form = New-Object System.Windows.Forms.Form
$form.BackColor = [System.Drawing.Color]::Black
$form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::None
$form.StartPosition = [System.Windows.Forms.FormStartPosition]::Manual
$form.Location = New-Object System.Drawing.Point(__X__, __Y__)
$form.Size = New-Object System.Drawing.Size(__W__, __H__)
$form.WindowState = [System.Windows.Forms.FormWindowState]::Normal
$form.TopMost = __TOPMOST__
$form.ShowInTaskbar = $false
$form.ControlBox = $false
$form.Text = ''
$form.Add_Shown({
    $HWND_BOTTOM = [IntPtr]1
    $SWP_NOMOVE = 0x0002
    $SWP_NOSIZE = 0x0001
    [void][OverlayNativeMethods]::SetWindowPos($form.Handle, $HWND_BOTTOM, 0, 0, 0, 0, ($SWP_NOMOVE -bor $SWP_NOSIZE))
})
[System.Windows.Forms.Application]::Run($form)
'@

    $overlayScript = $overlayScript.Replace('__X__', [string]$Screen.Bounds.X)
    $overlayScript = $overlayScript.Replace('__Y__', [string]$Screen.Bounds.Y)
    $overlayScript = $overlayScript.Replace('__W__', [string]$Screen.Bounds.Width)
    $overlayScript = $overlayScript.Replace('__H__', [string]$Screen.Bounds.Height)
    $overlayScript = $overlayScript.Replace('__TOPMOST__', ('$' + $TopMost.ToString().ToLowerInvariant()))

    $encodedCommand = [Convert]::ToBase64String(
        [System.Text.Encoding]::Unicode.GetBytes($overlayScript)
    )

    $process = Start-Process -FilePath 'powershell.exe' -ArgumentList @(
        '-NoLogo'
        '-NoProfile'
        '-STA'
        '-WindowStyle', 'Hidden'
        '-EncodedCommand', $encodedCommand
    ) -PassThru

    $processes[$Screen.DeviceName] = $process
}

function Stop-BlankScreenForMonitor {
    param(
        [Parameter(Mandatory)]
        [string]$DeviceName
    )

    $processes = Get-KioskBlankScreenProcesses
    if (-not $processes.ContainsKey($DeviceName)) {
        return
    }

    $process = $processes[$DeviceName]
    if ($null -ne $process) {
        try {
            if (-not $process.HasExited) {
                Stop-Process -Id $process.Id -Force -ErrorAction SilentlyContinue
            }
        }
        catch {
            # Ignore cleanup failures for overlay windows.
        }
    }

    $processes.Remove($DeviceName)
}

function Start-BlankOtherScreens {
    param(
        [Parameter(Mandatory)]
        $CenterScreen
    )

    $leftScreen = Get-LeftScreen -ReferenceScreen $CenterScreen
    $rightScreen = Get-RightScreen -ReferenceScreen $CenterScreen
    $otherScreens = @(Get-OrderedScreens | Where-Object { $_.DeviceName -ne $CenterScreen.DeviceName })
    foreach ($screen in $otherScreens) {
        $isLeftScreen = ($null -ne $leftScreen -and $screen.DeviceName -eq $leftScreen.DeviceName)
        $isRightScreen = ($null -ne $rightScreen -and $screen.DeviceName -eq $rightScreen.DeviceName)
        $topMost = -not ($isLeftScreen -or $isRightScreen)
        Start-BlankScreenForMonitor -Screen $screen -TopMost $topMost
    }
}

function Stop-BlankOtherScreens {
    $processes = Get-KioskBlankScreenProcesses
    foreach ($deviceName in @($processes.Keys)) {
        Stop-BlankScreenForMonitor -DeviceName $deviceName
    }

    Stop-OrphanedKioskOverlayProcesses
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

function Enter-TuiKioskMode {
    if (-not $script:AppState) {
        return
    }

    if ([bool]$script:AppState.KioskApplied) {
        return
    }

    $windowHandle = [IntPtr]::Zero
    if ($script:AppState.ContainsKey('WindowHandle')) {
        $windowHandle = [IntPtr]$script:AppState.WindowHandle
    }
    if ($windowHandle -eq [IntPtr]::Zero) {
        $windowHandle = Get-TuiWindowHandle
        if ($windowHandle -ne [IntPtr]::Zero) {
            $script:AppState.WindowHandle = $windowHandle
        }
    }

    Stop-OrphanedKioskOverlayProcesses

    $screen = Get-PreferredTuiScreen
    $script:AppState.KioskOriginalTaskbarAutoHide = Get-TaskbarAutoHideEnabled
    $script:AppState.KioskOriginalTaskbarAutoHideKnown = $true

    Set-TaskbarAutoHideEnabled -Enabled $true
    if ($null -ne $screen) {
        Start-BlankOtherScreens -CenterScreen $screen
    }
    if ($windowHandle -ne [IntPtr]::Zero) {
        if ($null -ne $screen) {
            Move-WindowToScreen -WindowHandle $windowHandle -Screen $screen
        }
        Set-WindowTopMost -WindowHandle $windowHandle -Enabled $true
        Ensure-WindowInFront -WindowHandle $windowHandle -RetryMilliseconds 800
    }

    $script:AppState.KioskApplied = $true
}

function Exit-TuiKioskMode {
    if (-not $script:AppState) {
        return
    }

    $windowHandle = [IntPtr]::Zero
    if ($script:AppState.ContainsKey('WindowHandle')) {
        $windowHandle = [IntPtr]$script:AppState.WindowHandle
    }

    Stop-BlankOtherScreens

    if ([bool]$script:AppState.KioskOriginalTaskbarAutoHideKnown) {
        Set-TaskbarAutoHideEnabled -Enabled ([bool]$script:AppState.KioskOriginalTaskbarAutoHide)
    }

    if ($windowHandle -ne [IntPtr]::Zero) {
        Set-WindowTopMost -WindowHandle $windowHandle -Enabled $false
    }

    $script:AppState.KioskApplied = $false
}

function Sync-TuiKioskMode {
    if (-not $script:AppState) {
        return
    }

    if ([bool]$script:AppState.KioskModeEnabled) {
        Enter-TuiKioskMode
    }
    else {
        Exit-TuiKioskMode
    }
}
