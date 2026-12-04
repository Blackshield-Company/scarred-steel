Scriptname SCS_WearScript extends Quest
{Scarred Steel - player weapon and armor wear.
Default (SCS_PerItemWear 0): one counter for weapons and one for armor, player-wide.
Per item (SCS_PerItemWear 1): the same two counters follow the equipped right-hand
weapon and the worn body armor. Each base item's wear is kept in a small table and
swapped in on equip, so penalties, tiers and repairs work exactly as before.
Body armor is a cuirass (ArmorCuirass) or clothing body piece (ClothingBody), not a
helmet, hood, gloves, boots, shield or jewelry. Repair and inspect re-check that
the current armor is still equipped, and if it is not they find the worn body
piece by walking the inventory (GetNthForm + IsEquipped). No SKSE.
Menus come from the lesser power and from OnSit. Wear comes from alias events.
No RegisterForUpdate. The only update is one single re-check after an equip change
in per-item mode.}

GlobalVariable Property SCS_IntroShown Auto
GlobalVariable Property SCS_EmberPresent Auto
GlobalVariable Property SCS_WeaponWear Auto
GlobalVariable Property SCS_ArmorWear Auto
GlobalVariable Property SCS_WeaponTierNow Auto
GlobalVariable Property SCS_ArmorTierNow Auto
GlobalVariable Property SCS_WeaponHardened Auto
GlobalVariable Property SCS_ArmorHardened Auto
GlobalVariable Property SCS_WeaponTier1 Auto
GlobalVariable Property SCS_WeaponTier2 Auto
GlobalVariable Property SCS_WeaponTier3 Auto
GlobalVariable Property SCS_ArmorTier1 Auto
GlobalVariable Property SCS_ArmorTier2 Auto
GlobalVariable Property SCS_ArmorTier3 Auto
GlobalVariable Property SCS_FullRepairSkill Auto
GlobalVariable Property SCS_WearHints Auto

Spell Property SCS_PowerInspect Auto
Spell Property SCS_AbWeaponNicked Auto
Spell Property SCS_AbWeaponDulled Auto
Spell Property SCS_AbWeaponBlunted Auto
Spell Property SCS_AbArmorScuffed Auto
Spell Property SCS_AbArmorDented Auto
Spell Property SCS_AbArmorBattered Auto

Message Property SCS_MsgIntro Auto
Message Property SCS_MsgRepairWeapon Auto
Message Property SCS_MsgRepairArmor Auto
Message Property SCS_MsgNoMats Auto
Message Property SCS_MsgNoEmberMats Auto
Message Property SCS_MsgStatus Auto

MiscObject Property IngotIron Auto
MiscObject Property LeatherStrips Auto
MiscObject Property Charcoal Auto
Ingredient Property FireSalts Auto

; Per-item wear (added after 0.2.0). New properties are filled from the plugin on load.
GlobalVariable Property SCS_PerItemWear Auto
{0: player-wide wear (default). 1: wear per base item, following what you have equipped.}
Keyword Property ArmorCuirass Auto
Keyword Property ArmorHelmet Auto
Keyword Property ArmorGauntlets Auto
Keyword Property ArmorBoots Auto
Keyword Property ArmorShield Auto
Keyword Property ArmorJewelry Auto
Keyword Property ClothingBody Auto
Keyword Property ClothingHead Auto
Keyword Property ClothingCirclet Auto
Keyword Property ClothingHands Auto
Keyword Property ClothingFeet Auto
Keyword Property ClothingNecklace Auto
Keyword Property ClothingRing Auto
Perk Property SCS_PerkWornValue Auto
{Hidden perk: merchants pay less for worn gear and more for ember-hardened gear (per-item mode only).}
FormList Property SCS_ValueTier1 Auto
FormList Property SCS_ValueTier2 Auto
FormList Property SCS_ValueTier3 Auto
FormList Property SCS_ValueHardened Auto

Bool weaponSkip
Bool armorSkip

