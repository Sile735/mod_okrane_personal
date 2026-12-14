// Tactician perk group: Battle Chanter at tier 2 (empty in Reforged). Added to Reforged's tree, not a redefinition.
::modONB.HooksMod.hook("scripts/mods/mod_reforged/perk_groups/pg_rf_tactician", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		if (this.m.Tree[1].find("perk.ok_battle_chanter") == null)
			this.m.Tree[1].push("perk.ok_battle_chanter");
	}}.create;
});
