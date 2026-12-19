# 把這個資料夾的遊戲推上 GitHub Pages，等部署完成。
# 用法：powershell -ExecutionPolicy Bypass -File publish.ps1 [-Message "說明"]
param([string]$Message = "Update game")

$ErrorActionPreference = 'Stop'
$env:Path += ";C:\Program Files\Git\cmd;C:\Program Files\GitHub CLI"
Set-Location $PSScriptRoot

if (-not (Test-Path index.html)) { throw "找不到 index.html" }
$head = Get-Content index.html -TotalCount 1
if ($head -notmatch '<!DOCTYPE html>') { throw "index.html 開頭不是 <!DOCTYPE html>，可能抓錯檔" }

git add index.html thumb.png
if (-not (git status --porcelain)) { Write-Output "遊戲沒有變動，不用發布。"; exit 0 }

git commit -q -m $Message
git push -q
$sha = git rev-parse HEAD
Write-Output "已推送 $($sha.Substring(0,7))，等待 GitHub Pages 部署…"

$repo = 'chinghuang29/reborn-as-god'
for ($i = 0; $i -lt 40; $i++) {
  Start-Sleep -Seconds 6
  $b = gh api "repos/$repo/pages/builds/latest" | ConvertFrom-Json
  if ($b.commit -eq $sha -and $b.status -eq 'built') {
    Write-Output "部署完成：https://chinghuang29.github.io/reborn-as-god/"; exit 0
  }
  if ($b.commit -eq $sha -and $b.status -eq 'errored') { throw "部署失敗：$($b.error.message)" }
}
throw "等了 4 分鐘還沒部署完，請到 https://github.com/$repo/actions 查看"
