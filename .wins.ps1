Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes
$root = [System.Windows.Automation.AutomationElement]::RootElement
$wins = $root.FindAll([System.Windows.Automation.TreeScope]::Children, [System.Windows.Automation.Condition]::TrueCondition)
foreach ($w in $wins) {
  try {
    $r = $w.Current.BoundingRectangle
    if ($r.Width -le 0) { continue }
    Write-Output ("pid={0} ({1},{2} {3}x{4}) :: {5}" -f $w.Current.ProcessId, [int]$r.Left, [int]$r.Top, [int]$r.Width, [int]$r.Height, $w.Current.Name)
  } catch {}
}
