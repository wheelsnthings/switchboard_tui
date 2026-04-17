param(
    [Parameter(Mandatory)]
    [int]$X,

    [Parameter(Mandatory)]
    [int]$Y,

    [Parameter(Mandatory)]
    [int]$Width,

    [Parameter(Mandatory)]
    [int]$Height

    ,

    [bool]$TopMost = $true
)

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class OverlayNativeMethods
{
    [DllImport("user32.dll")]
    public static extern bool SetWindowPos(IntPtr hWnd, IntPtr hWndInsertAfter, int X, int Y, int cx, int cy, uint uFlags);
}
"@

[System.Windows.Forms.Application]::EnableVisualStyles()

$form = New-Object System.Windows.Forms.Form
$form.BackColor = [System.Drawing.Color]::Black
$form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::None
$form.StartPosition = [System.Windows.Forms.FormStartPosition]::Manual
$form.Location = New-Object System.Drawing.Point($X, $Y)
$form.Size = New-Object System.Drawing.Size($Width, $Height)
$form.WindowState = [System.Windows.Forms.FormWindowState]::Normal
$form.TopMost = $TopMost
$form.ShowInTaskbar = $false
$form.ControlBox = $false
$form.Text = ''
$form.Add_Shown({
    $targetHandle = if ($TopMost) { [IntPtr](-1) } else { [IntPtr](1) }
    $swpNoMove = 0x0002
    $swpNoSize = 0x0001
    [void][OverlayNativeMethods]::SetWindowPos($form.Handle, $targetHandle, 0, 0, 0, 0, ($swpNoMove -bor $swpNoSize))
})

[System.Windows.Forms.Application]::Run($form)
