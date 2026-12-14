// Drums of War for a Battle Chanter holding a War Drum: the barbarian drummers' skill, weaker: 6 AP, 30 Fatigue (vanilla
// 15), allies shed 10 Fatigue (vanilla 15, scripts/skills/effects/ok_war_drums_effect.nut), once per turn, and only
// the allies within 6 tiles instead of the whole field.
this.ok_war_drums_skill <- ::inherit("scripts/skills/actives/drums_of_war_skill", {
	m = {
		Range = 6
	},
	function create()
	{
		this.drums_of_war_skill.create();
		this.m.ID = "actives.ok_war_drums";
		this.m.ActionPointCost = 6;
		this.m.FatigueCost = 30;
	}

	function getTooltip()
	{
		local ret = this.skill.getDefaultUtilityTooltip();
		ret.push({
			id = 10,
			type = "text",
			icon = "ui/icons/fatigue.png",
			text = ::Reforged.Mod.Tooltips.parseString("You and every ally within " + ::MSU.Text.colorPositive(this.m.Range) + " tiles gain the [Drums of War|Skill+ok_war_drums_effect] effect")
		});
		return ret;
	}

	function onUse( _user, _targetTile )
	{
		local myTile = _user.getTile();
		foreach (a in ::Tactical.Entities.getInstancesOfFaction(_user.getFaction()))
		{
			if (a.getID() == _user.getID() || !a.isAlive() || !a.isPlacedOnMap())
				continue;
			if (a.getTile().getDistanceTo(myTile) > this.m.Range || a.getFatigue() == 0)
				continue;
			if (!a.getSkills().hasSkill("effects.drums_of_war"))
				a.getSkills().add(::new("scripts/skills/effects/ok_war_drums_effect"));
		}

		// As in vanilla, the drummer gets it too
		if (!this.getContainer().hasSkill("effects.drums_of_war"))
			this.getContainer().add(::new("scripts/skills/effects/ok_war_drums_effect"));
		return true;
	}
});
