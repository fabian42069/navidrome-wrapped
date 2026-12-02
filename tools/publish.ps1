# Publishes Navidrome Wrapped on Codeberg:
#   1. creates the repository codeberg.org/fabian42069/navidrome-wrapped (if it doesn't exist yet)
#   2. pushes the code
#   3. creates the release v<version> with NavidromeWrapped.apk and navidrome-wrapped.html
#   4. uploads the web version to https://fabian42069.codeberg.page/navidrome-wrapped/
#
#   $env:CODEBERG_TOKEN = '<your token>'
#   powershell -ExecutionPolicy Bypass -File tools\publish.ps1 -Version 1.0
#
# Build the APK first:  cd android; .\gradlew.bat assembleDebug
# Needs a Codeberg access token in $env:CODEBERG_TOKEN (codeberg.org > Settings >
# Applications > Generate new token, with repository: Read and write, user: Read).
# git push uses the normal git login.
param([Parameter(Mandatory = $true)][string]$Version, [string]$Notes = '')
$ErrorActionPreference = 'Stop'
# Never show what the server answers on an error: it can repeat the login back.
trap { Write-Host "Failed at line $($_.InvocationInfo.ScriptLineNumber): $($_.Exception.Message -replace '\{.*','')"; exit 1 }
$owner = 'fabian42069'; $repo = 'navidrome-wrapped'
$api = "https://codeberg.org/api/v1"
$root = Split-Path $PSScriptRoot
$apk = Join-Path $root 'android\app\build\outputs\apk\debug\app-debug.apk'
$html = Join-Path $root 'navidrome-wrapped.html'
if (-not (Test-Path $apk)) { Write-Host 'APK missing: run "cd android; .\gradlew.bat assembleDebug" first.'; exit 1 }
if (-not $Notes) { $Notes = "Navidrome Wrapped $Version. Download NavidromeWrapped.apk for Android 8.0 and newer, or navidrome-wrapped.html to use it in your browser." }

$token = $env:CODEBERG_TOKEN
if (-not $token) { Write-Host 'Set $env:CODEBERG_TOKEN to a Codeberg access token first (see the top of this script).'; exit 1 }
$h = @{ Authorization = "token $token"; Accept = 'application/json' }
$hdr = Join-Path ([IO.Path]::GetTempPath()) 'navidrome-wrapped.hdr'

# 1. repository
$exists = $true
try { Invoke-RestMethod -Headers $h -Uri "$api/repos/$owner/$repo" | Out-Null } catch { $exists = $false }
if ($exists) { Write-Host "Repository exists: codeberg.org/$owner/$repo" }
else {
  $body = @{ name = $repo; private = $false; default_branch = 'main'
             description = 'Your year in music from your own Navidrome server, inspired by Spotify Wrapped.' } | ConvertTo-Json
  Invoke-RestMethod -Method Post -Headers $h -ContentType 'application/json' -Uri "$api/user/repos" -Body $body | Out-Null
  Write-Host "Created codeberg.org/$owner/$repo"
}
# New repositories on Codeberg start with releases switched off.
Invoke-RestMethod -Method Patch -Headers $h -ContentType 'application/json' -Uri "$api/repos/$owner/$repo" -Body (@{ has_releases = $true } | ConvertTo-Json) | Out-Null

# 2. code
git -C $root push "https://codeberg.org/$owner/$repo.git" main --tags
if ($LASTEXITCODE -ne 0) { throw 'git push to Codeberg failed (run the script again: git then asks you to log in)' }

# 3. release with the APK and the page
$tag = "v$Version"
$rel = $null
try { $rel = Invoke-RestMethod -Headers $h -Uri "$api/repos/$owner/$repo/releases/tags/$tag" } catch { }
if (-not $rel) {
  $body = @{ tag_name = $tag; name = "Navidrome Wrapped $Version"; body = $Notes; target_commitish = 'main' } | ConvertTo-Json
  $rel = Invoke-RestMethod -Method Post -Headers $h -ContentType 'application/json' -Uri "$api/repos/$owner/$repo/releases" -Body $body
  Write-Host "Created release $tag"
}
foreach ($f in @(@{ path = $apk; name = 'NavidromeWrapped.apk' }, @{ path = $html; name = 'navidrome-wrapped.html' })) {
  if ($rel.assets | Where-Object { $_.name -eq $f.name }) { Write-Host "Already in the release: $($f.name)"; continue }
  # The login goes in a temporary header file, not on the command line.
  [IO.File]::WriteAllText($hdr, "Authorization: token $token")
  & curl.exe -sS --fail -o NUL -H "@$hdr" -F "attachment=@$($f.path);filename=$($f.name)" "$api/repos/$owner/$repo/releases/$($rel.id)/assets?name=$($f.name)"
  $code = $LASTEXITCODE
  Remove-Item $hdr -Force -ErrorAction SilentlyContinue
  if ($code -ne 0) { throw "Upload of $($f.name) failed" }
  Write-Host "Uploaded $($f.name)"
}

# 4. web version on Codeberg Pages (git-pages)
$site = "https://$owner.codeberg.page/$repo/"
$dir = Join-Path ([IO.Path]::GetTempPath()) 'navidrome-wrapped-site'
Remove-Item $dir -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory $dir | Out-Null
Copy-Item $html (Join-Path $dir 'index.html')
Copy-Item (Join-Path $root 'logo.png') (Join-Path $dir 'logo.png')
$tar = Join-Path ([IO.Path]::GetTempPath()) 'navidrome-wrapped-site.tar'
try {
  & tar.exe -cf $tar -C $dir .
  if ($LASTEXITCODE -ne 0) { throw 'tar failed' }
  [IO.File]::WriteAllText($hdr, (@("Forge-Authorization: token $token", 'Content-Type: application/x-tar') -join "`r`n"))
  & curl.exe -sS -X PUT --fail -o NUL -H "@$hdr" --data-binary "@$tar" $site
  if ($LASTEXITCODE -ne 0) { throw "Upload of the web version failed (curl exit $LASTEXITCODE)" }
  Write-Host "Published: $site"
} finally {
  Remove-Item $tar, $hdr -Force -ErrorAction SilentlyContinue
  Remove-Item $dir -Recurse -Force -ErrorAction SilentlyContinue
}
Write-Host "Done: https://codeberg.org/$owner/$repo/releases/tag/$tag"
