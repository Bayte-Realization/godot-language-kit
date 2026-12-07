# Языковой комплект для Godot

Другие языки программирования для проектов на Godot 4.8 .NET под Windows x86_64: рецепты сборки,
небольшие примеры расширений, патчи совместимости, пробы и датированные результаты для **F#, Rust,
Luau, Lua, Odin, Zig, Go, Nim, Kotlin, Godot Sandbox и Python**.

Комплект написан для стратегии [Deal or Force](https://github.com/Bayte-Realization/deal-or-force)
и жил в ней папкой `LanguageKit/`. В этом репозитории сохранена история этой папки (8 коммитов
с 20 октября по 18 ноября 2026 года; их сообщения описывают коммиты игры, из которых они взяты).

[English version](README.md) · подробные руководства: [GUIDE_RU.md](GUIDE_RU.md), [GUIDE.md](GUIDE.md)

## Что это и чем это не является

- Это не сборка Godot. Комплект не заменяет исполняемый файл редактора и GodotSharp.
- GDExtension подключается **в каждом проекте отдельно**. DLL рядом с редактором не добавляют
  язык во все проекты.
- F# — это библиотека .NET, которую вызывает небольшой мост на C#, а не новый язык скриптов сцены.
  Rust, Nim, Odin, Zig и Go регистрируют нативные классы и тоже не становятся языками скриптов.
  Luau и Lua — это `ScriptLanguageExtension` со своими ресурсами скриптов. Kotlin работает через
  godot-jvm и требует Java.
- Исходники сторонних связок и бинарные файлы в репозиторий не входят. `Fetch` клонирует каждую
  связку на коммите из `sources.lock.json`, а скрипты сборки кладут DLL в `.cache/`.
- Нативный код, JVM и .NET получают полный доступ к компьютеру. Языковая связка не песочница
  для скачанных модов; для этого предназначен только Godot Sandbox, и его проба здесь — проверка
  работоспособности, а не аудит безопасности.

## Языки и результаты

Последний проверенный движок: **Godot 4.8 Beta3 .NET, `4.8.beta3.mono.official.c51ff06e8`,
16 ноября 2026 года** ([отчёт](reports/beta3-2026-11-16.md), на английском). Все результаты ниже —
из этого прогона, если не сказано иное.

| Язык | Сторонняя связка (пин в `sources.lock.json`) | Как подключается | Результат на Beta3 |
| --- | --- | --- | --- |
| F# | нет; шаблон в `adapters/fsharp`, `Godot.NET.Sdk/4.8.0-beta.3` | библиотека .NET через мост на C# | проба прошла |
| Rust | godot-rust/gdext v0.5.5 | GDExtension, API генерируется из движка (`api-custom`) | пересобран, проба прошла |
| Luau | Fumohouse/godot-luau-script (архив) и пять патчей | ScriptLanguageExtension, `.luau` | пересобран по дампу API Beta3; прошёл в сборке редактора и в экспортированной release-сборке |
| Lua 5.4 | gilzoide/lua-gdextension | ScriptLanguageExtension, `.lua` | пересобран (только цель editor), проба прошла; связка использует свой godot-cpp с API 4.6 |
| Odin | dresswithpockets/odin-godot | GDExtension напрямую через C ABI | пересобран, проба прошла |
| Zig | gdzig/gdzig | GDExtension | пересобран Zig 0.17.0, проба прошла; привязки взяты из встроенного в gdzig API 4.7.2 |
| Go | graphics.gd | GDExtension, cgo `c-shared` | пересобран Go 1.27.3 и `zig cc`, проба прошла |
| Godot Sandbox | libriscv/godot-sandbox, `main` после v0.60 | GDExtension с песочницей RISC-V | весь аддон собран из исходников, проба прошла |
| Nim | godot-nim/gdext-nim | GDExtension | DLL, собранная на Beta1, загрузилась и прошла; **не пересобрана** |
| Kotlin | utopia-rise/godot-jvm | GDExtension на JVM | сборка с Beta1 загрузилась и прошла с JDK 25; **не пересобрана** |
| Python | niklas2902/py4godot 4.7-alpha21 | GDExtension на Cython | **провал**: 4294967297 приходит как 1, утекают 3 объекта, 4 класса остаются зарегистрированными при выходе |
| Python (второй путь) | touilleMan/godot-python, ветка `godot4-meson` | — | проверен только разбор API (8 тестов); ни сборки, ни запуска |

F#, Luau, Rust, Nim, Odin и Kotlin прошли и вместе, в одном проекте и одном процессе
(`LANGUAGE_WORKBENCH_PASS languages=fsharp,luau,rust,nim,odin,kotlin failures=0`).

Более ранние результаты: Godot 4.8 Beta1 (`4.8.beta1.mono.official.4d10419ca`), общий прогон
16 октября 2026 года ([нативные связки](reports/native-bindings.md), [Luau и F#](reports/luau-fsharp.md),
[JVM и Sandbox](reports/jvm-sandbox.md)); Beta2 (`4.8.beta2.mono.official.cafc17a19`), 29 октября
и 14 ноября 2026 года ([запуск](reports/beta2-runtime-2026-10-29.md),
[языки](reports/languages-2026-10-29.md), [F#](reports/fsharp-beta2-2026-11-14.md)). Записи
`verification` и `verification_history` в `sources.lock.json` хранят те же результаты по движкам,
их печатает `language-kit.ps1 -Action Doctor`.

Что значит «проба прошла»: язык зарегистрировался, несколько вызовов вернули ожидаемые значения
(включая 64-битное 4294967297 там, где проба его проверяет), экземпляры создались и освободились,
Godot завершился с кодом 0 и без строк `ERROR`. Не проверены: весь API движка, горячая
перезагрузка, экспортированные сборки (кроме Luau), другие ОС, детерминизм в сети, чужой код.
Прошедшая проба — и не замер скорости: на единственной реальной задаче (связность владений на
карте из 35 295 провинций) Rust и Odin совпали с C# по результату, но не обогнали его по медиане.

Известная проблема движка: первый «холодный» `--headless --import` завершается с кодом
`-1073741819` на Beta2 и Beta3 даже в пустом проекте. Скрипты комплекта сначала коротко запускают
редактор без окна, а затем импорт (`Invoke-KitEditorBootstrap` в `kit-common.ps1`).

## Быстрый старт (Windows x86_64)

Вам понадобятся PowerShell 7, Git, .NET 10 SDK и **сборка Godot 4.8 .NET (mono), у которой
`--version` совпадает с `engine.version` в `sources.lock.json`**. Компиляторы для каждого языка
перечислены в `adapters/<язык>/README.md`: MSVC C++ build tools и Windows SDK для Rust, Odin, Nim,
Luau, Lua и Kotlin; SCons для Luau, Lua и Kotlin; Java и Gradle для Kotlin; w64devkit (распаковывается
7-Zip) и Zig для Sandbox.

```powershell
git clone <адрес репозитория> godot-language-kit
cd godot-language-kit

# Этим двум не нужны ни движок, ни компиляторы.
./tests/kit-tests.ps1
./tests/probe-contracts.ps1

# Папка, в которой лежит Godot_v4.8-..._mono_win64_console.exe.
$env:GODOT_LANGUAGE_KIT_ENGINE = 'D:/Engines/Godot_v4.8-beta3_mono_win64'
./language-kit.ps1 -Action Doctor

# Для F# достаточно .NET SDK.
./language-kit.ps1 -Action Build -Languages fsharp
./language-kit.ps1 -Action Probe -Languages fsharp

# Переносимые Go 1.27.3, Zig 0.17.0 и Rust 1.99.1 в .cache/toolchains, с проверкой SHA-256.
./workbench/install-portable-toolchains.ps1
./workbench/build-local.ps1 -Languages rust,zig,go -Probe
./workbench/verify-beta3.ps1 -Languages rust,zig,go
```

Папка движка берётся из параметра `-EngineDirectory`, затем из переменной окружения
`GODOT_LANGUAGE_KIT_ENGINE`, затем из `engine.directory` в `sources.lock.json`
(`C:/GodotEngineNet 4.8-Beta3` — папка на машине автора). Любой скрипт откажется работать с движком
другой версии, чем в файле фиксации. Пути вроде `C:/GodotEngineNet 4.8-Beta3` или `C:/Temp/...`
в `reports/` и в README адаптеров — записи прогонов автора; подставляйте свои.

Результаты сборки, закреплённые исходники, компиляторы, пробные проекты и логи попадают в `.cache/`,
которую Git не отслеживает. Чтобы держать копию рядом с редактором, запустите
`./language-kit.ps1 -Action InstallKit`: команда копирует исходники (не бинарные файлы) в
`<папка движка>/LanguageKit` и не перезаписывает файлы, которые отличаются. `create-workbench.ps1`
собирает готовые аддоны в один новый проект (`-EditorBootstrap -Probe` проверяет их вместе);
`Open Workbench.cmd` открывает этот проект, для Kotlin ему нужен `JAVA_HOME`.

## Переход на новую сборку Godot

**7 декабря 2026 года Deal or Force перешла на Godot 4.8 RC2 .NET (`4.8.rc2.mono.official.5ba7e0ac4`).
Комплект не проверялся ни на одной сборке после Beta3: ни на следующих бетах, ни на RC1, ни на RC2.**
Пока кто-нибудь не повторит шаги ниже, скрипты откажутся работать с RC2, а Doctor покажет результаты
Beta3 как историю, а не как проверку RC2.

Шаги — так, как их проходили для Beta3:

1. Снимите дампы интерфейса нового движка в пустой папке вне любого проекта:
   `& '<console exe>' --headless --dump-extension-api` создаёт `extension_api.json`,
   `--dump-gdextension-interface` — `gdextension_interface.h`. Сравните их с дампами прошлой сборки.
   Между Beta2 и Beta3 заголовок совпал побайтно, а в API изменились два места (`Line3D` стал
   `LineBase3D`; у `Node.replace_by` пропал аргумент).
2. В `sources.lock.json` поменяйте `engine` (версию, папку, исполняемый файл, `gui_sha256`) и
   перенесите текущие записи `verification` в `verification_history` под ключ старого движка.
3. F#: SDK в `adapters/fsharp/template/LanguageKitFSharp.csproj` (для RC2 — `Godot.NET.Sdk/4.8.0-rc.2`)
   и шаблон версии в `adapters/fsharp/build.ps1`. Luau и Lua: допустимые версии в
   `adapters/luau/build.ps1` и `adapters/lua/build.ps1`.
4. Пересоберите. Rust (`api-custom`) и Luau снимают дамп API с движка во время сборки, поэтому
   обновляются сами. Zig, Go и Lua используют снимки API, встроенные в их связки; Odin и Sandbox
   работают с C-интерфейсом напрямую — на новой сборке они работают, только пока этот интерфейс
   совместим. Для Nim и Kotlin нужны их компиляторы (на Beta3 у автора их не было). Для разбора API
   Python запустите `adapters/python-meson/review.ps1` на новом дампе.
5. Прогоните пробы (`language-kit.ps1 -Action Probe`, `workbench/build-local.ps1 -Probe`,
   `workbench/verify-beta3.ps1` — имя историческое, скрипт принимает `-EngineDirectory`) и запишите
   результаты: датированный отчёт в `reports/`, новые записи `verification` и ожидания в
   `tests/kit-tests.ps1`, который проверяет, что результаты относятся к закреплённому движку.

Исходные заметки лежат в репозитории игры: `docs/GODOT_BETA3_SWITCH_2026_11_15_RU.md` и
`docs/GODOT_RC2_SWITCH_2026_12_07_RU.md`.

## Что где лежит

| Путь | Содержимое |
| --- | --- |
| `adapters/<язык>/` | `build.ps1`, `probe.ps1`, шаблоны, патчи, лицензия стороннего проекта |
| `language-kit.ps1` | `Doctor`, `Fetch`, `Build`, `Probe`, `InstallKit` |
| `kit-common.ps1`, `workbench/` | общие функции, локальная сборка, проверки, переносимые компиляторы |
| `create-workbench.ps1`, `open-workbench.ps1` | общий проект со всеми языками (`projects/AllSix`, не в Git) |
| `sources.lock.json` | пины сторонних проектов, список адаптеров, результаты по движкам |
| `toolchains.windows.lock.json` | переносимые компиляторы с SHA-256 |
| `reports/` | датированные результаты, включая провалы |
| `tests/` | `kit-tests.ps1` и `probe-contracts.ps1` (без движка); `game-isolation.ps1` (только для Deal or Force) |
| `GUIDE_RU.md`, `GUIDE.md` | подробное руководство; его таблицы описывают проход Beta2 |
| `START_HERE_RU.md` | установленная копия автора на Beta3 |

### Примеры из Deal or Force

Эти части написаны для игры, для работы с комплектом они не нужны:

- `kernels/ownership` — одна задача карты на Rust и Odin с эталоном на C#; собираются и тестируются
  здесь, а замер времени — в репозитории игры.
- `kernels/raster_overlay/odin` — упаковка слоя провинций на Odin.
- `experiments/assault-rules` — правила боя на F# в сравнении с C# игры; нужна копия игры
  (`-p:DealOrForceRoot=<путь>`).
- `tools/` — построитель контента на Kotlin, модуль формул на Luau и проверка карты на Nim для данных игры.
- `tests/game-isolation.ps1` — проверяет, что проект игры не компилирует комплект.
- Сборка Luau с `-Suffixes lua-and-luau` и `probe.ps1 -EngineModDirectory` — формат модов игры
  с вложенной копией её шаблона мода.

## Лицензия

Собственный код комплекта распространяется по GNU General Public License версии 3 ([LICENSE](LICENSE));
в SPDX-заголовках файлов указано `GPL-3.0-only` или `GPL-3.0-or-later`. Сторонние связки в
репозиторий не входят: `Fetch` скачивает их на закреплённых коммитах, и они сохраняют свои лицензии.
Авторство сторонних связок комплект себе не приписывает. Уведомления, которые скрипты сборки
кладут рядом с каждым собранным аддоном, хранятся в папках адаптеров.

| Проект | Для чего | Лицензия | Уведомление в репозитории |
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
| [touilleMan/godot-python](https://github.com/touilleMan/godot-python) (`godot4-meson`) | разбор API Python | MIT | `adapters/python-meson/upstream-LICENSE.txt` |

Вложенные уведомления покрывают и компоненты внутри этих проектов: godot-cpp (MIT) в сборках Luau,
Kotlin и Sandbox, Luau (MIT) внутри godot-luau-script и libriscv (BSD-3-Clause) внутри Godot Sandbox.
Переносимые компиляторы из `toolchains.windows.lock.json` скачиваются с официальных страниц выпусков
и в репозиторий не попадают.

## Откуда комплект

Сделан для [Deal or Force](https://github.com/Bayte-Realization/deal-or-force) — стратегии на
Godot 4.8 .NET (GPL-3.0). То, что игра взяла из этих опытов, живёт в репозитории игры, а не здесь.
