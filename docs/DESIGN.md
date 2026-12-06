# Design notes (v0.2.4, early beta)

## Records (44, FormIDs 0x800-0x82B, ESL-flagged, Skyrim.esm only, no overrides)

Nothing is placed in the world. No new cells. No vanilla record is edited.

| EditorID | FormID | Type | Purpose |
|---|---|---|---|
| `SCS_WearQuest` | 800 | QUST (Start Game Enabled, Run Once) | Controller (`SCS_WearScript`). Priority 30, QuestFormVersion 65. Alias 0 = player, forced to `PlayerRef` (000014), script `SCS_PlayerAliasScript`. In `SEQ/ScarredSteel.seq`. |
| `SCS_IntroShown` | 801 | GLOB | 1 after the intro has been shown. |
| `SCS_EmberPresent` | 802 | GLOB | 1 when `EmberSmithing.esp` is loaded. Set on init and on every load. |
| `SCS_WeaponWear` | 803 | GLOB | Read-only mirror of the weapon counter. Script writes it. Cap is `SCS_WeaponTier3`. |
| `SCS_ArmorWear` | 804 | GLOB | Read-only mirror of the armor counter. Cap is `SCS_ArmorTier3`. |
| `SCS_WeaponTierNow` | 805 | GLOB | Read-only mirror. 0 Keen, 1 Nicked, 2 Dulled, 3 Blunted. |
| `SCS_ArmorTierNow` | 806 | GLOB | Read-only mirror. 0 Sound, 1 Scuffed, 2 Dented, 3 Battered. |
| `SCS_WeaponHardened` | 807 | GLOB | 1 after an ember repair, until the next weapon repair. |
| `SCS_ArmorHardened` | 808 | GLOB | 1 after an ember repair, until the next armor repair. |
| `SCS_WeaponTier1` / `2` / `3` | 809 / 80A / 80B | GLOB | Thresholds 60 / 150 / 260. Tier 3 is also the cap. |
| `SCS_ArmorTier1` / `2` / `3` | 80C / 80D / 80E | GLOB | Thresholds 40 / 100 / 180. Tier 3 is also the cap. |
| `SCS_HitCooldown` | 80F | GLOB | 0.5 real seconds. Armor hits closer than this are ignored. |
| `SCS_FullRepairSkill` | 810 | GLOB | 30. Smithing at or above this clears the counter. |
| `SCS_EffWeaponNicked` / `Dulled` / `Blunted` | 811 / 812 / 813 | MGEF | Value Modifier, `AttackDamageMult`, flags Detrimental \| Recover \| NoDuration \| NoArea \| NoHitEvent. Magnitudes 0.05 / 0.12 / 0.20. |
| `SCS_EffArmorScuffed` / `Dented` / `Battered` | 814 / 815 / 816 | MGEF | Value Modifier, `DamageResist`, same flags. Magnitudes 15 / 40 / 80. |
| `SCS_AbWeaponNicked` / `Dulled` / `Blunted` | 817 / 818 / 819 | SPEL (ability) | One weapon penalty at a time. Constant, self. |
| `SCS_AbArmorScuffed` / `Dented` / `Battered` | 81A / 81B / 81C | SPEL (ability) | One armor penalty at a time. |
| `SCS_PowerEffect` | 81D | MGEF (script) | `SCS_PowerEffectScript`. Hidden, no magnitude, no duration. |
| `SCS_PowerInspect` | 81E | SPEL (lesser power) | "Inspect Gear". Voice equip type (`EquipType.Voice` 025BEE), same shape as CQM's power. |
| `SCS_MsgIntro` | 81F | MESG | Shown once. |
| `SCS_MsgRepairWeapon` / `Armor` | 820 / 821 | MESG | Repair, Ember repair, Not now. Ember button condition: `SCS_EmberPresent == 1`. Text args: wear, tier 1 / 2 / 3 thresholds, tier, full-repair skill (`%.0f`). |
| `SCS_MsgNoMats` | 822 | MESG | Notice. Arg: leather strip count. |
| `SCS_MsgNoEmberMats` | 823 | MESG | Notice. Arg: leather strip count. |
| `SCS_MsgStatus` | 824 | MESG | Inspect Gear. Args: weapon wear, weapon tier, armor wear, armor tier, weapon hardened, armor hardened, wear hints, wear mode. Buttons: Ok; "Turn wear hints off" when `SCS_WearHints == 1`; "Turn wear hints on" when `SCS_WearHints == 0`; "Use per-item wear" when `SCS_PerItemWear == 0`; "Use player-wide wear" when `SCS_PerItemWear == 1`. Conditioned-out buttons still count in `Show()`. |
| `SCS_WearHints` | 825 | GLOB | 1 (default) shows tier notices. 0 hides them. Toggled from Inspect Gear or the console. |
| `SCS_PerItemWear` | 826 | GLOB | 0 (default) player-wide wear. 1 per-item wear. Switched from Inspect Gear (buttons 3 and 4 of `SCS_MsgStatus`), which also moves the wear over. |
| `SCS_ValueTier1` / `2` / `3` | 827 / 828 / 829 | FLST (empty) | Per-item mode: base items whose wear is at that tier. Filled with `AddForm` / `RemoveAddedForm`, emptied with `Revert` when the mode is turned off. |
| `SCS_ValueHardened` | 82A | FLST (empty) | Per-item mode: base items that are ember-hardened. |
| `SCS_PerkWornValue` | 82B | PERK (hidden, not playable) | Four Mod Sell Prices entries, Multiply, item tab (`RunOnTabIndex` 1) condition `IsInList`: tier 1 ×0.90, tier 2 ×0.75, tier 3 ×0.60, hardened ×1.15. Added to the player when per-item mode is turned on. |

