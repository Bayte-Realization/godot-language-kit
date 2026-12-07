# Godot language kit

Other programming languages for Godot 4.8 .NET projects on Windows x86_64: build recipes,
small example extensions, compatibility patches, probes and dated evidence for **F#, Rust,
Luau, Lua, Odin, Zig, Go, Nim, Kotlin, Godot Sandbox and Python**.

The kit was written for the strategy game [Deal or Force](https://github.com/Bayte-Realization/deal-or-force)
and lived there as the `LanguageKit/` folder. This repository keeps that folder's Git history
(8 commits, 20 October to 18 November 2026; their messages describe the game commits they came
from).

[Русская версия](README.ru.md) · longer guides: [GUIDE.md](GUIDE.md), [GUIDE_RU.md](GUIDE_RU.md)

## What it is and what it is not

- It is not a Godot distribution. It does not replace the editor executable or GodotSharp.
- GDExtensions are loaded **per project**. DLLs placed next to the editor do not register a
  language in every project.
- F# is a .NET library called through a small C# bridge, not a new scene-script language.
  Rust, Nim, Odin, Zig and Go register native classes; they are not script languages either.
  Luau and Lua are `ScriptLanguageExtension`s with their own script resources. Kotlin runs on
  godot-jvm and needs Java.
- No upstream source and no binary is committed. `Fetch` clones each binding at the commit
  pinned in `sources.lock.json`; the build scripts produce the DLLs under `.cache/`.
- Native, JVM and .NET code runs with full access to the host. A language binding is not a
  sandbox for downloaded mods; Godot Sandbox is the only adapter meant for that, and its probe
  here is a smoke test, not a security review.

## Languages and evidence

Last verified engine: **Godot 4.8 Beta3 .NET, `4.8.beta3.mono.official.c51ff06e8`, on
16 November 2026** ([report](reports/beta3-2026-11-16.md)). Every result below is from that
run unless it says otherwise.

| Language | Upstream binding (pin in `sources.lock.json`) | How it plugs in | Beta3 result |
| --- | --- | --- | --- |
| F# | none; template in `adapters/fsharp`, `Godot.NET.Sdk/4.8.0-beta.3` | .NET library through a C# bridge | probe passed |
| Rust | godot-rust/gdext v0.5.5 | GDExtension, API generated from the engine (`api-custom`) | rebuilt, probe passed |
| Luau | Fumohouse/godot-luau-script (archived upstream) + five patches | ScriptLanguageExtension, `.luau` | rebuilt from the Beta3 API dump; passed in the editor build and in an exported release build |
| Lua 5.4 | gilzoide/lua-gdextension | ScriptLanguageExtension, `.lua` | rebuilt (editor target only), probe passed; binds against its bundled godot-cpp 4.6 API |
| Odin | dresswithpockets/odin-godot | direct C ABI GDExtension | rebuilt, probe passed |
| Zig | gdzig/gdzig | GDExtension | rebuilt with Zig 0.17.0, probe passed; bindings come from gdzig's vendored 4.7.2 API |
| Go | graphics.gd | GDExtension, cgo `c-shared` | rebuilt with Go 1.27.3 and `zig cc`, probe passed |
| Godot Sandbox | libriscv/godot-sandbox `main` after v0.60 | RISC-V sandbox GDExtension | whole addon built from source, smoke probe passed |
| Nim | godot-nim/gdext-nim | GDExtension | a DLL built on Beta1 loaded and passed; **not rebuilt** |
| Kotlin | utopia-rise/godot-jvm | JVM GDExtension | a build made on Beta1 loaded and passed with JDK 25; **not rebuilt** |
| Python | niklas2902/py4godot 4.7-alpha21 | Cython GDExtension | **failed**: 4294967297 arrives as 1, 3 objects leak, 4 classes stay registered at exit |
| Python (second track) | touilleMan/godot-python, `godot4-meson` branch | — | only the API parser was tested (8 tests); no build, no runtime claim |

F#, Luau, Rust, Nim, Odin and Kotlin also passed together in one project and one process
(`LANGUAGE_WORKBENCH_PASS languages=fsharp,luau,rust,nim,odin,kotlin failures=0`).

Older evidence: Godot 4.8 Beta1 (`4.8.beta1.mono.official.4d10419ca`), joint run of 16 October
2026 ([native bindings](reports/native-bindings.md), [Luau and F#](reports/luau-fsharp.md),
[JVM and Sandbox](reports/jvm-sandbox.md)); Beta2 (`4.8.beta2.mono.official.cafc17a19`),
29 October and 14 November 2026 ([runtime](reports/beta2-runtime-2026-10-29.md),
[languages](reports/languages-2026-10-29.md), [F#](reports/fsharp-beta2-2026-11-14.md)).
The `verification` and `verification_history` records in `sources.lock.json` hold the same
results per engine; `language-kit.ps1 -Action Doctor` prints them.

What a pass means: the language registered, a few calls returned the expected values (including
the 64-bit value 4294967297 where the probe has it), instances were created and released, and
Godot exited with code 0 and no `ERROR` line. Not covered: the full engine API, hot reload,
exported builds (except Luau), other operating systems, network determinism, untrusted code.
A passing probe is not a speed result either: in the one real workload tried (ownership
connectivity on a 35 295-province map) Rust and Odin matched C# but did not beat its median.

Known engine issue: a first cold `--headless --import` exits with `-1073741819` on Beta2 and
Beta3 even for an empty project. The kit's scripts run a short headless editor start first,
then the import (`Invoke-KitEditorBootstrap` in `kit-common.ps1`).

## Quick start (Windows x86_64)

You need PowerShell 7, Git, the .NET 10 SDK and the **.NET (mono) build of Godot 4.8 whose
`--version` equals `engine.version` in `sources.lock.json`**. Each adapter lists its compilers
in `adapters/<language>/README.md`: MSVC C++ build tools and the Windows SDK for Rust, Odin,
Nim, Luau, Lua and Kotlin; SCons for Luau, Lua and Kotlin; Java and Gradle for Kotlin;
w64devkit (unpacked with 7-Zip) and Zig for Sandbox.

```powershell
git clone <this repository> godot-language-kit
cd godot-language-kit

# These two need no engine and no compiler.
./tests/kit-tests.ps1
./tests/probe-contracts.ps1

# The folder that holds Godot_v4.8-..._mono_win64_console.exe.
$env:GODOT_LANGUAGE_KIT_ENGINE = 'D:/Engines/Godot_v4.8-beta3_mono_win64'
./language-kit.ps1 -Action Doctor

# F# needs only the .NET SDK.
./language-kit.ps1 -Action Build -Languages fsharp
./language-kit.ps1 -Action Probe -Languages fsharp

# Portable Go 1.27.3, Zig 0.17.0 and Rust 1.99.1 into .cache/toolchains, checked by SHA-256.
./workbench/install-portable-toolchains.ps1
./workbench/build-local.ps1 -Languages rust,zig,go -Probe
./workbench/verify-beta3.ps1 -Languages rust,zig,go
```

The engine folder is taken from `-EngineDirectory`, then from the `GODOT_LANGUAGE_KIT_ENGINE`
environment variable, then from `engine.directory` in `sources.lock.json`
(`C:/GodotEngineNet 4.8-Beta3`, the folder on the author's machine). Every script refuses an
engine whose version differs from the lock. Paths such as `C:/GodotEngineNet 4.8-Beta3` or
`C:/Temp/...` in `reports/` and in the adapter READMEs are records of the author's runs;
replace them with your own.

Build output, pinned sources, toolchains, probe projects and logs go to `.cache/`, which Git
ignores. To keep an installed copy beside an editor:
`./language-kit.ps1 -Action InstallKit` copies the sources (never binaries) to
`<engine folder>/LanguageKit` and refuses to overwrite a differing file. `create-workbench.ps1`
combines built addons into one fresh project (`-EditorBootstrap -Probe` checks them together);
`Open Workbench.cmd` opens that project and needs `JAVA_HOME` for Kotlin.

## Moving to a new Godot build

**Deal or Force moved to Godot 4.8 RC2 .NET (`4.8.rc2.mono.official.5ba7e0ac4`) on 7 December
2026. This kit has not been verified on any build after Beta3: not the later betas, not RC1,
not RC2.** Until someone repeats the steps below, the scripts refuse RC2, and the Doctor shows
the Beta3 results as history, not as RC2 evidence.

The steps, as they were done for Beta3:

1. Dump the new engine's interface in an empty folder outside any project:
   `& '<console exe>' --headless --dump-extension-api` writes `extension_api.json`, and
   `--dump-gdextension-interface` writes `gdextension_interface.h`. Compare them with the
   previous build's dumps. From Beta2 to Beta3 the header was byte-identical and the API changed
   in two places (`Line3D` became `LineBase3D`; `Node.replace_by` lost an argument).
2. In `sources.lock.json`, change `engine` (version, directory, executable, `gui_sha256`) and
   move the current `verification` entries under the old engine's key in
   `verification_history`.
3. F#: the SDK in `adapters/fsharp/template/LanguageKitFSharp.csproj` (for RC2,
   `Godot.NET.Sdk/4.8.0-rc.2`) and the version pattern in `adapters/fsharp/build.ps1`. Luau and
   Lua: the accepted versions in `adapters/luau/build.ps1` and `adapters/lua/build.ps1`.
4. Rebuild. Rust (`api-custom`) and Luau dump the API from the engine during the build, so they
   regenerate on their own. Zig, Go and Lua use API snapshots bundled with their bindings; Odin
   and Sandbox use the C interface directly; they work on a new build only while that interface
   stays compatible. Nim and Kotlin need their own compilers (not present on the author's
   machine at Beta3). For the Python parser track run `adapters/python-meson/review.ps1` on the
   new dump.
5. Probe each language (`language-kit.ps1 -Action Probe`, `workbench/build-local.ps1 -Probe`,
   `workbench/verify-beta3.ps1`; the name is historical, it takes `-EngineDirectory`), then
   record the results: a dated report in `reports/`, new `verification` entries, and the
   expectations in `tests/kit-tests.ps1`, which check that the evidence names the pinned engine.

The game repository keeps the original notes in
`docs/GODOT_BETA3_SWITCH_2026_11_15_RU.md` and `docs/GODOT_RC2_SWITCH_2026_12_07_RU.md`.

## Layout

| Path | Contents |
| --- | --- |
| `adapters/<language>/` | `build.ps1`, `probe.ps1`, templates, patches, upstream licence |
| `language-kit.ps1` | `Doctor`, `Fetch`, `Build`, `Probe`, `InstallKit` |
| `kit-common.ps1`, `workbench/` | shared functions, local builds, verification, portable toolchains |
| `create-workbench.ps1`, `open-workbench.ps1` | the combined workbench project (`projects/AllSix`, not in Git) |
| `sources.lock.json` | upstream pins, adapter list, results per engine |
| `toolchains.windows.lock.json` | portable compilers with SHA-256 |
| `reports/` | dated results, including failures |
| `tests/` | `kit-tests.ps1` and `probe-contracts.ps1` (no engine needed); `game-isolation.ps1` (Deal or Force only) |
| `GUIDE.md`, `GUIDE_RU.md` | longer guide; its tables describe the Beta2 pass |
| `START_HERE_RU.md` | the author's installed copy on Beta3 |

### Deal or Force examples

These parts were written for the game and are not needed to use the kit:

- `kernels/ownership`: a Rust and an Odin implementation of one map computation with a C#
  reference; they build and test here, the timing host is in the game repository.
- `kernels/raster_overlay/odin`: an Odin province overlay packer.
- `experiments/assault-rules`: F# combat rules compared with the game's C#; needs a game
  checkout (`-p:DealOrForceRoot=<path>`).
- `tools/`: a Kotlin content builder, a Luau formula module and a Nim map validator for the
  game's data.
- `tests/game-isolation.ps1`: checks that the game's project does not compile the kit.
- The Luau `-Suffixes lua-and-luau` build and `probe.ps1 -EngineModDirectory`: the game's mod
  format, with a bundled copy of its mod template.

## Licence

The kit's own code is licensed under the GNU General Public License version 3 ([LICENSE](LICENSE));
individual files state `GPL-3.0-only` or `GPL-3.0-or-later` in their SPDX headers. Upstream
bindings are not part of this repository: `Fetch` downloads them at the pinned commits and they
keep their own licences. No claim is made to authorship of the upstream bindings. The notices
that the build scripts copy next to each built addon are kept in the adapter folders.

| Project | Used by | Licence | Notice in this repository |
| --- | --- | --- | --- |
| [godot-rust/gdext](https://github.com/godot-rust/gdext) | Rust | MPL-2.0 | `adapters/rust/upstream-LICENSE.txt` |
| [godot-nim/gdext-nim](https://github.com/godot-nim/gdext-nim) | Nim | MIT | `adapters/nim/upstream-LICENSE.txt` |
| [dresswithpockets/odin-godot](https://github.com/dresswithpockets/odin-godot) | Odin | Apache-2.0 | `adapters/odin/upstream-LICENSE.txt` |
| [utopia-rise/godot-jvm](https://github.com/utopia-rise/godot-jvm) | Kotlin | MIT | `adapters/kotlin/licenses/` |
| [libriscv/godot-sandbox](https://github.com/libriscv/godot-sandbox) | Sandbox | BSD-3-Clause | `adapters/sandbox/licenses/` |
| [Fumohouse/godot-luau-script](https://github.com/Fumohouse/godot-luau-script) | Luau | MIT | `adapters/luau/LICENSE.txt`, `COPYRIGHT.txt` |
| [gilzoide/lua-gdextension](https://github.com/gilzoide/lua-gdextension) | Lua | MIT | `adapters/lua/LICENSE` |
| [gdzig/gdzig](https://github.com/gdzig/gdzig) | Zig | MIT | `adapters/zig/upstream-LICENSE.txt` |
| [quaadgras/graphics.gd](https://github.com/quaadgras/graphics.gd) | Go | MIT | `adapters/go/upstream-LICENSE.txt` |
| [niklas2902/py4godot](https://github.com/niklas2902/py4godot) | Python | MIT | — |
| [touilleMan/godot-python](https://github.com/touilleMan/godot-python) (`godot4-meson`) | Python parser track | MIT | `adapters/python-meson/upstream-LICENSE.txt` |

The bundled notices also cover components inside those projects: godot-cpp (MIT) in the Luau,
Kotlin and Sandbox builds, Luau (MIT) inside godot-luau-script, and libriscv (BSD-3-Clause)
inside Godot Sandbox. Portable compilers in `toolchains.windows.lock.json` are downloaded from
their official releases and are never committed.

## Origin

Made for [Deal or Force](https://github.com/Bayte-Realization/deal-or-force), a strategy game
on Godot 4.8 .NET (GPL-3.0). What the game itself adopted from these trials lives in the game
repository, not here.
