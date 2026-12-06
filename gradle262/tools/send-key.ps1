# Send one or more simulated key presses to the Minecraft window (used to close menus
# and to drive the in-world nonOpaque/translucent block verification).
#
# Usage:
#   powershell -File gradle262\tools\send-key.ps1 -Keys 27,27          # ESC ESC
#   powershell -File gradle262\tools\send-key.ps1 -Keys 0x71 -DelayMs 800  # F2
param(
	[string]$Keys = "27",
	[string]$Combo = "",
	[string]$WindowTitlePart = "Minecraft",
	[int]$DelayMs = 400
)

$ErrorActionPreference = "Stop"

Add-Type @'
using System;
using System.Runtime.InteropServices;
using System.Text;

public static class Win32Keys {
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

    public static void Press(byte vk) {
        keybd_event(vk, 0, 0, UIntPtr.Zero);
        System.Threading.Thread.Sleep(60);
        keybd_event(vk, 0, 2, UIntPtr.Zero);
        System.Threading.Thread.Sleep(120);
    }
}
'@

$window = [Win32Keys]::FindWindowContaining($WindowTitlePart)
if ($window -eq [IntPtr]::Zero) {
	throw "Could not find a visible window containing '$WindowTitlePart'"
}
[Win32Keys]::ShowWindow($window, 9) | Out-Null
[Win32Keys]::SetForegroundWindow($window) | Out-Null
Start-Sleep -Milliseconds 400

foreach ($raw in ($Keys -split ',')) {
	$trimmed = $raw.Trim()
	if ($trimmed -match '^0x') {
		$code = [Convert]::ToInt32($trimmed, 16)
	} else {
		$code = [int]$trimmed
	}
	[Win32Keys]::Press([byte]$code)
}
Start-Sleep -Milliseconds $DelayMs
Write-Output "sent keys: $Keys"
