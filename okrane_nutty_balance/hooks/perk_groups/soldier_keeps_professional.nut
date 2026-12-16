// Lancers (More Backgrounds and Events) and Swordmasters take Professional out of their perk tree when it is built.
// That was meant for Reforged's separate Professional group. With this mod Professional is part of the Soldier group, and
// Dynamic Perks drops a whole group when one of its perks is removed, so they lost Professional and the Soldier group.
//   - While a perk tree is built, Professional stays as long as the tree has the Soldier group.
//   - Brothers who lost it before get it back when the save is loaded (the Soldier group is then recognised again).
::modONB.SoldierFix <- {
	// Backgrounds that remove Professional
	Backgrounds = [
		"background.hackflows_lancer",
		"background.swordmaster",
		"background.rf_old_swordmaster"
	],

	// Adds Professional if the tree holds every other perk of the Soldier group
	function repair( _perkTree )
	{
		if (_perkTree.hasPerk("perk.rf_professional"))
			return;

		local tier = null;
		foreach (i, row in ::DynamicPerks.PerkGroups.findById("pg.rf_soldier").getTree())
		{
			foreach (perkID in row)
			{
				if (perkID == "perk.rf_professional")
					tier = i + 1;
				else if (!_perkTree.hasPerk(perkID))
					return;
			}
		}
		if (tier != null)
			_perkTree.addPerk("perk.rf_professional", tier);	// also marks the Soldier group as present
	}
};

::modONB.HooksMod.hook("scripts/mods/mod_dynamic_perks/classes/perk_tree", function(q) {
	q.m.ONB_IsBuilding <- false;

	q.build = @(__original) { function build()
	{
		this.m.ONB_IsBuilding = true;
		local ret;
		try
		{
			ret = __original();
		}
		catch (error)
		{
			this.m.ONB_IsBuilding = false;
			throw error;
		}
		this.m.ONB_IsBuilding = false;
		return ret;
	}}.build;

	q.removePerk = @(__original) { function removePerk( _perkID )
	{
		if (this.m.ONB_IsBuilding && _perkID == "perk.rf_professional" && this.hasPerkGroup("pg.rf_soldier"))
			return;
		return __original(_perkID);
	}}.removePerk;
});

::modONB.HooksMod.hook("scripts/entity/tactical/player", function(q) {
	q.onDeserialize = @(__original) { function onDeserialize( _in )
	{
		__original(_in);
		local background = this.getBackground();
		if (background != null && ::modONB.SoldierFix.Backgrounds.find(background.getID()) != null)
			::modONB.SoldierFix.repair(this.getPerkTree());
	}}.onDeserialize;
});
