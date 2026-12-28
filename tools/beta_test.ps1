<#
Does the file work for the tests in .planning/phases/05-release/05-CHECKLIST-BETA3.md.

  powershell -ExecutionPolicy Bypass -File tools\beta_test.ps1 <step>

  status   Show what is installed and which backups exist. Changes nothing.
  check    Test 1: get the beta3 zip and check what is in it.
  beta1    Test 2: back up the saved data, then install beta1.
  beta3    Test 2: replace beta1 with beta3.
  fresh    Test 3: move the saved data away, so the next start is a first start.
  restore  Test 14: put the saved data from before the tests back.

Saved data is never deleted: it is copied and compared before it leaves the game folder, and every
backup is kept in the work folder. Only the AddOns\lmtyas folder is deleted, and only when the new
zip has passed its check. Nothing runs while the game is open.

To test the file from CurseForge, download it there and add: -Beta3Zip <path>
#>
param(
  [ValidateSet('status', 'check', 'beta1', 'beta3', 'fresh', 'restore')]
  [string]$Step = 'status',
  [string]$Game = 'D:\Blizzard\World of Warcraft\_forever_',
  [string]$Work = '',
  [string]$Beta1Zip = '',
  [string]$Beta3Zip = '',
  [string]$Source = 'https://github.com/tjoffe75/lmtyas/releases/download'
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
Add-Type -AssemblyName System.IO.Compression.FileSystem

# The work folder lies beside the project, never in it: backups hold account and character names.
if (-not $Work) { $Work = Join-Path (Split-Path (Split-Path $PSScriptRoot)) 'lmtyas-beta-test' }
$AddOns = Join-Path $Game 'Interface\AddOns'
$Installed = Join-Path $AddOns 'lmtyas'
$Account = Join-Path $Game 'WTF\Account'
$Original = Join-Path $Work 'saved-data-before-tests'
$Done = Join-Path $Original 'complete.txt'
$Releases = @{
  'v1.0.0-beta1' = '876f03e418609a4a2d3289d7946a88518762c0f0aa6716610ef91de96065a950'
  'v1.0.0-beta3' = '53b2eb7303f7cfe4bc491c648ef11339aee33cea50d4574a37e6c448d94898e9'
}

function Stop-Here([string]$Text) { Write-Host "STOPPED: $Text" -ForegroundColor Red; exit 1 }
function Write-Ok([string]$Text) { Write-Host "  ok  $Text" -ForegroundColor Green }

function Assert-Game {
  if (-not (Test-Path -LiteralPath $AddOns -PathType Container)) { Stop-Here "No AddOns folder at $AddOns. Give the game folder with -Game." }
  $exe = (Join-Path $Game 'Wow')
  $running = Get-Process | Where-Object { $_.Name -eq 'Wow' -or ($_.Path -and $_.Path.StartsWith($exe, 'OrdinalIgnoreCase')) }
  if ($running) { Stop-Here 'The game is running. Quit it completely, then run this step again.' }
}

# lmtyas.lua and lmtyas.lua.bak in the SavedVariables folders, and nothing else.
function Get-SavedFile {
  if (-not (Test-Path -LiteralPath $Account)) { return }
  Get-ChildItem -LiteralPath $Account -Recurse -File -Filter 'lmtyas.lua*' |
    Where-Object { $_.Name -in 'lmtyas.lua', 'lmtyas.lua.bak' -and $_.Directory.Name -eq 'SavedVariables' }
}

function Copy-Checked([string]$From, [string]$To) {
  New-Item -ItemType Directory -Force (Split-Path $To) | Out-Null
  Copy-Item -LiteralPath $From -Destination $To
  if ((Get-FileHash -LiteralPath $From).Hash -ne (Get-FileHash -LiteralPath $To).Hash) { Stop-Here "The copy of $From differs from the file. Nothing was removed." }
}

function Save-Original {
  if (Test-Path -LiteralPath $Done) { Write-Ok "The backup from before the tests is already in $Original"; return }
  $files = @(Get-SavedFile)
  foreach ($f in $files) { Copy-Checked $f.FullName (Join-Path $Original $f.FullName.Substring($Account.Length + 1)) }
  New-Item -ItemType Directory -Force $Original | Out-Null
  Set-Content -LiteralPath $Done -Encoding ASCII -Value "$($files.Count) files, $(Get-Date -Format s)"
  Write-Ok "$($files.Count) saved files copied to $Original"
}

# Copies every file first; the originals are removed only when all copies are right.
function Move-SavedAway([string]$Name) {
  $files = @(Get-SavedFile)
  if (-not $files) { Write-Ok 'There is no saved data in the game folder'; return }
  $to = Join-Path $Work ('{0}-{1}' -f $Name, (Get-Date -Format 'yyyyMMdd-HHmmss'))
  foreach ($f in $files) { Copy-Checked $f.FullName (Join-Path $to $f.FullName.Substring($Account.Length + 1)) }
  foreach ($f in $files) { Remove-Item -LiteralPath $f.FullName -Force }
  Write-Ok "$($files.Count) saved files moved to $to"
}

function Get-ReleaseZip([string]$Version, [string]$Given) {
  if ($Given) {
    if (-not (Test-Path -LiteralPath $Given -PathType Leaf)) { Stop-Here "No file at $Given" }
    $zip = (Resolve-Path -LiteralPath $Given).ProviderPath
  } else {
    $zip = Join-Path $Work "lmtyas-$Version-forever.zip"
    if (-not (Test-Path -LiteralPath $zip)) {
      New-Item -ItemType Directory -Force $Work | Out-Null
      [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
      $url = "$Source/$Version/lmtyas-$Version-forever.zip"
      Write-Host "Downloading $url"
      Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile "$zip.part"
      Move-Item -LiteralPath "$zip.part" -Destination $zip
    }
  }
  $same = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -eq $Releases[$Version]
  if ($same) { Write-Ok "$zip is the published $Version file" }
  elseif ($Given) { Write-Host "  note: this file is not byte for byte the GitHub file. Its content is checked below." -ForegroundColor Yellow }
  else { Stop-Here "$zip is not the published $Version file. Delete it and run this step again." }
  return $zip
}

function Test-ReleaseZip([string]$Zip, [string]$Version) {
  $z = [IO.Compression.ZipFile]::OpenRead($Zip)
  try {
    $names = @($z.Entries | ForEach-Object { $_.FullName.Replace('\', '/') })
    $bad = @()
    if ($names | Where-Object { $_ -notlike 'lmtyas/*' -or $_ -match '(^|/)\.\.(/|$)' }) { $bad += 'files outside the lmtyas folder' }
    foreach ($n in 'lmtyas/lmtyas.toc', 'lmtyas/LICENSE', 'lmtyas/Stories/LICENSE', 'lmtyas/Bindings.xml') { if ($names -notcontains $n) { $bad += "$n is missing" } }
    if ($names -like 'lmtyas/Dev/*') { $bad += 'a Dev folder' }
    $toc = ''
    $entry = $z.GetEntry('lmtyas/lmtyas.toc')
    if ($entry) {
      $reader = New-Object IO.StreamReader($entry.Open())
      try { $toc = $reader.ReadToEnd() } finally { $reader.Dispose() }
    }
    $lines = @($toc -split '\r?\n' | ForEach-Object { $_.Trim() })
    if ($lines -notcontains "## Version: $Version") { $bad += "the version is not $Version" }
    if ($lines -notcontains '## Interface: 16001') { $bad += 'the interface is not 16001' }
    foreach ($l in $lines) {
      if ($l -like '*.lua' -and $l -notlike '#*' -and $names -notcontains ('lmtyas/' + $l.Replace('\', '/'))) { $bad += "$l is missing" }
    }
    if ($Version -ne 'v1.0.0-beta1') {
      foreach ($d in 'Core', 'UI', 'Stories') { if (-not ($names -like "lmtyas/$d/*.lua")) { $bad += "no $d folder" } }
      if ($names -match '^lmtyas/[^/]+\.lua$') { $bad += 'a .lua file directly in lmtyas' }
    }
  } finally { $z.Dispose() }
  if ($bad) { Stop-Here ("The zip is wrong: " + ($bad -join '; ')) }
  Write-Ok "$Version, interface 16001, licenses, no Dev folder, every file in the TOC is there"
}

function Install-Release([string]$Zip, [string]$Version) {
  if (Test-Path -LiteralPath $Installed) {
    $item = Get-Item -LiteralPath $Installed -Force
    if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { Stop-Here "$Installed is a link to another folder. Remove the link yourself first." }
    if (-not (Test-Path -LiteralPath (Join-Path $Installed 'lmtyas.toc'))) { Stop-Here "$Installed does not look like lmtyas (no lmtyas.toc). Look at it first." }
    Remove-Item -LiteralPath $Installed -Recurse -Force
    Write-Ok "Deleted the old $Installed"
  }
  Expand-Archive -LiteralPath $Zip -DestinationPath $AddOns
  if ((Get-InstalledVersion) -ne $Version) { Stop-Here "$Version did not unzip as expected in $AddOns" }
  Write-Ok "Installed $Version in $AddOns"
}

function Get-InstalledVersion {
  $toc = Join-Path $Installed 'lmtyas.toc'
  if (-not (Test-Path -LiteralPath $toc)) { return 'not installed' }
  $m = Select-String -LiteralPath $toc -Pattern '^## Version:\s*(\S+)' | Select-Object -First 1
  if ($m) { return $m.Matches[0].Groups[1].Value }
  return 'unknown'
}

function Show-Next([string]$Text) { Write-Host "NEXT: $Text" -ForegroundColor Cyan }

switch ($Step) {
  'status' {
    Write-Host "Game folder:  $Game"
    Write-Host "Installed:    $(Get-InstalledVersion)"
    Write-Host "Saved files:  $(@(Get-SavedFile).Count)"
    Write-Host "Work folder:  $Work"
    if (Test-Path -LiteralPath $Work) { Get-ChildItem -LiteralPath $Work | ForEach-Object { Write-Host "  $($_.Name)" } }
    Write-Host 'Steps: check, beta1, beta3, fresh, restore'
  }
  'check' {
    Test-ReleaseZip (Get-ReleaseZip 'v1.0.0-beta3' $Beta3Zip) 'v1.0.0-beta3'
    Show-Next 'Look at the file on CurseForge: game version WoW: Forever (1.60.1), type Beta. Then run: beta1'
  }
  'beta1' {
    Assert-Game
    $zip = Get-ReleaseZip 'v1.0.0-beta1' $Beta1Zip
    Test-ReleaseZip $zip 'v1.0.0-beta1'
    Save-Original
    Install-Release $zip 'v1.0.0-beta1'
    Show-Next 'Start the game and do the first half of test 2. Quit the game and run: beta3'
  }
  'beta3' {
    Assert-Game
    $zip = Get-ReleaseZip 'v1.0.0-beta3' $Beta3Zip
    Test-ReleaseZip $zip 'v1.0.0-beta3'
    Save-Original
    Install-Release $zip 'v1.0.0-beta3'
    Show-Next 'Start the game and finish test 2. Quit the game and run: fresh'
  }
  'fresh' {
    Assert-Game
    if ((Get-InstalledVersion) -ne 'v1.0.0-beta3') { Stop-Here "Installed: $(Get-InstalledVersion). Run beta3 first." }
    Save-Original
    Move-SavedAway 'saved-data-from-test-2'
    Show-Next 'Start the game and do tests 3 to 13. Quit the game. Run restore to get your own data back, or keep the new data.'
  }
  'restore' {
    Assert-Game
    if (-not (Test-Path -LiteralPath $Done)) { Stop-Here "There is no complete backup in $Original" }
    $files = @(Get-ChildItem -LiteralPath $Original -Recurse -File | Where-Object { $_.FullName -ne $Done })
    Move-SavedAway 'saved-data-from-tests'
    foreach ($f in $files) { Copy-Checked $f.FullName (Join-Path $Account $f.FullName.Substring($Original.Length + 1)) }
    Write-Ok "$($files.Count) saved files are back as they were before the tests"
    # Renamed, not deleted: the next test run makes a new backup, and this one stays.
    Rename-Item -LiteralPath $Original -NewName ('saved-data-restored-{0}' -f (Get-Date -Format 'yyyyMMdd-HHmmss'))
    Show-Next 'Start the game and see that your own stories are there. Note in test 14 that you restored.'
  }
}
