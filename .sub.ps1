Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes
$root = [System.Windows.Automation.AutomationElement]::RootElement
$wins = $root.FindAll([System.Windows.Automation.TreeScope]::Children, [System.Windows.Automation.Condition]::TrueCondition)
$win = $null
foreach ($w in $wins) { if ($w.Current.Name -like 'iamneo*') { $win = $w; break } }
if ($null -eq $win) { Write-Output "no window"; exit 1 }
function Walk($e, $list) {
  [void]$list.Add($e)
  $walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
  $c = $walker.GetFirstChild($e)
  while ($null -ne $c) { Walk $c $list; $c = $walker.GetNextSibling($c) }
}
for ($i = 1; $i -le 12; $i++) {
  $nodes = New-Object System.Collections.ArrayList
  Walk $win $nodes
  $close = @($nodes | Where-Object { $_.Current.AutomationId -eq 'debugger-close-panel' })[0]
  if ($null -ne $close -and [int]$close.Current.BoundingRectangle.Left -lt 1950) {
    try { $close.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); Write-Output "closed debug panel (attempt $i)"; Start-Sleep -Milliseconds 800 } catch {}
  }
  $btn = @($nodes | Where-Object { $_.Current.Name -eq 'Submit' -and $_.Current.ControlType.ProgrammaticName -eq 'ControlType.Button' })[0]
  if ($null -ne $btn -and $btn.Current.IsEnabled) {
    try {
      $btn.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke()
      Write-Output "invoked Submit (attempt $i)"
      Start-Sleep -Seconds 2
      break
    } catch { Write-Output "submit click failed attempt $i"; Start-Sleep -Milliseconds 800 }
  } else {
    Write-Output "Submit not enabled (attempt $i)"
    Start-Sleep -Milliseconds 1000
  }
}
Start-Sleep -Seconds 3
$nodes2 = New-Object System.Collections.ArrayList
Walk $win $nodes2
foreach ($n in $nodes2) {
  $nm = $n.Current.Name
  if ($nm -match 'test cases passed|Submission|Submitted|Accepted') { Write-Output ("[{0}] {1}" -f $n.Current.ControlType.ProgrammaticName.Replace('ControlType.',''), $nm) }
}