Int Property TABLE_SIZE = 64 AutoReadOnly
Form[] itemForms
Float[] itemWear
Bool[] itemHard
Int evictNext = 0
Form curWeapon
Form curArmor
Bool armorPending = False ; the player-wide armor counter goes to the next body armor equipped
Bool weaponPending = False ; same for the weapon counter when nothing was in the right hand
Bool perItemActive = False ; what the script last switched to; differs from SCS_PerItemWear after a console `set`
Bool resolvingArmor = False ; RefreshArmor is not re-entered from StoreCurrent or a nested equip event

Event OnInit()
	GameLoaded()
EndEvent

Function GameLoaded()
	CheckEmber()
	EnsurePower()
	EnsureTable()
	Reconcile()
	If IsPerItem()
		RefreshWeapon()
		RefreshArmor()
	EndIf
	Sync(False)
EndFunction

Function EnsureTable()
	If !itemForms
		itemForms = new Form[64]
		itemWear = new Float[64]
		itemHard = new Bool[64]
	EndIf
EndFunction

Bool Function IsPerItem()
	Return SCS_PerItemWear && SCS_PerItemWear.GetValueInt() == 1
EndFunction

; A console `set SCS_PerItemWear` changes the global without the hand-over; finish it here.
Function Reconcile()
	If !SCS_PerItemWear || IsPerItem() == perItemActive
		Return
	EndIf
	If IsPerItem()
		SCS_PerItemWear.SetValueInt(0)
		SetPerItem(True)
	Else
		SCS_PerItemWear.SetValueInt(1)
		SetPerItem(False)
	EndIf
EndFunction

; Presence only. Ember repair spends vanilla charcoal and fire salts.
Function CheckEmber()
	Form emb = Game.GetFormFromFile(0x803, "EmberSmithing.esp") ; soft: EMB_EmberForgedIronSword
	If emb
		SCS_EmberPresent.SetValueInt(1)
	Else
		SCS_EmberPresent.SetValueInt(0)
	EndIf
EndFunction

Function EnsurePower()
	Actor player = Game.GetPlayer()
	If !player
		Return
	EndIf
	If !player.HasSpell(SCS_PowerInspect)
		player.AddSpell(SCS_PowerInspect, False)
	EndIf
	If SCS_IntroShown.GetValueInt() == 0
		SCS_IntroShown.SetValueInt(1)
		SCS_MsgIntro.Show()
		Debug.Trace("[ScarredSteel] SCS_ intro shown")
	EndIf
EndFunction

; Called by the lesser power.
Function UsePower()
	Reconcile()
	If IsPerItem()
		RefreshWeapon()
		RefreshArmor()
	EndIf
	Sync(False)
	Float mode = 0.0
	If IsPerItem()
		mode = 1.0
	EndIf
	Int choice = SCS_MsgStatus.Show(SCS_WeaponWear.GetValue(), SCS_WeaponTierNow.GetValue(), SCS_ArmorWear.GetValue(), SCS_ArmorTierNow.GetValue(), SCS_WeaponHardened.GetValue(), SCS_ArmorHardened.GetValue(), SCS_WearHints.GetValue(), mode)
	If choice == 1
		SCS_WearHints.SetValueInt(0)
		Debug.Notification("Wear hints off.")
	ElseIf choice == 2
		SCS_WearHints.SetValueInt(1)
		Debug.Notification("Wear hints on.")
	ElseIf choice == 3
		SetPerItem(True)
	ElseIf choice == 4
		SetPerItem(False)
	EndIf
EndFunction

; ---------------------------------------------------------------------------
; Per-item wear
; ---------------------------------------------------------------------------

