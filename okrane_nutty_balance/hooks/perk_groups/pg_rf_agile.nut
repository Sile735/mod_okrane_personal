// Agile perk group: Death Dealer removed (merged into Sweeping Strikes, see hooks/skills/perks/perk_rf_sweeping_strikes.nut).
::modONB.HooksMod.hook("scripts/mods/mod_reforged/perk_groups/pg_rf_agile", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		foreach (row in this.m.Tree)
			::MSU.Array.removeByValue(row, "perk.rf_death_dealer");
	}}.create;
});
