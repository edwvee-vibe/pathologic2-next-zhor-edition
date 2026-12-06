# Build Pathologic 2: Next Zhor Edition, one release archive with several BepInEx mods.
#
# The mods are listed in pack.json: GitHub repository, pinned commit ("ref") and the name of the release archive that
# the mod's own build.ps1 makes. For every mod this script
#   1. clones the repository into work\<mod> (or updates the clone there) and checks out the pinned commit;
#   2. runs the mod's build.ps1 there (it needs the game and BepInEx in -GameDir, as when building the mod alone);
#   3. takes the mod's release archive from work\<mod>\dist\.
# All the archives are then merged into dist\<name>-<version>.zip, plus one archive per extra variant in pack.json
# (WeakPC: Stutter Reduction's config for weaker PCs). Every archive is extracted into the game folder.
# A mod's files must all be under BepInEx\, and no two mods may contain the same file.
#
# -Local builds the neighbouring working folders ..\pathologic2-* as they are, uncommitted changes included, instead
#  of clean clones; -Local -NoBuild only takes the newest archives already in their dist\ folders. For testing only:
#  these archives get "-local" in their names and are not releases.
# -PinLatest first sets every "ref" in pack.json to the current main branch of its repository.
#
# Example: powershell -NoProfile -ExecutionPolicy Bypass -File build.ps1 [-GameDir "D:\Games\Pathologic"] [-Local [-NoBuild]] [-PinLatest]
param(
    [string]$GameDir = "C:\Program Files (x86)\Steam\steamapps\common\Pathologic",
    [switch]$Local,
    [switch]$NoBuild,
    [switch]$PinLatest
)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$mods = Split-Path $root -Parent
$work = Join-Path $root 'work'
$dist = Join-Path $root 'dist'
$packFile = Join-Path $root 'pack.json'
$utf8 = New-Object Text.UTF8Encoding($false)

if ($NoBuild -and -not $Local) { throw '-NoBuild works only with -Local (a fresh clone has no archives yet).' }

function Invoke-Git {
    & git @args
    if ($LASTEXITCODE -ne 0) { throw "git $($args -join ' ') failed (exit code $LASTEXITCODE)" }
}

if ($PinLatest) {
    $text = [IO.File]::ReadAllText($packFile)
    foreach ($c in ($text | ConvertFrom-Json).components) {
        $line = & git ls-remote $c.repo refs/heads/main
        if ($LASTEXITCODE -ne 0 -or -not $line) { throw "Cannot read the main branch of $($c.repo)" }
        $sha = ($line -split "`t")[0]
        $pattern = '("name":\s*"' + [regex]::Escape($c.name) + '"[^}]*?"ref":\s*")[0-9a-fA-F]*(")'
        if (-not [regex]::IsMatch($text, $pattern)) { throw "No ref for $($c.name) in pack.json" }
        $text = [regex]::Replace($text, $pattern, "`${1}$sha`${2}")
        "$($c.name): $sha"
    }
    [IO.File]::WriteAllText($packFile, $text, $utf8)
}

$pack = [IO.File]::ReadAllText($packFile) | ConvertFrom-Json
if (-not $NoBuild) {
    if (-not (Test-Path "$GameDir\Pathologic_Data\Managed\Assembly-CSharp.dll")) { throw "Game not found: $GameDir" }
    if (-not (Test-Path "$GameDir\BepInEx\core\BepInEx.dll")) { throw "BepInEx not found in the game folder: $GameDir\BepInEx\core" }
}

