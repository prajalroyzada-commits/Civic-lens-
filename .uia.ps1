param([string]$Cmd='text',[string]$Arg='',[int]$ProcId=4832)
Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes
$script:root = [System.Windows.Automation.AutomationElement]::RootElement
$cond = [System.Windows.Automation.Condition]::TrueCondition
$wins = $script:root.FindAll([System.Windows.Automation.TreeScope]::Children, $cond)
$script:win = $null
foreach ($w in $wins) { if ($w.Current.Name -like 'iamneo*') { $script:win = $w; break } }
if ($null -eq $script:win) { Write-Output "no iamneo window"; exit 1 }
$script:nodes = New-Object System.Collections.ArrayList
function Walk($e) {
  [void]$script:nodes.Add($e)
  $walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
  $c = $walker.GetFirstChild($e)
  while ($null -ne $c) { Walk $c; $c = $walker.GetNextSibling($c) }
}
Walk $script:win
function Rect($n) { $r = $n.Current.BoundingRectangle; "{0},{1} {2}x{3}" -f [int]$r.Left,[int]$r.Top,[int]$r.Width,[int]$r.Height }
switch ($Cmd) {
  'text' {
    foreach ($n in $script:nodes) {
      $r = $n.Current.BoundingRectangle
      $nm = $n.Current.Name
      if ([string]::IsNullOrWhiteSpace($nm)) { continue }
      if ($r.Left -le 900 -and $r.Top -ge 60 -and $r.Width -lt 900) {
        Write-Output ("[{0}] {1}" -f $n.Current.ControlType.ProgrammaticName.Replace('ControlType.',''), $nm)
      }
    }
  }
  'raw' {
    foreach ($n in $script:nodes) {
      $nm = $n.Current.Name
      if ([string]::IsNullOrWhiteSpace($nm)) { continue }
      Write-Output ("[{0}] ({1}) {2}" -f $n.Current.ControlType.ProgrammaticName.Replace('ControlType.',''), (Rect $n), $nm)
    }
  }
  'buttons' {
    foreach ($n in $script:nodes) {
      if ($n.Current.ControlType.ProgrammaticName -eq 'ControlType.Button') {
        Write-Output ("({0}) id={1} enabled={2} :: {3}" -f (Rect $n), $n.Current.AutomationId, $n.Current.IsEnabled, $n.Current.Name)
      }
    }
  }
  'invoke' {
    $t = @($script:nodes | Where-Object { $_.Current.Name -eq $Arg -and $_.Current.ControlType.ProgrammaticName -eq 'ControlType.Button' })[0]
    if ($null -eq $t) { Write-Output "not found [$Arg]"; exit 1 }
    $p = $t.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern)
    $p.Invoke()
    Write-Output "invoked $Arg"
  }
  'nav' {
    $t = @($script:nodes | Where-Object { $_.Current.Name -eq $Arg -and $_.Current.AutomationId -like 'question-nav-*' })[0]
    if ($null -eq $t) { Write-Output "nav not found $Arg"; exit 1 }
    $p = $t.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern)
    $p.Invoke()
    Write-Output "nav $Arg"
  }
  'setcode' {
    $txt = [System.IO.File]::ReadAllText($Arg)
    $eds = @($script:nodes | Where-Object { $_.Current.ControlType.ProgrammaticName -eq 'ControlType.Edit' -and $_.Current.BoundingRectangle.Height -gt 100 })
    if ($eds.Count -eq 0) { Write-Output "no editor"; exit 1 }
    $ed = @($eds | Sort-Object { $_.Current.BoundingRectangle.Width * $_.Current.BoundingRectangle.Height } -Descending)[0]
    try { $ed.SetFocus() } catch {}
    Start-Sleep -Milliseconds 400
    $vp = $ed.GetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern)
    $vp.SetValue($txt)
    Start-Sleep -Milliseconds 1000
    Write-Output ("set into (" + (Rect $ed) + ") len=" + $vp.Current.Value.Length)
  }
  'editor' {
    $eds = @($script:nodes | Where-Object { $_.Current.ControlType.ProgrammaticName -eq 'ControlType.Edit' -and $_.Current.BoundingRectangle.Height -gt 100 })
    foreach ($ed in $eds) {
      $vp = $ed.GetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern)
      Write-Output ("--- EDIT (" + (Rect $ed) + ") ---")
      Write-Output $vp.Current.Value
    }
  }
  'diff' {
    foreach ($n in $script:nodes) {
      $nm = $n.Current.Name
      if ($nm -match 'Expected|Got|passed|failed|Error|error') { Write-Output ("[{0}] {1}" -f (Rect $n), $nm) }
    }
  }
  default { Write-Output "unknown cmd" }
}