; On: the current weapon counter becomes the equipped weapon's wear. The worn
; body armor is found with IsEquipped / an inventory walk (no SKSE). If none is
; found, the armor counter is handed to the next body armor you put on.
; Off: the equipped items' wear stays on the two counters; the table is kept for
; the next time the option is turned on; sell-price lists are cleared.
Function SetPerItem(Bool abOn)
	If !SCS_PerItemWear
		Return
	EndIf
	EnsureTable()
	Actor player = Game.GetPlayer()
	If abOn
		If IsPerItem()
			Return
		EndIf
		SCS_PerItemWear.SetValueInt(1)
		perItemActive = True
		curWeapon = None
		curArmor = None
		If player
			curWeapon = player.GetEquippedWeapon(False)
		EndIf
		weaponPending = False
		If curWeapon
			StoreCurrent(True)
		ElseIf SCS_WeaponWear.GetValue() > 0.0 || SCS_WeaponHardened.GetValueInt() == 1
			weaponPending = True
		EndIf
		armorPending = SCS_ArmorWear.GetValue() > 0.0 || SCS_ArmorHardened.GetValueInt() == 1
		Form worn = FindWornBodyArmor()
		If worn
			armorPending = False
			curArmor = worn
			StoreCurrent(False)
			Debug.Notification("Per-item wear on.")
		Else
			If !armorPending
				Commit(False, 0.0, False)
			EndIf
			Debug.Notification("Per-item wear on. Re-equip your body armor to track it.")
		EndIf
		If player && SCS_PerkWornValue && !player.HasPerk(SCS_PerkWornValue)
			player.AddPerk(SCS_PerkWornValue)
		EndIf
		RebuildValueLists()
		Debug.Trace("[ScarredSteel] SCS_ per-item wear on")
	Else
		If !IsPerItem()
			Return
		EndIf
		StoreCurrent(True)
		StoreCurrent(False)
		SCS_PerItemWear.SetValueInt(0)
		perItemActive = False
		curWeapon = None
		curArmor = None
		armorPending = False
		weaponPending = False
		ClearValueLists()
		Debug.Notification("Player-wide wear on.")
		Debug.Trace("[ScarredSteel] SCS_ per-item wear off")
	EndIf
EndFunction

; From the player alias, for every equip or unequip in per-item mode.
Function GearChanged(Form akBaseObject, Bool abEquipped)
	If (!perItemActive && !IsPerItem()) || !akBaseObject
		Return
	EndIf
	Reconcile()
	If !IsPerItem()
		Return
	EndIf
	If akBaseObject as Weapon
		RefreshWeapon()
		RegisterForSingleUpdate(1.0) ; one re-check, in case the hand was not settled yet
	ElseIf akBaseObject as Armor
		If IsBodyArmor(akBaseObject)
			If abEquipped
				SwapArmor(akBaseObject)
			ElseIf akBaseObject == curArmor
				; Do not RefreshArmor here: a late unequip can run before the matching
				; equip has set curArmor, and a scan-and-store would write the zeroed
				; counter onto the piece already worn (the StoreCurrent interleave).
				SwapArmor(None)
			EndIf
		EndIf
		RegisterForSingleUpdate(1.0) ; find a worn body piece if the last current one was not a cuirass
	EndIf
EndFunction

Event OnUpdate()
	If IsPerItem()
		RefreshWeapon()
		RefreshArmor()
	EndIf
EndEvent

Function RefreshWeapon()
	Actor player = Game.GetPlayer()
	If !player
		Return
	EndIf
	Form now = player.GetEquippedWeapon(False)
	If now == curWeapon
		Return
	EndIf
	If weaponPending && now
		weaponPending = False
		curWeapon = now
		StoreCurrent(True)
		Return
	EndIf
	StoreCurrent(True)
	curWeapon = now
	LoadCurrent(True)
EndFunction

Function SwapArmor(Form akNew)
	If akNew == curArmor
		Return
	EndIf
	If armorPending && akNew
		; the player-wide armor wear (and hardening) carried over from before the switch
		armorPending = False
		curArmor = akNew
		StoreCurrent(False)
		Return
	EndIf
	; Unequip (akNew is None) can run as a separate event from the matching equip.
	; If that equip has already set curArmor to the piece now worn, a late
	; SwapArmor(None) would StoreCurrent/Commit(0) into that new piece and wipe
	; its wear. Skip the unequip whenever curArmor is still on the player.
	; GearChanged already ignores an unequip whose form is not curArmor; this
	; check covers the case where SwapArmor(None) was already entered.
	If !akNew && ArmorStillWorn()
		Return
	EndIf
	StoreCurrent(False)
	If !akNew && ArmorStillWorn()
		Return
	EndIf
	curArmor = akNew
	LoadCurrent(False)
