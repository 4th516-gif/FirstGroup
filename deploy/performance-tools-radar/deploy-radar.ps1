<#
  Deploy the updated Performance Radar to the Vercel project "performance-tools".

  What it changes (nothing else):
    radar/app.html   -> the new Performance Radar page (single testing session, 10-0-5,
                        strength categories, None per quality, multi-lift entry / Excel paste,
                        Imperial / Metric units)
    radar/index.html -> the same wrapper as before, minus the old /radar-fix/fix.js patch
                        loader (the new page already contains those fixes)

  Safety: before deploying it checks every file in your local performance-tools folder
  against the SHA-1 of the file now in production (production-manifest.json). A stale or
  different folder would otherwise overwrite other tools on the site, so it stops unless
  you pass -Force.

  Usage (from this folder):
    powershell -ExecutionPolicy Bypass -File .\deploy-radar.ps1 -ProjectDir "C:\path\to\performance-tools"
    powershell -ExecutionPolicy Bypass -File .\deploy-radar.ps1 -ProjectDir "..." -Prod

  Without -Prod it makes a preview deployment only. -DryRun checks and copies nothing.
#>
param(
  [string]$ProjectDir,
  [switch]$Prod,
  [switch]$Force,
  [switch]$DryRun
)
$ErrorActionPreference = 'Stop'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectId = 'prj_UfRHtx8FX8E8ZubRnT085rwCD5Yf'
$Scope = '4th516-2893s-projects'
$Changed = @('radar/app.html', 'radar/index.html')

function Say($m, $c = 'Gray') { Write-Host $m -ForegroundColor $c }
function Sha1File($p) { (Get-FileHash -Algorithm SHA1 -LiteralPath $p).Hash.ToLower() }

# ---------- 1. find the site folder (the one that holds radar/) ----------
function Resolve-Site($d) {
  if (-not $d -or -not (Test-Path -LiteralPath $d)) { return $null }
  foreach ($sub in @('', 'src', 'public', 'site')) {
    $s = if ($sub) { Join-Path $d $sub } else { $d }
    if (Test-Path -LiteralPath (Join-Path $s 'radar\app.html')) { return (Resolve-Path -LiteralPath $s).Path }
  }
  return $null
}
$Site = Resolve-Site $ProjectDir
if (-not $Site -and -not $ProjectDir) {
  Say 'No -ProjectDir given; looking for a folder linked to performance-tools...'
  $roots = @((Get-Location).Path, $HOME, (Join-Path $HOME 'Dropbox'), (Join-Path $HOME 'Documents'), (Join-Path $HOME 'Desktop'), (Join-Path $HOME 'Downloads')) | Where-Object { Test-Path -LiteralPath $_ }
  foreach ($r in $roots) {
    $hit = Get-ChildItem -LiteralPath $r -Directory -Recurse -Depth 4 -Force -Filter '.vercel' -ErrorAction SilentlyContinue |
      Where-Object { (Test-Path (Join-Path $_.FullName 'project.json')) -and ((Get-Content -Raw (Join-Path $_.FullName 'project.json')) -match $ProjectId) } |
      Select-Object -First 1
    if ($hit) { $ProjectDir = Split-Path -Parent $hit.FullName; $Site = Resolve-Site $ProjectDir; if ($Site) { break } }
  }
}
if (-not $Site) { throw "Could not find the performance-tools folder (one containing radar\app.html). Pass -ProjectDir." }
if (-not $ProjectDir) { $ProjectDir = $Site }
$ProjectDir = (Resolve-Path -LiteralPath $ProjectDir).Path
Say "Project folder: $ProjectDir"
Say "Site folder:    $Site"

