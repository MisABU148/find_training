param(
  [string]$NS = "deploy-demo",
  [string]$GW = "http://localhost:8080/actuator/info",
  [int]$N = 20          # запросов за один замер
)

while ($true) {
  # 1) на какие версии пришли ответы
  $versions = 1..$N | ForEach-Object {
    try {
      $v = (Invoke-RestMethod -Uri $GW -TimeoutSec 2).app.version
      if ($v) { $v } else { "err" }
    } catch { "err" }
  }
  $resp = ($versions | Group-Object | Sort-Object Name |
           ForEach-Object { "$($_.Name)=$($_.Count)" }) -join " "

  # 2) сколько подов каждой версии существует
  $pods = (kubectl get pods -n $NS -l app=backend -o json | ConvertFrom-Json).items |
          ForEach-Object { $_.metadata.labels.version } |
          Group-Object | Sort-Object Name |
          ForEach-Object { "$($_.Name)=$($_.Count)" }
  $podsStr = $pods -join " "

  "{0} | ответы: {1,-30} | поды: {2}" -f (Get-Date -Format HH:mm:ss), $resp, $podsStr
  Start-Sleep -Seconds 1
}