EndFunction

; True when curArmor is already the piece the player is wearing (a later equip
; has taken over). Used only to ignore a stale unequip; taking the last cuirass
; off still reaches LoadCurrent(None).
Bool Function ArmorStillWorn()
	Actor player = Game.GetPlayer()
	Return curArmor && player && player.IsEquipped(curArmor)
EndFunction

; Body armor only: a cuirass or a clothing body piece. Helmets, hoods, circlets,
; gloves, boots, shields and jewelry are not, even if a mod also tagged them with
; ArmorCuirass. A hooded robe (ClothingBody + ClothingHead) still counts as body
; armor. Zero armor rating does not matter; the game has no vanilla rating query.
Bool Function IsBodyArmor(Form f)
	If !(f as Armor)
		Return False
	EndIf
	Bool isCuirass = ArmorCuirass && f.HasKeyword(ArmorCuirass)
	Bool isClothes = ClothingBody && f.HasKeyword(ClothingBody)
	If !isCuirass && !isClothes
		Return False
	EndIf
	Bool isHead = (ArmorHelmet && f.HasKeyword(ArmorHelmet)) || (ClothingHead && f.HasKeyword(ClothingHead)) || (ClothingCirclet && f.HasKeyword(ClothingCirclet))
	If isHead && !isClothes
		Return False ; a hood or helmet, including one mis-tagged with ArmorCuirass
	EndIf
	If (ArmorGauntlets && f.HasKeyword(ArmorGauntlets)) || (ClothingHands && f.HasKeyword(ClothingHands))
		Return False
	EndIf
	If (ArmorBoots && f.HasKeyword(ArmorBoots)) || (ClothingFeet && f.HasKeyword(ClothingFeet))
		Return False
	EndIf
	If (ArmorShield && f.HasKeyword(ArmorShield)) || (ArmorJewelry && f.HasKeyword(ArmorJewelry))
		Return False
	EndIf
	If (ClothingNecklace && f.HasKeyword(ClothingNecklace)) || (ClothingRing && f.HasKeyword(ClothingRing))
		Return False
	EndIf
	Return True
EndFunction

; The body armor the player is wearing. Prefers a still-valid curArmor so a scan
; does not flip between two body pieces mid-fight. Without SKSE there is no
; GetWornForm, so this walks the inventory once; call it at repair, inspect,
; load, mode switch, and the delayed equip re-check, not on every hit.
Form Function FindWornBodyArmor()
	Actor player = Game.GetPlayer()
	If !player
		Return None
	EndIf
	If curArmor && player.IsEquipped(curArmor) && IsBodyArmor(curArmor)
		Return curArmor
	EndIf
	Int n = player.GetNumItems()
	Int i = 0
	Form clothes = None
	While i < n
		Form f = player.GetNthForm(i)
		If f && player.IsEquipped(f) && IsBodyArmor(f)
			If ArmorCuirass && f.HasKeyword(ArmorCuirass)
				Return f
			EndIf
			If !clothes
				clothes = f
			EndIf
		EndIf
		i += 1
	EndWhile
	Return clothes
EndFunction

