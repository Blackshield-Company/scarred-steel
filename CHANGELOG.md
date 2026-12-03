# Changelog

All notable changes to this project are documented here. Versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- Per-item wear, an option (off by default). Switch it in Inspect Gear ("Use per-item wear" / "Use player-wide wear"). Wear then follows the weapon in your right hand and the body armor you wear: each base item keeps its own wear, tier and Hardened flag, and swapping gear swaps them, with no notice. Repairs fix the equipped item. Up to 64 items are remembered. Copies of the same base item share wear (base-game Papyrus can't tell them apart without SKSE).
- In per-item mode, worn gear sells for less and repaired gear is worth more again: merchants pay 90% / 75% / 60% at tiers 1 / 2 / 3 and 115% for ember-hardened gear, through a hidden perk (Mod Sell Prices). Inventory values are unchanged.
- In per-item mode, wear notices come only from the gear you have equipped.

### Changed
- The README, the Nexus description and the intro message now say up front that wear is player-wide by default. The repair menus say which item they repair in per-item mode. Inspect Gear shows the wear mode.
- Documented that the ember-hardened 115% sell multiplier stacks with the wear-tier multipliers (a hardened Nicked or Scuffed item sells for 103.5%).

### Fixed
- Per-item wear: a late unequip of the old cuirass no longer writes zero wear onto the piece just equipped. `SwapArmor(None)` returns if that piece is already `curArmor` and still worn.

### Compatibility
- Existing saves keep player-wide wear and their counters. 6 new records (FormIDs 0x826 to 0x82B), no FormID changed, no vanilla record edited. New script properties are filled from the plugin on load.

### Fixed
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
