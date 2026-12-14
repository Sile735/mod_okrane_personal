// Trapper perk group: merged into Knave. The group stays registered (old saves and other mods may still
// look it up) but with an empty tree, so it never shows up on its own, and it is no longer in the Exclusive
// collection. Backgrounds that had it get Knave instead (see dynamic_perk_tree.nut).
::modONB.HooksMod.hook("scripts/mods/mod_reforged/perk_groups/pg_rf_trapper", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		this.m.Tree = [[], [], [], [], [], [], []];
	}}.create;
});

::modONB.HooksMod.hook("scripts/mods/mod_reforged/perk_group_collections/pgc_rf_exclusive_1", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		::MSU.Array.removeByValue(this.m.Groups, "pg.rf_trapper");
	}}.create;
});
