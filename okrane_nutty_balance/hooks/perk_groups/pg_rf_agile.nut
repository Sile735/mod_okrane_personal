// Agile perk group: Death Dealer (reworked, see hooks/skills/perks/perk_rf_death_dealer.nut) at tier 4.
::modONB.HooksMod.hook("scripts/mods/mod_reforged/perk_groups/pg_rf_agile", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		foreach (row in this.m.Tree)
			::MSU.Array.removeByValue(row, "perk.rf_death_dealer");
		this.m.Tree[3].push("perk.rf_death_dealer");
	}}.create;
});