; Re-attach the armor counter to the body piece that is actually worn.
; If curArmor is stale (unequipped, or a hood that should never have been
; current), the live counter is handed to the worn body piece and is not
; written into the stale item. If curArmor was already cleared (a normal
; unequip that stored and zeroed the counter), the worn piece's own table
; slot is loaded instead, so a delayed scan cannot StoreCurrent(0) onto it.
Function RefreshArmor()
	If resolvingArmor || !IsPerItem()
		Return
	EndIf
	resolvingArmor = True
	Form worn = FindWornBodyArmor()
	If curArmor && curArmor == worn
		resolvingArmor = False
		Return
	EndIf
	If worn
		If armorPending
			armorPending = False
			curArmor = worn
			StoreCurrent(False)
			resolvingArmor = False
			Return
		EndIf
		If curArmor && (!ArmorStillWorn() || !IsBodyArmor(curArmor))
			curArmor = worn
			StoreCurrent(False)
			resolvingArmor = False
			Return
		EndIf
		If !curArmor
			curArmor = worn
			LoadCurrent(False)
			resolvingArmor = False
			Return
		EndIf
		resolvingArmor = False
		Return
	EndIf
	If curArmor && (!ArmorStillWorn() || !IsBodyArmor(curArmor))
		If !ArmorStillWorn()
			SwapArmor(None)
		Else
			StoreCurrent(False)
			curArmor = None
			armorPending = False
			LoadCurrent(False)
		EndIf
	EndIf
	resolvingArmor = False
EndFunction

Form Function CurrentItem(Bool weapon)
	If weapon
		Return curWeapon
	EndIf
	Return curArmor
EndFunction

; Counter and hardened flag -> the current item's table slot (and its sell-price lists).
Function StoreCurrent(Bool weapon)
	Form f = CurrentItem(weapon)
	If !f
		Return
	EndIf
	Int slot = SlotFor(f)
	Float wear = WearValue(weapon)
	Bool hard = HardGlobal(weapon).GetValueInt() == 1
	itemWear[slot] = wear
	itemHard[slot] = hard
	UpdateValueLists(f, TierOf(weapon, wear), hard)
EndFunction

; The current item's slot -> counter, tier ability and hardened flag. No tier notice:
; swapping gear is not new wear.
Function LoadCurrent(Bool weapon)
	Form f = CurrentItem(weapon)
	Float wear = 0.0
	Bool hard = False
	If f
		Int slot = SlotOf(f)
		If slot >= 0
			wear = itemWear[slot]
			hard = itemHard[slot]
		EndIf
	EndIf
	If hard
		HardGlobal(weapon).SetValueInt(1)
	Else
		HardGlobal(weapon).SetValueInt(0)
	EndIf
	If weapon
		weaponSkip = False
	Else
		armorSkip = False
	EndIf
	Commit(weapon, wear, False)
EndFunction

Int Function SlotOf(Form f)
	If !itemForms || !f
		Return -1
	EndIf
	Return itemForms.Find(f)
EndFunction

; Existing slot, else an empty one, else the oldest one that is not equipped right now.
Int Function SlotFor(Form f)
	EnsureTable()
	Int slot = SlotOf(f)
	If slot >= 0
		Return slot
	EndIf
	slot = itemForms.Find(None)
	If slot < 0
		Int tries = 0
		slot = evictNext
		While tries < TABLE_SIZE && (itemForms[slot] == curWeapon || itemForms[slot] == curArmor)
			slot = (slot + 1) % TABLE_SIZE
			tries += 1
		EndWhile
		evictNext = (slot + 1) % TABLE_SIZE
		UpdateValueLists(itemForms[slot], 0, False)
		Debug.Trace("[ScarredSteel] SCS_ wear table full, forgot " + itemForms[slot])
	EndIf
	itemForms[slot] = f
	itemWear[slot] = 0.0
	itemHard[slot] = False
	Return slot
EndFunction

; A base item is in at most one tier list (1-3) and in the hardened list while hardened.
Function UpdateValueLists(Form f, Int tier, Bool hard)
	If !f || !IsPerItem()
		Return
	EndIf
	SetInList(SCS_ValueTier1, f, tier == 1)
	SetInList(SCS_ValueTier2, f, tier == 2)
	SetInList(SCS_ValueTier3, f, tier >= 3)
	SetInList(SCS_ValueHardened, f, hard)
EndFunction

Function SetInList(FormList akList, Form f, Bool abIn)
	If !akList
		Return
	EndIf
	Bool has = akList.HasForm(f)
	If abIn && !has
		akList.AddForm(f)
	ElseIf !abIn && has
		akList.RemoveAddedForm(f)
	EndIf
