# Deal or Force only: checks that the game's .csproj, with this kit copied to <game>/LanguageKit,
# compiles none of the kit's examples. Pass the game checkout root or set DEAL_OR_FORCE_ROOT.
param([string]$GameRoot = $env:DEAL_OR_FORCE_ROOT)
if (-not $GameRoot) { throw 'Pass -GameRoot <Deal or Force checkout> or set DEAL_OR_FORCE_ROOT.' }
$ErrorActionPreference = 'Stop'
$project = Join-Path $GameRoot 'DealOrForce.csproj'
if (-not (Test-Path -LiteralPath $project)) { throw 'Pass the game repository root, not an installed standalone kit.' }
$output = @(& dotnet msbuild $project -nologo '-getItem:Compile,Content,None') -join "`n"
if ($LASTEXITCODE -ne 0) { throw 'Could not evaluate the real game project.' }
$items = ($output | ConvertFrom-Json).Items
foreach ($kind in @('Compile','Content','None')) {
    $leaked = @($items.$kind | Where-Object { $_.Identity -match '(^|[\\/])LanguageKit[\\/]' })
    if ($leaked.Count) { throw "LanguageKit leaked into $kind`: $($leaked[0].Identity)" }
}
if (-not @($items.Compile | Where-Object { $_.Identity -match 'Scripts[\\/]DealOrForceGame.cs$' }).Count) {
    throw 'The game itself was excluded along with the examples.'
}
Write-Host 'GAME_KIT_ISOLATION_PASS compile=true content=true none=true real_game_sources=true'
