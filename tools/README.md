# Deal or Force examples

These three files were written for the data formats of
[Deal or Force](https://github.com/Bayte-Realization/deal-or-force). They show what each
language could do for one game's content; they are not part of the kit's adapters, have no
build recipe or probe here, and no result in `reports/` covers them.

| Folder | Language | What it is |
| --- | --- | --- |
| `kotlin_content_dsl` | Kotlin | a typed builder and validator for the game's events, decisions and modifiers |
| `luau_formulas` | Luau | a pure formula module over a read-only nation snapshot (`.mod.luau`) |
| `nim_map_validator` | Nim | a checker for the game's province, claim and region files |

The Kotlin and Nim files carry a GPL-3.0-or-later SPDX header; the Luau file has none and
falls under the repository's `LICENSE`.
