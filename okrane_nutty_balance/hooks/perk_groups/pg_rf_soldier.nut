// Soldier perk group: new tree with Professional in it, so it no longer forces the Professional special group.
// Still guarantees Trained and favours Back to Basics, like Reforged.
// The whole tree is redefined on purpose (create() is replaced, not wrapped).
::modONB.HooksMod.hook("scripts/mods/mod_reforged/perk_groups/pg_rf_soldier", function(q) {
	q.create = @() { function create()
	{
		this.m.ID = "pg.rf_soldier";
		this.m.Name = "Soldier";
		this.m.Icon = "ui/perk_groups/rf_soldier.png";
		this.m.Tree = [
			["perk.rf_professional"],
			["perk.rf_phalanx"],
			["perk.rf_exude_confidence"],
			[],
			["perk.rf_wears_it_well"],
			["perk.rf_pattern_recognition"],
			[]
		];
	}}.create;

	q.getPerkGroupMultiplier = @() { function getPerkGroupMultiplier( _groupID, _perkTree )
	{
		switch (_groupID)
		{
			case "pg.rf_trained":
				return -1;

			case "pg.special.rf_back_to_basics":
				return 2.5;
		}
	}}.getPerkGroupMultiplier;
});