EndFunction

Function ClearValueLists()
	If SCS_ValueTier1
		SCS_ValueTier1.Revert()
	EndIf
	If SCS_ValueTier2
		SCS_ValueTier2.Revert()
	EndIf
	If SCS_ValueTier3
		SCS_ValueTier3.Revert()
	EndIf
	If SCS_ValueHardened
		SCS_ValueHardened.Revert()
	EndIf
EndFunction

; Tier lists from the table. Weapons and armor have their own thresholds.
Function RebuildValueLists()
	ClearValueLists()
	Int i = 0
	While i < TABLE_SIZE
		Form f = itemForms[i]
		If f
			Bool isWeapon = (f as Weapon) != None
			UpdateValueLists(f, TierOf(isWeapon, itemWear[i]), itemHard[i])
		EndIf
		i += 1
	EndWhile
EndFunction

GlobalVariable Function HardGlobal(Bool weapon)
	If weapon
		Return SCS_WeaponHardened
	EndIf
	Return SCS_ArmorHardened
EndFunction

Function AddWeaponWear(Int amount)
	If amount < 1
		Return
	EndIf
	Reconcile()
	If IsPerItem() && !curWeapon && !weaponPending
		Return ; unarmed, a spell, or a left-hand-only weapon: nothing tracked
	EndIf
	If SCS_WeaponHardened.GetValueInt() == 1
		If weaponSkip
			weaponSkip = False
			Return
		EndIf
		weaponSkip = True
	Else
		weaponSkip = False
	EndIf
	Bump(True, amount)
EndFunction

Function AddArmorWear(Int amount)
	If amount < 1
		Return
	EndIf
	Reconcile()
	If IsPerItem()
		If !ArmorStillWorn() && !armorPending
			RefreshArmor()
		EndIf
		If !curArmor && !armorPending
			Return ; body armor not identified yet (re-equip it after turning per-item wear on)
		EndIf
	EndIf
	If SCS_ArmorHardened.GetValueInt() == 1
		If armorSkip
			armorSkip = False
			Return
		EndIf
		armorSkip = True
	Else
		armorSkip = False
	EndIf
	Bump(False, amount)
EndFunction

Function OfferWeaponRepair()
	OfferRepair(True)
EndFunction

Function OfferArmorRepair()
	OfferRepair(False)
EndFunction

Function OfferRepair(Bool weapon)
	If IsPerItem()
		If weapon
			RefreshWeapon()
		Else
			RefreshArmor()
			If !curArmor && !armorPending
				Return
			EndIf
		EndIf
	EndIf
	Float wear = WearValue(weapon)
	If wear <= 0.0
		Return
	EndIf
	Int tier = TierOf(weapon, wear)
	Int choice = -1
	If weapon
		choice = SCS_MsgRepairWeapon.Show(wear, SCS_WeaponTier1.GetValue(), SCS_WeaponTier2.GetValue(), SCS_WeaponTier3.GetValue(), tier as Float, SCS_FullRepairSkill.GetValue())
	Else
		choice = SCS_MsgRepairArmor.Show(wear, SCS_ArmorTier1.GetValue(), SCS_ArmorTier2.GetValue(), SCS_ArmorTier3.GetValue(), tier as Float, SCS_FullRepairSkill.GetValue())
	EndIf
	If choice == 0
		DoRepair(weapon, False)
	ElseIf choice == 1
		DoRepair(weapon, True)
	EndIf
EndFunction

