# Testing checklist (v0.2.4, early beta)

Automated (every `./build.sh`):

- [x] Papyrus compiles.
- [x] Swing guard: `tools/tests/test_swing_guard.py` evaluates the real `SwingUsesWeapon` truth table and checks source call order and armor-wear wiring. This is not an in-game test.
- [x] Plugin validation: ESL range, Skyrim.esm only, no overrides, every form link resolves, script properties match their declarations, SEQ contents, byte-exact round trip.
- [x] FOMOD schema.

In game (not done yet; please help). The power is "Inspect Gear". Plugin FormIDs load as FE xxx 8xx: the quest is `SCS_WearQuest` (800) and the power is `SCS_PowerInspect` (81E).

1. **Start**
   - [ ] On a new game, you learn "Inspect Gear" and see the intro note once. Nothing new is standing in the world.
   - [ ] Save, load: the intro does not show again. The power is still there. `SCS_IntroShown` is 1.
2. **Weapon wear**
   - [ ] Out of combat, swing a weapon. `SCS_WeaponWear` stays 0.
   - [ ] With `SCS_WeaponWear` at 0 and no weapon or spell equipped in either hand, punch enemies in combat: it stays 0 in player-wide mode. Repeat in per-item mode: it still stays 0.
   - [ ] With a weapon equipped in the right hand, a combat swing still adds 1 in both player-wide and per-item mode. Use `getglobalvalue SCS_WeaponWear`.
   - [ ] Bow and crossbow shots with the bow equipped still add 1 in combat in both modes.
   - [ ] With only a left-hand weapon equipped, a left swing still adds 1 in player-wide mode. Per-item mode still tracks only the right-hand weapon, as before.
   - [ ] At 60 / 150 / 260 the notice is "Your weapon is nicked (Nicked)" / "Your weapon is dulling (Dulled)" / "Your weapon is blunted (Blunted)". The matching ability is the only weapon ability on you. Active effects show the penalty.
   - [ ] Further swings do not raise wear past 260. No second notice while the tier stays the same.

   It has not been verified in game that `Actor.GetEquippedWeapon(False)` or `Actor.GetEquippedWeapon(True)` returns `None` for bare fists. The automated test checks source logic only.
3. **Armor wear**
   - [ ] With no body piece and no class-tagged armor worn (no `ArmorCuirass`, `ClothingBody`, `ArmorHeavy`, `ArmorLight` or `ArmorClothing` on any worn piece), weapon hits do not raise `SCS_ArmorWear`. In player-wide mode, hits can still raise it if only a class-tagged shield, helmet, gloves or boots is worn.
   - [ ] With a cuirass, a weapon hit or an arrow adds 1. A power attack adds 2. Two hits inside 0.5 real seconds count as one (`SCS_HitCooldown`).
   - [ ] At 40 / 100 / 180: "Your armor is scuffed (Scuffed)" / "Your armor is dented (Dented)" / "Your armor is battered (Battered)". Armor rating drops by 15 / 40 / 80. Only one of those abilities is on you. Wear stops at 180.
4. **Inspect Gear**
   - [ ] The menu shows weapon wear, weapon tier, armor wear, armor tier, both hardened flags, and wear hints (1 on, 0 off), plus the tier names and that wear is a counter with the default thresholds. The numbers match the globals.
   - [ ] Wear hints are on by default. "Turn wear hints off" sets `SCS_WearHints` to 0 and says "Wear hints off." The next tier cross is silent. "Turn wear hints on" sets it to 1 and says "Wear hints on." (`Show()` still counts a hidden button, so off is 1 and on is 2.) `set SCS_WearHints to 0` does the same as the off button. "Your weapon was repaired." / "Your body armor was repaired." and the hardened lines still appear when hints are off.
5. **Repair**
   - [ ] Sit in a chair, or use a forge: no repair menu.
   - [ ] With weapon wear, use a grindstone: Repair / Ember repair / Not now. Not now changes nothing. Without Ember Smithing, Ember repair is absent and `SCS_EmberPresent` is 0.
   - [ ] Repair without 1 iron ingot and 1 leather strips: the notice, and wear unchanged.
   - [ ] Smithing below 30: a tier 2 weapon (wear 150 or more, below 260) goes to 60 and the notice is "Your weapon is nicked (Nicked)". Hardened clears.
   - [ ] Smithing 30 or above: the counter goes to 0 and the notice is "Your weapon is keen again (Keen)".
   - [ ] Workbench, with armor wear: 1 iron ingot and 2 leather strips. Same skill rule. Tier 1 goes to 0.
   - [ ] The armor repair menu shows the wear counter and the thresholds (Scuffed at 40, Dented at 100, Battered at 180 by default), and says wear is a counter, not a percent or a bar. After a repair that does not also show a tier notice, the confirmation is "Your body armor was repaired." (or "Your weapon was repaired." at the grindstone), not only "Repaired."