# --- 1-3: get every mod's release archives ---
$built = @()
foreach ($c in $pack.components) {
    "=== $($c.name)"
    if ($Local) {
        $dir = Join-Path $mods $c.name
        if (-not (Test-Path (Join-Path $dir 'build.ps1'))) { throw "No $dir\build.ps1" }
        $sha = (& git -C $dir rev-parse HEAD)
        $dirty = @(& git -C $dir status --porcelain).Count -gt 0
    } else {
        $dir = Join-Path $work $c.name
        if (Test-Path (Join-Path $dir '.git')) {
            Invoke-Git -C $dir fetch --quiet origin
        } else {
            New-Item -ItemType Directory -Force $work | Out-Null
            Invoke-Git clone --quiet $c.repo $dir
        }
        Invoke-Git -C $dir -c advice.detachedHead=false checkout --quiet --force --detach $c.ref
        Invoke-Git -C $dir clean -xdfq
        $sha = (& git -C $dir rev-parse HEAD)
        $dirty = $false
    }

    $start = (Get-Date).AddSeconds(-2)
    if (-not $NoBuild) {
        $buildArgs = @{ GameDir = $GameDir }
        if ($c.PSObject.Properties['buildArgs']) {
            foreach ($p in $c.buildArgs.PSObject.Properties) {
                $value = ([string]$p.Value).Replace('{mods}', $mods)
                if ($value -match '[*?]') {
                    $files = @(Get-ChildItem -Path $value -File -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName })
                    if (-not $files) { throw "$($c.name): no files for -$($p.Name) $value" }
                    $buildArgs[$p.Name] = [string[]]$files
                } else {
                    $buildArgs[$p.Name] = $value
                }
            }
        }
        & (Join-Path $dir 'build.ps1') @buildArgs | Out-Host
    }

    $zips = @{}
    foreach ($variant in $pack.variants) {
        $prop = "zip$variant"
        $pattern = if ($c.PSObject.Properties[$prop]) { $c.$prop } else { $c.zip }
        $zip = Get-ChildItem (Join-Path $dir 'dist') -File -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -match $pattern } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if (-not $zip) { throw "$($c.name): no archive matching $pattern in $dir\dist" }
        if (-not $NoBuild -and $zip.LastWriteTime -lt $start) { throw "$($c.name): its build.ps1 did not make a new $pattern" }
        if ($NoBuild) {
            $newer = Get-ChildItem $dir -Recurse -File |
                Where-Object { $_.FullName -notmatch '\\(\.git|\.vs|bin|obj|dist|backup|work)\\' -and $_.LastWriteTime -gt $zip.LastWriteTime } |
                Select-Object -First 1
            if ($newer) { Write-Warning "$($c.name): $($zip.Name) is older than $($newer.FullName.Substring($dir.Length + 1)); build the mod again?" }
        }
        $version = [regex]::Match($zip.Name, $pattern).Groups['version'].Value
        $zips[$variant] = @{ Path = $zip.FullName; Version = $version }
    }
    "$($c.name) $($zips[''].Version) from $($sha.Substring(0, 7))$(if ($dirty) { ' + uncommitted changes' })"
    $built += @{ C = $c; Zips = $zips; Sha = $sha; Dirty = $dirty }
}

# --- Merge ---
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
New-Item -ItemType Directory -Force $dist | Out-Null
$readme = [IO.File]::ReadAllText((Join-Path $root 'README.md'), [Text.Encoding]::UTF8)

foreach ($variant in $pack.variants) {
    $suffix = "$(if ($variant) { "-$variant" })$(if ($Local) { '-local' })"
    $zipPath = Join-Path $dist "$($pack.name)-$($pack.version)$suffix.zip"
    if (Test-Path $zipPath) { Remove-Item $zipPath -Force -Confirm:$false }

    $sb = New-Object Text.StringBuilder
    [void]$sb.Append($readme.TrimEnd()).Append("`n`n## Contents of this archive`n`n")
    [void]$sb.Append("$($pack.name) $($pack.version)$(if ($variant) { " ($variant)" } else { '' }).`n`n")
    [void]$sb.Append("| Mod | Version | Source |`n|---|---|---|`n")
    foreach ($b in $built) {
        $web = $b.C.repo -replace '\.git$', ''
        $src = if ($Local) { "$($b.Sha.Substring(0, 7))$(if ($b.Dirty) { ' + uncommitted changes' })" } else { "[$($b.Sha.Substring(0, 7))]($web/tree/$($b.Sha))" }
        [void]$sb.Append("| [$($b.C.title)]($web) | $($b.Zips[$variant].Version) | $src |`n")
    }
    $readmeBytes = $utf8.GetBytes($sb.ToString())

    $seen = @{}
    $archive = [IO.Compression.ZipFile]::Open($zipPath, [IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($b in $built) {
            $src = [IO.Compression.ZipFile]::OpenRead($b.Zips[$variant].Path)
            try {
                foreach ($e in $src.Entries) {
                    if ($e.FullName.EndsWith('/')) { continue }
                    if (-not $e.FullName.StartsWith('BepInEx/')) { throw "$($b.C.name): $($e.FullName) is outside BepInEx/" }
                    if ($seen[$e.FullName]) { throw "$($e.FullName) is in both $($seen[$e.FullName]) and $($b.C.name)" }
                    $seen[$e.FullName] = $b.C.name
                    $out = $archive.CreateEntry($e.FullName, [IO.Compression.CompressionLevel]::Optimal)
                    $out.LastWriteTime = $e.LastWriteTime
                    $in = $e.Open(); $os = $out.Open()
                    try { $in.CopyTo($os) } finally { $os.Dispose(); $in.Dispose() }
                }
            } finally {
                $src.Dispose()
            }
        }
        $out = $archive.CreateEntry("$($pack.prefix)-README.md", [IO.Compression.CompressionLevel]::Optimal)
        $os = $out.Open()
        try { $os.Write($readmeBytes, 0, $readmeBytes.Length) } finally { $os.Dispose() }
    } finally {
        $archive.Dispose()
    }
    "Release archive: $zipPath ($($seen.Count + 1) files, $((Get-Item $zipPath).Length) bytes)"
}