Vanilla records used (none edited): `PlayerRef` (000014), `EquipType.Voice` (025BEE), `ArmorCuirass` (06C0EC), `ArmorHelmet` (06C0EE), `ArmorGauntlets` (06C0EF), `ArmorBoots` (06C0ED), `ArmorShield` (0965B2), `ArmorJewelry` (06BBE9), `ArmorHeavy` (06BBD2), `ArmorLight` (06BBD3), `ArmorClothing` (06BBE8), `ClothingBody` (0A8657), `ClothingHead` (10CD11), `ClothingCirclet` (10CD08), `ClothingHands` (10CD13), `ClothingFeet` (10CD12), `ClothingNecklace` (10CD0A), `ClothingRing` (10CD09), `CraftingSmithingSharpeningWheel` (088108), `CraftingSmithingArmorTable` (0ADB78), `IngotIron` (05ACE4), `LeatherStrips` (0800E4), `Charcoal` (033760), `FireSalts` (03AD5E). Looked up in `_ref/fk/all.tsv`. The extra keywords are properties on the controller so body armor can be told apart from a hood or other slot; they add no new FormIDs. The player alias asks the controller whether body armor is worn.

## Why two counters

Vanilla Papyrus cannot tag an individual inventory item and read that tag back later. There is no SKSE. Wear is therefore one weapon counter and one armor counter on the player, not a value on the sword or the cuirass. Swapping gear does not move the counter. The abilities are on the player, so enchantments, tempering, and Ember Smithing variants are never replaced.

## Events

`SCS_PlayerAliasScript` on the forced player alias:

- `RegisterForAnimationEvent` for `weaponSwing`, `weaponLeftSwing`, `arrowRelease`, renewed in `OnInit`, `OnPlayerLoadGame`, and `OnLocationChange`. Each renew unregisters first, then registers, because a graph reload drops the game-side registration.
- `OnAnimationEvent`: +1 weapon wear only if `player.IsInCombat()`, the event is one of those three, and `SwingUsesWeapon(asEventName, abRightArmed, abLeftArmed)` is true. The alias gets the armed flags from `player.GetEquippedWeapon(False)` and `player.GetEquippedWeapon(True)`. Right swings and `arrowRelease` use the right-hand flag; left swings use the left-hand flag. Unarmed punches fire `weaponSwing` but add no wear.
- `OnHit`: count only if `(akSource as Weapon)` or `akProjectile`, and `PlayerWearingBodyArmor()` (`WornHasKeyword` for `ArmorCuirass` or `ClothingBody`, or, as a fallback for modded pieces, `ArmorHeavy`, `ArmorLight` or `ArmorClothing`). Power attacks add 2. Hits less than `SCS_HitCooldown` real seconds apart are ignored (`Utility.GetCurrentRealTime()` compared to a saved float; no timer).
- `OnSit`: if the furniture base has `CraftingSmithingSharpeningWheel` and weapon wear > 0, the weapon repair menu. If it has `CraftingSmithingArmorTable` and armor wear > 0, the armor menu. In per-item mode the armor menu first runs `RefreshArmor`. If the current item is no longer worn or is not body armor, the menu is not offered and a notice asks you to re-equip your body armor.

