Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class W {
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
}
"@
$root = [System.Windows.Automation.AutomationElement]::RootElement
$wins = $root.FindAll([System.Windows.Automation.TreeScope]::Children, [System.Windows.Automation.Condition]::TrueCondition)
foreach ($w in $wins) {
  if ($w.Current.Name -like 'iamneo*') {
    [void][W]::SetForegroundWindow([IntPtr]$w.Current.NativeWindowHandle)
    Write-Output ("foreground: " + $w.Current.Name + " pid=" + $w.Current.ProcessId)
    break
  }
}
