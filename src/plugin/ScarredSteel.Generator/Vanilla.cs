using Mutagen.Bethesda.Plugins;

namespace ScarredSteel.Generator;

/// <summary>
/// Skyrim.esm records this mod links to. FormIDs were looked up in _ref/fk/all.tsv.
/// Nothing here is overridden; the mod only references these.
/// </summary>
internal static class Vanilla
{
    public static readonly ModKey Skyrim = ModKey.FromFileName("Skyrim.esm");
    private static FormKey K(uint id) => new(Skyrim, id);

    public static readonly FormKey PlayerRef = K(0x000014);
    public static readonly FormKey EquipVoice = K(0x025BEE);

    public static readonly FormKey ArmorCuirass = K(0x06C0EC);
    public static readonly FormKey ArmorHelmet = K(0x06C0EE);
    public static readonly FormKey ArmorGauntlets = K(0x06C0EF);
    public static readonly FormKey ArmorBoots = K(0x06C0ED);
    public static readonly FormKey ArmorShield = K(0x0965B2);
    public static readonly FormKey ArmorJewelry = K(0x06BBE9);
    public static readonly FormKey ArmorHeavy = K(0x06BBD2);
    public static readonly FormKey ArmorLight = K(0x06BBD3);
    public static readonly FormKey ArmorClothing = K(0x06BBE8);
    public static readonly FormKey ClothingBody = K(0x0A8657);
    public static readonly FormKey ClothingHead = K(0x10CD11);
    public static readonly FormKey ClothingCirclet = K(0x10CD08);
    public static readonly FormKey ClothingHands = K(0x10CD13);
    public static readonly FormKey ClothingFeet = K(0x10CD12);
    public static readonly FormKey ClothingNecklace = K(0x10CD0A);
    public static readonly FormKey ClothingRing = K(0x10CD09);
    public static readonly FormKey CraftingSmithingSharpeningWheel = K(0x088108);
    public static readonly FormKey CraftingSmithingArmorTable = K(0x0ADB78);

    public static readonly FormKey IngotIron = K(0x05ACE4);
    public static readonly FormKey LeatherStrips = K(0x0800E4);
    public static readonly FormKey Charcoal = K(0x033760);
    public static readonly FormKey FireSalts = K(0x03AD5E);
}
