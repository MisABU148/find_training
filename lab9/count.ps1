param([int]$n = 100)
$res = 1..$n | ForEach-Object {
  try { (Invoke-RestMethod -Uri http://localhost:8080/actuator/info -TimeoutSec 2).app.version }
  catch { "err" }
}
"Запросов: $n"
$res | Group-Object | Sort-Object Name |
  Select-Object Name, Count, @{n="Percent";e={[math]::Round(100*$_.Count/$n,1)}} |
  Format-Table -AutoSize
