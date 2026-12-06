# Capture a Minecraft screenshot without a human at the keyboard.
#
# Brings the Minecraft window to the foreground and injects F2 (the vanilla screenshot key),
# then waits for the PNG to appear in <gameDir>/screenshots and prints its path.
#
# Usage:
#   powershell -File gradle262\tools\capture-screenshot.ps1 -GameDir D:\MTR-26.1.2\gradle262\run
param(
	[string]$GameDir = "D:\MTR-26.1.2\gradle262\run",
	[string]$WindowTitlePart = "Minecraft",
	[int]$TimeoutSeconds = 20
)

$ErrorActionPreference = "Stop"

Add-Type @'
using System;
using System.Runtime.InteropServices;
using System.Text;

public static class Win32Focus {
    [DllImport("user32.dll")] public static extern bool EnumWindows(EnumWindowsProc lpEnumFunc, IntPtr lParam);
    public delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);
    [DllImport("user32.dll")] public static extern int GetWindowText(IntPtr hWnd, StringBuilder lpString, int nMaxCount);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
    [DllImport("user32.dll")] public static extern void keybd_event(byte bVk, byte bScan, uint dwFlags, UIntPtr dwExtraInfo);
    [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr hWnd);

    public static IntPtr FindWindowContaining(string part) {
        IntPtr found = IntPtr.Zero;
        EnumWindows((hWnd, lParam) => {
            if (!IsWindowVisible(hWnd)) return true;
            var sb = new StringBuilder(512);
            GetWindowText(hWnd, sb, sb.Capacity);
            if (sb.ToString().IndexOf(part, StringComparison.OrdinalIgnoreCase) >= 0) {
                found = hWnd;
                return false;
            }
            return true;
        }, IntPtr.Zero);
        return found;
    }

    public static void PressF2() {
        keybd_event(0x71, 0, 0, UIntPtr.Zero);
        System.Threading.Thread.Sleep(80);
        keybd_event(0x71, 0, 2, UIntPtr.Zero);
    }
}
'@

$screenshots = Join-Path $GameDir "screenshots"
if (-not (Test-Path -LiteralPath $screenshots)) {
	New-Item -ItemType Directory -Force -Path $screenshots | Out-Null
}
$before = @(Get-ChildItem -LiteralPath $screenshots -File -Filter "*.png" -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName })

$window = [Win32Focus]::FindWindowContaining($WindowTitlePart)
if ($window -eq [IntPtr]::Zero) {
	throw "Could not find a visible window containing '$WindowTitlePart'"
}
[Win32Focus]::ShowWindow($window, 9) | Out-Null
[Win32Focus]::SetForegroundWindow($window) | Out-Null
Start-Sleep -Milliseconds 500
[Win32Focus]::PressF2()

$deadline = (Get-Date).AddSeconds($TimeoutSeconds)
$newFile = $null
while ((Get-Date) -lt $deadline) {
	Start-Sleep -Milliseconds 500
	$candidates = @(Get-ChildItem -LiteralPath $screenshots -File -Filter "*.png" -ErrorAction SilentlyContinue | Where-Object { $before -notcontains $_.FullName })
	if ($candidates.Count -gt 0) {
		$newFile = ($candidates | Sort-Object LastWriteTime -Descending | Select-Object -First 1).FullName
		if ((Get-Item -LiteralPath $newFile).Length -gt 0) { break }
	}
}
if ($newFile) {
	Write-Output $newFile
} else {
	throw "No new screenshot appeared in $screenshots"
}
