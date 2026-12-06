# Changelog

All notable changes to this project are documented here. Versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.2.4] - 2026-12-06

Still early beta. A tester reported on 0.2.3 that unarmed fist-fighting still wore your weapon. This release stops unarmed swings from adding weapon wear. Armed swings, bow shots and armor wear are unchanged. 0.2.4 itself has not been playtested in game yet, so its in-game behavior has not been verified.

### Fixed
- Bare-fist punches no longer add weapon wear in player-wide or per-item mode. A swing counts only with a weapon equipped in the swinging hand; `arrowRelease` uses the right-hand weapon check.

## [0.2.3] - 2026-12-05

Still early beta. This release counts wear on modded body armor that uses ArmorHeavy, ArmorLight or ArmorClothing, and the wear notices and Active Effects now say "weapon" instead of "blade." 0.2.3 itself has not been playtested in game yet.

### Fixed
- Armor wear was skipped for body pieces that do not carry `ArmorCuirass` or `ClothingBody`. Many armor mods use `ArmorHeavy`, `ArmorLight` or `ArmorClothing` instead. Hits now also count while one of those class keywords is worn, and per-item wear treats such a piece as body armor unless it also has a helmet, hood, gloves, boots, shield or jewelry keyword. A slot mask still needs SKSE, so a piece with no body or class keyword is still skipped. Those class keywords also appear on shields, helmets, gloves and boots, so in player-wide mode wear can also count when only a class-tagged shield, helmet, gloves or boots is worn.

### Changed
- Wear hints now say "weapon" instead of "blade" ("Your weapon is nicked (Nicked)", and the same for Dulled, Blunted, and "keen again"), so the notice is right for a warhammer, a bow, or any other weapon type. The Nicked, Dulled and Blunted abilities shown in Active Effects now say "Your weapon is nicked.", "Your weapon is dulled." and "Your weapon is blunted."

## [0.2.2] - 2026-12-04

Still early beta. This release fixes per-item workbench repair so it no longer applies to an unequipped item, such as a hood that had become the tracked body armor. After you turn per-item wear on, re-equip your body armor once so it is tracked. Not playtested in game yet.

### Fixed
- Per-item wear: a workbench repair no longer applies to an unequipped item, or to a helmet or hood that had become the current body armor. Repair, inspect, load and the delayed equip re-check require the current armor to still be worn and to be body armor. If a hood or other non-body item was the tracked piece, its held wear moves onto the next body armor you equip, replacing that piece's stored wear once. If the current body piece is no longer worn, its wear is stored and you are asked to re-equip. A late unequip still cannot write zero wear onto a piece a later equip already made current. There is no inventory walk; this mod stays SKSE-free, so an already-worn cuirass cannot be discovered automatically.

### Changed
- Per-item wear treats body armor as a cuirass (`ArmorCuirass`) or a clothing body piece (`ClothingBody`). Helmets, hoods, circlets, gloves, boots, shields and jewelry are not tracked when they also carry a head, hand, feet, shield or jewelry keyword, even if a mod tags them with `ArmorCuirass` as well. A hooded robe (`ClothingBody` plus a head keyword) still counts as body armor. A hood tagged only `ArmorCuirass`, with no head keyword, still counts as body armor, because a slot mask needs SKSE. Hits also count while a `ClothingBody` piece is worn.
- After you turn per-item wear on, re-equip your body armor once so it is tracked. Worn body armor cannot be read without SKSE until that equip event.
- The repair menus explain that wear is a counter and show the tier thresholds. A finished repair says "Your weapon was repaired." or "Your body armor was repaired." (the item's own name is not available without SKSE). If the current body piece is missing or is no longer worn, the workbench says "Re-equip your body armor to repair it."

## [0.2.1] - 2026-12-03

Still early beta. This release adds an optional per-item wear mode, documents sell-price stacking, and ships the lowercase Data-folder fix from master. 0.2.1 itself has not been playtested in game yet.

### Added
- Per-item wear, an option (off by default). Switch it in Inspect Gear ("Use per-item wear" / "Use player-wide wear"). Wear then follows the weapon in your right hand and the body armor you wear: each base item keeps its own wear, tier and Hardened flag, and swapping gear swaps them, with no notice. Repairs fix the equipped item. Up to 64 items are remembered. Copies of the same base item share wear (base-game Papyrus can't tell them apart without SKSE).
- In per-item mode, worn gear sells for less and repaired gear is worth more again: merchants pay 90% / 75% / 60% at tiers 1 / 2 / 3 and 115% for ember-hardened gear, through a hidden perk (Mod Sell Prices). Inventory values are unchanged.
- In per-item mode, wear notices come only from the gear you have equipped.

### Changed
- The README, the Nexus description and the intro message now say up front that wear is player-wide by default. The repair menus say which item they repair in per-item mode. Inspect Gear shows the wear mode.
- Documented that the ember-hardened 115% sell multiplier stacks with the wear-tier multipliers (a hardened Nicked or Scuffed item sells for 103.5%).

### Fixed
- Per-item wear: a late unequip of the old cuirass no longer writes zero wear onto the piece just equipped. `SwapArmor(None)` returns if that piece is already `curArmor` and still worn.
- The FOMOD now installs its Data folders in lowercase (`scripts/`, `seq/`, `sound/`, `sound/voice/`). The game opens them by their lowercase names. On Linux (Proton), a Data folder that also holds a capitalised copy of one of them from another mod is read only from the exact-case folder, so the compiled scripts, the SEQ file or the voice files could go unread. Nothing changes on Windows, where folder case does not matter. No FormIDs changed.

## [0.2.0] - 2026-10-13

### Added
- Wear hints. When a weapon or armor counter crosses a tier, a notice names that tier: "Your blade is nicked (Nicked)", "Your blade is dulling (Dulled)", "Your blade is blunted (Blunted)", "Your blade is keen again (Keen)", and the armor lines "Your armor is scuffed (Scuffed)", "Your armor is dented (Dented)", "Your armor is battered (Battered)", "Your armor is sound again (Sound)". On by default (`SCS_WearHints` is 1). Turn them off or on from Inspect Gear, or with `set SCS_WearHints to 0` in the console. Repair notices are not gated.

### Changed
- Tier notification wording now includes the tier name in parentheses, and a return to tier 0 says "keen again" / "sound again".

## [0.1.0] - 2026-10-13

Early beta. First public release. It passes every automated check in the build (Papyrus compile, plugin validation, byte-exact round trip, SEQ check, FOMOD schema) but has not been playtested in game yet. Please report problems on the Nexus page or on GitHub.

### Added
- Player weapon wear and armor wear, as two counters. Combat swings and hits raise them. Tiers apply a detrimental ability. Counters cap at the tier 3 threshold.
- The lesser power "Inspect Gear", granted once at the start by a Start Game Enabled quest, with a one-time intro note.
- Repair at a vanilla grindstone (weapon) or workbench (armor). Smithing at `SCS_FullRepairSkill` clears the counter; below that it drops one tier. Costs iron and leather strips.
- Ember repair when Ember Smithing is installed (soft check, no master): the same materials plus charcoal and fire salts, a full clear, and Hardened (wear builds at half rate until the next repair of that kind).
- Settings as console globals.
- `SEQ/ScarredSteel.seq` for the Start Game Enabled controller quest.
- FOMOD installer with optional Papyrus sources.
