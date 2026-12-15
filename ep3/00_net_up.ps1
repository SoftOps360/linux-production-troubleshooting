# Ep3 setup for Windows PowerShell (run on the DOCKER HOST, from the lab folder or ep3).  LAB USE ONLY.
#   powershell -ExecutionPolicy Bypass -File ep3\00_net_up.ps1
$lab = Split-Path -Parent $PSScriptRoot
docker network create lab-net 2>$null | Out-Null
docker rm -f labapi 2>$null | Out-Null
docker run -d --name labapi --network lab-net --hostname labapi -v "${lab}:/lab" linux-lab:base bash /lab/ep3/labapi_server.sh | Out-Null
Start-Sleep -Seconds 2
Write-Host "labapi is up on network lab-net:"
docker exec labapi ss -tln