6. **Ember repair** (Ember Smithing installed)
   - [ ] `SCS_EmberPresent` is 1. The ember button is on both repair menus.
   - [ ] It spends the normal materials plus 2 charcoal and 1 fire salts. Missing any of them: the ember notice, nothing spent.
   - [ ] Wear goes to 0 even with Smithing below 30. That kind's Hardened global is 1. The notice is "Your weapon was hardened until the next repair." or "Your body armor was hardened until the next repair."
   - [ ] The next qualifying event counts, the one after does not, and so on, until a normal or ember repair of that kind.
7. **Per-item wear** (option)
   - [ ] Inspect Gear shows "Wear mode: 0" and a "Use per-item wear" button. Press it, even while wearing a cuirass: "Per-item wear on. Re-equip your body armor to track it." The menu now offers "Use player-wide wear" and shows mode 1. Worn body armor cannot be found without an equip event (no SKSE).
   - [ ] Fight with an Iron Sword until Nicked. Equip a Steel Sword: no notice, Inspect Gear shows weapon wear 0, the Nicked ability is gone. Fight until Nicked again, then go back to the Iron Sword: its earlier wear and tier are back, with no notice.
   - [ ] Before switching, have armor wear. Switch on, unequip and re-equip the cuirass: the armor wear is the same as before. Change to another cuirass: armor wear 0. Change back: the old wear is back.
   - [ ] Grindstone with the Iron Sword equipped: the menu says "the weapon in your right hand", the repair lowers the Iron Sword's wear only. The Steel Sword's wear is unchanged when re-equipped.
   - [ ] Wear a cuirass until it has armor wear, then also equip a hood or other head piece that has a head keyword (`ArmorHelmet`, `ClothingHead` or `ClothingCirclet`), including a modded hood in a non-vanilla slot, even if it is also tagged `ArmorCuirass`. The hood does not become current. The workbench still repairs the cuirass. Unequip the hood: the cuirass keeps its wear. The confirmation is "Your body armor was repaired."
   - [ ] A hood tagged only `ArmorCuirass`, with no head keyword, still counts as body armor (a slot mask needs SKSE). If it becomes current, the workbench repairs that hood while it is worn. After you unequip it and leave a cuirass on, the workbench does not repair the cuirass until you re-equip the cuirass; the notice is "Re-equip your body armor to repair it."
   - [ ] A body piece that has `ArmorHeavy`, `ArmorLight` or `ArmorClothing` but not `ArmorCuirass` or `ClothingBody` takes wear: hits raise the armor counter (player-wide and per-item), and in per-item mode that piece becomes current and can be repaired. A helmet or pair of boots with only those class keywords plus a head or feet keyword does not become current.
   - [ ] With per-item wear on and a cuirass worn, have a hood with a head keyword become current in error (an older save). Inspect or use the workbench without re-equipping the cuirass: the workbench does not repair the hood, and says "Re-equip your body armor to repair it." Re-equip the cuirass: the held wear moves to the cuirass. The hood must not show that wear if you equip it later.
   - [ ] Swap one cuirass for another: the new piece keeps its own stored wear. A late unequip of the old piece must not write zero wear onto the new one.
   - [ ] Merchant: a Nicked Iron Sword sells for about 90% of its normal price, Dulled 75%, Blunted 60%. After a full repair it sells at the normal price again. After an ember repair, 115%. After an ember repair and then wearing back to Nicked, about 103.5% (1.15 × 0.90). With the mode off, prices are normal.
   - [ ] Tier notices appear only when the equipped item's tier changes from wear or repair, never when swapping gear.
   - [ ] Save in per-item mode, reload: the equipped items' wear is restored. Take the cuirass off while saved, reload: armor wear 0 until a cuirass is equipped.
   - [ ] "Use player-wide wear": "Player-wide wear on.", the counters keep the equipped gear's wear, sell prices are normal again.
   - [ ] Load a 0.2.0 save: still player-wide, same counters, no errors in the Papyrus log.
8. **Load**
   - [ ] Save with wear and a tier ability. Load. Wear, tier, abilities, and Hardened match. No intro. No constant script lag (no update loop).
9. **Series** (optional)
   - [ ] With Ember Smithing, heat-tempered weapons and engraved armor are unchanged by repair. This mod adds no items.
   - [ ] With Company Quartermaster, Brynja's refit is still a follower buff. This mod does not change her or any follower.

When reporting a bug, include what you did and the Papyrus log lines containing `SCS_` (enable Papyrus logging in `Skyrim.ini`: `[Papyrus] bEnableLogging=1`, `bEnableTrace=1`).