# ---------- 2. compare the local folder with production ----------
$manifest = Get-Content -Raw (Join-Path $Here 'production-manifest.json') | ConvertFrom-Json
$missing = @(); $differs = @(); $same = 0
foreach ($prop in $manifest.files.PSObject.Properties) {
  $rel = $prop.Name; $want = $prop.Value
  if ($Changed -contains $rel) { continue }
  $p = Join-Path $Site ($rel -replace '/', '\')
  if (-not (Test-Path -LiteralPath $p)) { $missing += $rel; continue }
  if ((Sha1File $p) -ne $want) { $differs += $rel } else { $same++ }
}
$prodFiles = @($manifest.files.PSObject.Properties.Name)
$extra = Get-ChildItem -LiteralPath $Site -Recurse -File -Force |
  Where-Object { $_.FullName -notmatch '\\(\.vercel|\.git|node_modules)\\' } |
  ForEach-Object { $_.FullName.Substring($Site.Length).TrimStart('\').Replace('\', '/') } |
  Where-Object { $prodFiles -notcontains $_ -and $_ -notmatch '^\.(vercelignore|gitignore)$' }
Say "Matches production: $same files"
if ($missing) { Say ("In production but missing locally (would be REMOVED from the site): " + ($missing -join ', ')) 'Yellow' }
if ($differs) { Say ("Different from production (would be OVERWRITTEN): " + ($differs -join ', ')) 'Yellow' }
if ($extra)   { Say ("Only in the local folder (would be ADDED): " + (@($extra)[0..([Math]::Min(@($extra).Count, 15) - 1)] -join ', ')) 'Yellow' }
if (($missing -or $differs) -and -not $Force) {
  throw "Local folder does not match production. Bring it up to date, or rerun with -Force if these differences are intended."
}

# ---------- 3. put the new radar files in place (with a backup) ----------
$newApp = Join-Path $Here 'app.html'; $newIdx = Join-Path $Here 'index.html'
foreach ($f in @($newApp, $newIdx)) { if (-not (Test-Path -LiteralPath $f)) { throw "Missing $f next to this script." } }
$appText = Get-Content -Raw -LiteralPath $newApp
foreach ($marker in @('c-rmode', 'c-units', 'wideLiftCols', 'isSided', 'waitMsg', 'Strength categories')) {
  if ($appText -notmatch [regex]::Escape($marker)) { throw "app.html does not look like the updated radar (missing '$marker')." }
}
if ($DryRun) { Say 'Dry run: checks passed, nothing copied or deployed.' 'Green'; return }
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backup = Join-Path (Split-Path -Parent $ProjectDir) "performance-tools-radar-backup-$stamp"
New-Item -ItemType Directory -Path $backup | Out-Null
Copy-Item -LiteralPath (Join-Path $Site 'radar\app.html') -Destination $backup
Copy-Item -LiteralPath (Join-Path $Site 'radar\index.html') -Destination $backup
Copy-Item -LiteralPath $newApp -Destination (Join-Path $Site 'radar\app.html') -Force
Copy-Item -LiteralPath $newIdx -Destination (Join-Path $Site 'radar\index.html') -Force
Say "Radar files replaced (old copies in $backup)" 'Green'

# ---------- 4. deploy ----------
$vercel = Get-Command vercel -ErrorAction SilentlyContinue
$cmd = if ($vercel) { @('vercel') } else { @('npx', '--yes', 'vercel') }
function Run-Vercel([string[]]$a) {
  $exe = $cmd[0]; $pre = @(); if ($cmd.Count -gt 1) { $pre = $cmd[1..($cmd.Count - 1)] }
  & $exe @pre @a
  if ($LASTEXITCODE -ne 0) { throw "vercel $($a -join ' ') failed (exit $LASTEXITCODE)" }
}
Push-Location $ProjectDir
try {
  if (-not (Test-Path '.vercel\project.json') -or -not ((Get-Content -Raw '.vercel\project.json') -match $ProjectId)) {
    Say 'Linking this folder to performance-tools...'
    Run-Vercel @('link', '--yes', '--project', 'performance-tools', '--scope', $Scope)
  }
  $args0 = @('deploy', '--yes', '--scope', $Scope)
  if ($Prod) { $args0 += '--prod' }
  Say ("Deploying " + ($(if ($Prod) { 'to PRODUCTION' } else { 'a preview' })) + '...') 'Cyan'
  Run-Vercel $args0
} finally { Pop-Location }

Say ''
Say 'Check /radar/ on the URL above: the example team loads, Report type shows "Detect", and the' 'Green'
Say 'Strength categories and 10-0-5 options are under Setup. No orange "update did not fully apply" bar.' 'Green'
if (-not $Prod) { Say 'Happy with the preview? Rerun with -Prod.' 'Green' }
Say "To undo locally: copy the two files from $backup back into radar\ and deploy again (or use Instant Rollback in Vercel)." 'Gray'
