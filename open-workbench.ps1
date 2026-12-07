#requires -Version 7.0
param(
    [string]$EngineDirectory,
    [string]$ProjectDirectory = (Join-Path $PSScriptRoot 'projects/AllSix'),
    # Tested with JDK 25 (Eclipse Adoptium 25.0.2.10); any JDK whose bin/server/jvm.dll exists.
    [string]$JavaHome = $env:JAVA_HOME
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'kit-common.ps1')
$engine = Get-KitEngine $EngineDirectory
$lock = Read-KitLock $PSScriptRoot
if ($engine.Version -ne $lock.engine.version) { throw 'Select the reviewed engine version.' }
if (-not (Test-Path -LiteralPath (Join-Path $ProjectDirectory 'project.godot'))) { throw 'Create/install the AllSix workbench first.' }
if (-not $JavaHome -or -not (Test-Path -LiteralPath (Join-Path $JavaHome 'bin/server/jvm.dll'))) { throw 'Select a valid Java home with -JavaHome.' }
# Deliberately opens an interactive editor only when the user runs this launcher.
# It never closes, restarts or changes another editor or the original game project.
& $engine.Executable --editor --path $ProjectDirectory "--jvm-path=$JavaHome"