The quest holds the counters, the hardened skip flags (script variables, saved with the quest), the menus, and the abilities. The power's `OnEffectStart` calls `UsePower`.

`SCS_WearScript.SwingUsesWeapon` is pure and has a single `Return` expression. `tools/tests/test_swing_guard.py` translates that expression to Python, checks its armed and unarmed truth table (including unknown event names), and statically checks the guard call order and armor-wear entry points. It runs after Papyrus compilation in `build.sh` and does not test the running game.

## Tiers and repair

Tier is the highest threshold the counter has reached. Tier 0 has no ability. On a tier change the script removes the other abilities of that kind, adds the new one, and, if `SCS_WearHints` is not 0, shows one `Debug.Notification` ("Your weapon is nicked (Nicked)", "dulling (Dulled)", "blunted (Blunted)", "keen again (Keen)", and the armor lines "scuffed (Scuffed)", "dented (Dented)", "battered (Battered)", "sound again (Sound)"). Repair notices are not gated.

A normal repair spends 1 iron ingot and 1 leather strips (weapon) or 2 leather strips (armor). If `GetActorValue("Smithing") >= SCS_FullRepairSkill` the counter becomes 0. Otherwise it is set to the threshold below the current tier (tier 3 → tier 2 threshold, tier 2 → tier 1 threshold, tier 1 or 0 → 0). Hardened is cleared.

Ember repair spends that plus 2 charcoal and 1 fire salts, always sets the counter to 0, and sets Hardened. While Hardened, the first qualifying event counts and the next is skipped, repeating, until the next repair of that kind. A skipped power attack adds nothing; a counted one still adds 2.

Conditioned-out message buttons keep their index in `Show()`, same as CQM, so Repair is 0, Ember repair is 1, Not now is 2 even when the ember button is hidden.

## Ember Smithing

`Form emb = Game.GetFormFromFile(0x803, "EmberSmithing.esp") ; soft: EMB_EmberForgedIronSword`, guarded with `If emb`. That sets `SCS_EmberPresent`. No master. The materials spent are vanilla.

## Per-item wear (option)

Asked for by a tester: wear per item, repaired gear worth more, notices only for gear in use. The constraints are the same as before: base game only (no SKSE), no vanilla edits, existing saves must keep working.

**Approach: swap the two counters on equip.** The two counters, the tier abilities, Hardened, repair and notices are unchanged. In per-item mode the counters simply belong to "the weapon in the right hand" and "the worn body armor". The script keeps a table (three parallel arrays of 64: base `Form`, wear, hardened). On an equip change it writes the counter back to the old item's slot and loads the new item's slot into the counter, with no tier notice.

Why this and not the alternatives:

- **Per instance (each copy):** needs an `ObjectReference` for an inventory item, which base-game Papyrus doesn't give, or SKSE's extra data. Not possible here.
- **Per equip slot (one counter per body slot):** possible, but it isn't what was asked for. Swapping swords would still keep the wear.
- **Per base form, read on demand:** without SKSE there is no `GetWornForm`, and `GetNumItems` / `GetNthForm` are also SKSE, so the inventory is not walked. Equip events drive the armor swap. The weapon comes from `GetEquippedWeapon(False)` (vanilla). `RefreshArmor` only checks `IsEquipped(curArmor)` and `IsBodyArmor`. If the current piece is missing or is not body armor, the player is asked to re-equip. That is why the table is keyed by base form. The cost is that copies of the same base item share wear, and an already-worn cuirass cannot be discovered automatically.

Details:

