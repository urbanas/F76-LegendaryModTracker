# Legendary Mod Tracker (Fallout 76)

Marks every legendary mod you have already learned with a **√**, so you never buy one you know again.

- Player vendors and the container/stash screen: `★ Aristocrat's √`
- Weapon/armor inspect screen, CURRENT MODS list: `Berserker's ★ √`

Nexus Mods: https://www.nexusmods.com/fallout76/mods/4506

## How it works

The game only shows your learned legendary mods at the **Tinkerer's Workbench**. In crafting mode, the
mod list of each `LEGENDARY MOD ★`..`★★★★` category holds every mod of that tier: entries with
`filterFlag 1` are learned (shown), and `2` are not learned (hidden).

| File | Script | Role |
|---|---|---|
| `interface/examinemenu.swf` | `ExamineMenu.as` | While a legendary category is open, saves the learned names of that tier |
| | `CurrentModListEntry.as` | Adds √ to the inspect screen's CURRENT MODS list |
| `interface/securetrade.swf` | `ItemListEntry.as` | Adds √ to vendor/container item names; with Better Containers, wraps its list panels' `rowInfo` to show its learned check |
| | `SecureTrade.as` | Declares `__SFCodeObj` so the storage API attaches to the menu; carries Loot Excluder's module bridge (`azosi*`) |

All additions are marked `lmk` (search for `lmk` and `__SFCodeObj`); the `azosi` / `AZOSI_` parts are
[Loot Excluder](https://www.nexusmods.com/fallout76/mods/4354)'s bridge, copied unchanged from its `securetrade.swf`. The rest of each file is the game's
own decompiled class. FFDec needs the complete class to re-import it.

**Storage:** the list is saved via the xScal / ZFE `__SFCodeObj.modStorage.save/load` API to
`Data\modsdata\legendarymods_known.json`:

```json
{"v":1,"t1":"¬ Aristocrat's|¬ Anti-Armor|...","t2":"...","t3":"...","t4":"..."}
```

The star is char 172 (`¬`) in the game font. Names are matched with `lmkKey()`, which counts the stars
and then compares the trimmed rest. This works with or without a space after the stars (Chinese,
Japanese and German write none). The tier is detected by counting stars, so it does not depend on the
game language. √ is U+221A, because the game font has no ✓.

**Requirements at runtime:** [xScal](https://www.nexusmods.com/fallout76/mods/4183) 0.4.31+ **or**
[ZFE](https://www.nexusmods.com/fallout76/mods/4065) 0.25.0+ (both are a `dxgi.dll`, so use only one).

## Loot Excluder compatibility

Loot Excluder also replaces `securetrade.swf`, and only one copy loads. Its copy is vanilla plus a small
loader for its modules (`lootexcluder/*.swf`), so ours is built on Loot Excluder's `SecureTrade.as`
(byte-identical decompile) and `ItemListEntry.as` keeps its `SecureTrade.AZOSI_Decorate` call. Both mods
then work, as long as `LegendaryModTracker.ba2` is listed **after** `LootExcluder.ba2` in
`sResourceArchive2List` (Loot Excluder's own copy has no tracker code, so if it loads last the √ disappears
from containers and vendors). Without Loot Excluder installed, the loader finds no modules and does
nothing. After a Loot Excluder update, re-export its `securetrade.swf` and compare.

## Building

Needs Java 21, [JPEXS FFDec](https://github.com/jindrapetrik/jpexs-decompiler) and Python 3.

```powershell
.\build.ps1                    # -> dist\LegendaryModTracker.ba2 + dist\LegendaryModTracker-1.7.zip
.\build.ps1 -Install           # also copies the .ba2 into the game's Data folder
.\build.ps1 -Version 1.4 -GameDir "D:\Games\Fallout76"
```

The script:
1. extracts the **current** vanilla `examinemenu.swf` and `securetrade.swf` from
   `Data\SeventySix - Interface.ba2` (`tools\ba2list.py`)
2. imports the classes in `src\<menu>\scripts\` over them (`ffdec -importScript`)
3. packs both into a BA2 (`tools\ba2write.py`). The BA2 is uncompressed GNRL with record flags 0x100100,
   because compressed records crash FO76 at startup.

### After a game update

If Bethesda changed one of the four classes, re-apply the `lmk` parts to the new version:

```powershell
java -jar ffdec.jar -export script out\ work\vanilla\interface\securetrade.swf
```

Compare `out\scripts\SecureTrade.as` with `src\securetrade\scripts\SecureTrade.as` (only the `lmk` /
`__SFCodeObj` lines are ours), update `src\`, then rebuild.

### Tools

- `tools\ba2list.py <archive> [filter] [outdir]`: list or extract files from a BA2
- `tools\ba2write.py build <out.ba2> path=file ...` / `check <ba2>`: write or verify a GNRL BA2
  (name hash = CRC32 reflected, init 0, no final xor)
- `tools\swfstr.py <swf> <regex>`: list identifiers in a SWF (quick look for class and field names)
- `tools\gen_aliases.py [game dir]`: rewrites the `LMK-ALIASES` block in `ExamineMenu.as` and
  `ItemListEntry.as`. Some translations (e.g. Chinese) name the effect on an item differently from
  the crafted legendary mod. The script pairs them through the crafting recipes in `SeventySix.esm`
  (COBJ: created OMOD + LegendaryShard component) for all 13 languages, so both names get the same
  key. Merges that would join two different effects are skipped and printed. Re-run it after game
  updates, then rebuild. `tools\esmlite.py` is the small ESM / .strings reader it uses.

## License

MIT, see [LICENSE](LICENSE).