Function DoRepair(Bool weapon, Bool ember)
	Actor player = Game.GetPlayer()
	If !player
		Return
	EndIf
	Int strips = 1
	If !weapon
		strips = 2
	EndIf
	If ember
		If player.GetItemCount(IngotIron) < 1 || player.GetItemCount(LeatherStrips) < strips || player.GetItemCount(Charcoal) < 2 || player.GetItemCount(FireSalts) < 1
			SCS_MsgNoEmberMats.Show(strips as Float)
			Return
		EndIf
	Else
		If player.GetItemCount(IngotIron) < 1 || player.GetItemCount(LeatherStrips) < strips
			SCS_MsgNoMats.Show(strips as Float)
			Return
		EndIf
	EndIf
	player.RemoveItem(IngotIron, 1, True)
	player.RemoveItem(LeatherStrips, strips, True)
	If ember
		player.RemoveItem(Charcoal, 2, True)
		player.RemoveItem(FireSalts, 1, True)
	EndIf
	Float newWear = 0.0
	If !ember
		If player.GetActorValue("Smithing") < SCS_FullRepairSkill.GetValue()
			newWear = StepDown(weapon, TierOf(weapon, WearValue(weapon)))
		EndIf
	EndIf
	If weapon
		weaponSkip = False
		If ember
			SCS_WeaponHardened.SetValueInt(1)
		Else
			SCS_WeaponHardened.SetValueInt(0)
		EndIf
	Else
		armorSkip = False
		If ember
			SCS_ArmorHardened.SetValueInt(1)
		Else
			SCS_ArmorHardened.SetValueInt(0)
		EndIf
	EndIf
	Int tierBefore = TierOf(weapon, WearValue(weapon))
	Commit(weapon, newWear, True)
	If IsPerItem()
		StoreCurrent(weapon)
	EndIf
	If ember
		If weapon
			Debug.Notification("Your weapon was hardened until the next repair.")
		Else
			Debug.Notification("Your body armor was hardened until the next repair.")
		EndIf
		Debug.Trace("[ScarredSteel] SCS_ ember repair")
	ElseIf TierOf(weapon, WearValue(weapon)) == tierBefore || SCS_WearHints.GetValueInt() == 0
		If weapon
			Debug.Notification("Your weapon was repaired.")
		Else
			Debug.Notification("Your body armor was repaired.")
		EndIf
		Debug.Trace("[ScarredSteel] SCS_ repair")
	Else
		Debug.Trace("[ScarredSteel] SCS_ repair")
	EndIf
EndFunction

Function Bump(Bool weapon, Int amount)
	Commit(weapon, WearValue(weapon) + amount, True)
EndFunction

Function Sync(Bool notify)
	Commit(True, SCS_WeaponWear.GetValue(), notify)
	Commit(False, SCS_ArmorWear.GetValue(), notify)
EndFunction

Function Commit(Bool weapon, Float wear, Bool notify)
	Float before = WearValue(weapon)
	Int tierBefore = TierOf(weapon, before)
	Float cap = CapOf(weapon)
	If wear < 0.0
		wear = 0.0
	EndIf
	If wear > cap
		wear = cap
	EndIf
	WearGlobal(weapon).SetValue(wear)
	Int tier = TierOf(weapon, wear)
	TierGlobal(weapon).SetValue(tier as Float)
	If weapon
		ApplyWeaponTier(tier)
	Else
		ApplyArmorTier(tier)
	EndIf
	If notify && tier != tierBefore
		NotifyTier(weapon, tier)
		Debug.Trace("[ScarredSteel] SCS_ tier " + tier)
	EndIf
	If tier != tierBefore && IsPerItem() && CurrentItem(weapon)
		StoreCurrent(weapon)
	EndIf
EndFunction

Float Function WearValue(Bool weapon)
	If weapon
		Return SCS_WeaponWear.GetValue()
	EndIf
	Return SCS_ArmorWear.GetValue()
EndFunction

GlobalVariable Function WearGlobal(Bool weapon)
	If weapon
		Return SCS_WeaponWear
	EndIf
	Return SCS_ArmorWear
EndFunction

GlobalVariable Function TierGlobal(Bool weapon)
	If weapon
		Return SCS_WeaponTierNow
	EndIf
	Return SCS_ArmorTierNow
EndFunction

Float Function CapOf(Bool weapon)
	Float cap = SCS_ArmorTier3.GetValue()
	If weapon
		cap = SCS_WeaponTier3.GetValue()
	EndIf
	If cap < 0.0
		cap = 0.0
	EndIf
	Return cap