- Equip events reach the controller through the player alias (`GearChanged`). It returns at once when the mode is off. Only a body piece (`IsBodyArmor`: `ArmorCuirass` or `ClothingBody`, or `ArmorHeavy` / `ArmorLight` / `ArmorClothing` for modded pieces that omit those two, and not a helmet, hood, gloves, boots, shield or jewelry) can become `curArmor`. A hooded robe (`ClothingBody` + a head keyword) is allowed; a hood with `ArmorHelmet` / `ClothingHead` / `ClothingCirclet`, including one also tagged `ArmorCuirass` but without `ClothingBody`, is not. A hood tagged only `ArmorCuirass`, with no head keyword, still counts as body armor, because a slot mask needs SKSE. Weapon and armor changes are re-read once more after 1 s (`RegisterForSingleUpdate(1.0)`, single, not repeating) in case the hand or a custom-slot unequip wasn't settled when the event fired. An unequip and the matching equip can run as separate events. `GearChanged` only calls `SwapArmor(None)` when the unequipped form is `curArmor`. `SwapArmor` itself also returns, both before and after `StoreCurrent`, if `akNew` is None and the player still has `curArmor` equipped, so a late unequip cannot `Commit(0)` into a piece a later equip already made current. `RefreshArmor` is not called from that unequip path. After the 1 s re-check, or at repair, inspect and load, `RefreshArmor` keeps `curArmor` only when `IsEquipped(curArmor)` and `IsBodyArmor` are both true. If the current piece is not body armor, the live counter is held (`armorPending`) for the next body piece equipped and is not written into the hood. If it is body armor that is no longer worn, `SwapArmor(None)` stores its wear and the player is asked to re-equip. There is no inventory walk.
- On load in per-item mode the weapon is re-read and `RefreshArmor` runs. If the remembered armor is no longer worn, its wear is stored and the counter goes to 0 until body armor is equipped again. If the remembered piece is not body armor, the live counter is held for the next body piece equipped.
- Switching on hands the existing counters to the gear: the weapon counter to the right-hand weapon (or the next one equipped), the armor counter to the next body armor equipped (`armorPending`). The player is asked to re-equip body armor, because worn armor can't be read without SKSE.
- Table full: the oldest slot that isn't equipped is reused, and its item leaves the price lists.
- Value: Papyrus can't change an item's gold value without SKSE (`SetGoldValue`, which would also apply to every copy and isn't saved). A perk with Mod Sell Prices entries is base-game and stacks with Speech perks. The script keeps each tracked base item in the list for its tier (and the hardened list), and the perk's item-tab `IsInList` conditions pick the multiplier. Empty lists, the default, change nothing. A hardened item that has worn again is in both a tier list and `SCS_ValueHardened`, so the two Multiply entries stack: 1.15 × 0.90 = 103.5% (Nicked/Scuffed), 1.15 × 0.75 = 86.25% (Dulled/Dented), 1.15 × 0.60 = 69% (Blunted/Battered). That stacking is intended.
- "Notices only for equipped or favorited items": notices already come only from tier changes of the counters, which in per-item mode are the equipped gear's. Favorites need SKSE (`Game.IsObjectFavorited`), so they are not checked.
- Not tracked: the left hand, helmet, hood, gloves, boots, shield and jewelry, when those pieces carry the usual slot keywords. Armor wear counts while a body piece with `ArmorCuirass` or `ClothingBody` is worn, or with `ArmorHeavy`, `ArmorLight` or `ArmorClothing` for modded body pieces that omit those two. Those class keywords also appear on shields, helmets, gloves and boots, so in player-wide mode wear can also count when only a class-tagged shield, helmet, gloves or boots is worn (no slot mask without SKSE). A zero-rated clothing body piece is still body armor. A zero-rated hood with a head keyword is not; a hood tagged only `ArmorCuirass` still is, because a slot mask needs SKSE.

Save compatibility: new FormIDs only (0x826-0x82B). New script properties and variables start empty on an old save and are filled from the plugin or created on the first load (`EnsureTable`). The default mode is 0, so nothing changes until the player switches.

## No polling

No `RegisterForUpdate` or loop that waits on time. The one exception is per-item mode: after an equipment change the controller does one `RegisterForSingleUpdate(1.0)` re-check of the right hand and of the worn body armor. It never repeats on its own. Swing wear is an animation event. Armor wear is `OnHit`. Repair is `OnSit`. Load and location change only re-register animation events and, on load, refresh the ember flag and the abilities.
