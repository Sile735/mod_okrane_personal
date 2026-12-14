// Knave perk group: merged with Trapper (Trapper is no longer handed out, see dynamic_perk_tree.nut).
// The whole tree is redefined on purpose (create() is replaced, not wrapped).
// Reforged's group multipliers (Dagger and Light Armor guaranteed) are kept.
::modONB.HooksMod.hook("scripts/mods/mod_reforged/perk_groups/pg_rf_knave", function(q) {
	q.create = @() { function create()
	{
		this.m.ID = "pg.rf_knave";
		this.m.Name = "Knave";
		this.m.Icon = "ui/perk_groups/rf_knave.png";
		this.m.Tree = [
			["perk.rf_tricksters_purses"],
			["perk.rf_cheap_trick"],
			["perk.rf_angler"],
			["perk.rf_offhand_training"],
			["perk.rf_ghostlike"],
			["perk.rf_kingfisher"],
			[]
		];
	}}.create;
});