EndFunction

Int Function TierOf(Bool weapon, Float wear)
	Float t1
	Float t2
	Float t3
	If weapon
		t1 = SCS_WeaponTier1.GetValue()
		t2 = SCS_WeaponTier2.GetValue()
		t3 = SCS_WeaponTier3.GetValue()
	Else
		t1 = SCS_ArmorTier1.GetValue()
		t2 = SCS_ArmorTier2.GetValue()
		t3 = SCS_ArmorTier3.GetValue()
	EndIf
	If wear >= t3
		Return 3
	EndIf
	If wear >= t2
		Return 2
	EndIf
	If wear >= t1
		Return 1
	EndIf
	Return 0
EndFunction

Float Function StepDown(Bool weapon, Int tier)
	If tier <= 1
		Return 0.0
	EndIf
	If weapon
		If tier == 2
			Return SCS_WeaponTier1.GetValue()
		EndIf
		Return SCS_WeaponTier2.GetValue()
	EndIf
	If tier == 2
		Return SCS_ArmorTier1.GetValue()
	EndIf
	Return SCS_ArmorTier2.GetValue()
EndFunction

Function ApplyWeaponTier(Int tier)
	Actor player = Game.GetPlayer()
	If !player
		Return
	EndIf
	If tier != 1
		player.RemoveSpell(SCS_AbWeaponNicked)
	EndIf
	If tier != 2
		player.RemoveSpell(SCS_AbWeaponDulled)
	EndIf
	If tier != 3
		player.RemoveSpell(SCS_AbWeaponBlunted)
	EndIf
	If tier == 1 && !player.HasSpell(SCS_AbWeaponNicked)
		player.AddSpell(SCS_AbWeaponNicked, False)
	ElseIf tier == 2 && !player.HasSpell(SCS_AbWeaponDulled)
		player.AddSpell(SCS_AbWeaponDulled, False)
	ElseIf tier == 3 && !player.HasSpell(SCS_AbWeaponBlunted)
		player.AddSpell(SCS_AbWeaponBlunted, False)
	EndIf
EndFunction

Function ApplyArmorTier(Int tier)
	Actor player = Game.GetPlayer()
	If !player
		Return
	EndIf
	If tier != 1
		player.RemoveSpell(SCS_AbArmorScuffed)
	EndIf
	If tier != 2
		player.RemoveSpell(SCS_AbArmorDented)
	EndIf
	If tier != 3
		player.RemoveSpell(SCS_AbArmorBattered)
	EndIf
	If tier == 1 && !player.HasSpell(SCS_AbArmorScuffed)
		player.AddSpell(SCS_AbArmorScuffed, False)
	ElseIf tier == 2 && !player.HasSpell(SCS_AbArmorDented)
		player.AddSpell(SCS_AbArmorDented, False)
	ElseIf tier == 3 && !player.HasSpell(SCS_AbArmorBattered)
		player.AddSpell(SCS_AbArmorBattered, False)
	EndIf
EndFunction

Function NotifyTier(Bool weapon, Int tier)
	If SCS_WearHints.GetValueInt() == 0
		Return
	EndIf
	If weapon
		If tier == 1
			Debug.Notification("Your blade is nicked (Nicked)")
		ElseIf tier == 2
			Debug.Notification("Your blade is dulling (Dulled)")
		ElseIf tier >= 3
			Debug.Notification("Your blade is blunted (Blunted)")
		Else
			Debug.Notification("Your blade is keen again (Keen)")
		EndIf
	Else
		If tier == 1
			Debug.Notification("Your armor is scuffed (Scuffed)")
		ElseIf tier == 2
			Debug.Notification("Your armor is dented (Dented)")
		ElseIf tier >= 3
			Debug.Notification("Your armor is battered (Battered)")
		Else
			Debug.Notification("Your armor is sound again (Sound)")
		EndIf
	EndIf
EndFunction
