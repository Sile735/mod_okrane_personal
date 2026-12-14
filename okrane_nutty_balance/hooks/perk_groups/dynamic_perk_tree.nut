// Perk tree building (Dynamic Perks), applied to every background, vanilla or modded:
//   - Trapper is merged into Knave: wherever a background's perk tree would get Trapper, it gets Knave.
//     A background that rolled between them (Anatomist 30% Knave / 70% Trapper) now always gets Knave;
//     a chance for Trapper becomes the same chance for Knave (Barbarian 10%).
//   - Backgrounds that suit the Soldier group get it with a chance (::modONB.PerkTrees.SoldierChance),
//     on top of their other Exclusive groups.
::modONB.PerkTrees <- {
	SoldierChance = 40,
	// Script names of the backgrounds (subclasses such as the southern Companion are included through their parent)
	SoldierBackgrounds = [
		"bodyguard_background",		// More Backgrounds and Events
		"champion_background",		// More Backgrounds and Events
		"myrmidon_background",		// More Backgrounds and Events
		"arbalester_background",	// More Backgrounds and Events
		"hedge_knight_background",
		"bastard_background",
		"companion_2h_background",
		"companion_2h_southern_background"
	],

	function getsSoldierChance( _background )
	{
		return this.SoldierBackgrounds.find(_background.ClassName) != null;
	}

	// Resolves one DynamicMap entry (an array, or a function returning one) and applies the Knave merge
	function resolveGroups( _entry, _perkTree )
	{
		local groups = typeof _entry == "function" ? _entry(_perkTree) : _entry;
		local ret = [];
		foreach (id in groups)
		{
			if (id == "pg.rf_trapper")
				id = "pg.rf_knave";
			if (id != "DynamicPerks_NoPerkGroup" && id != "DynamicPerks_RandomPerkGroup" && ret.find(id) != null)
				continue;
			ret.push(id);
		}
		return ret;
	}
};

::modONB.HooksMod.hook("scripts/mods/mod_dynamic_perks/classes/perk_tree", function(q) {
	q.addFromDynamicMap = @(__original) { function addFromDynamicMap()
	{
		local originalMap = this.m.DynamicMap;
		local map = {};
		foreach (collectionID, entry in originalMap)
		{
			map[collectionID] <- (@(_entry) @(_perkTree) ::modONB.PerkTrees.resolveGroups(_entry, _perkTree))(entry);
		}

		local background = ::MSU.isNull(this.getActor()) ? null : this.getActor().getBackground();
		if (background != null && ::modONB.PerkTrees.getsSoldierChance(background))
		{
			local exclusive = "pgc.rf_exclusive_1" in map ? map["pgc.rf_exclusive_1"] : @(_perkTree) [];
			map["pgc.rf_exclusive_1"] <- function( _perkTree ) {
				local groups = exclusive(_perkTree);
				if (groups.find("pg.rf_soldier") == null && ::Math.rand(1, 100) <= ::modONB.PerkTrees.SoldierChance)
					groups.push("pg.rf_soldier");
				return groups;
			};
		}

		this.m.DynamicMap = map;
		local ret;
		try
		{
			ret = __original();
		}
		catch (error)
		{
			this.m.DynamicMap = originalMap;
			throw error;
		}
		this.m.DynamicMap = originalMap;
		return ret;
	}}.addFromDynamicMap;
});
