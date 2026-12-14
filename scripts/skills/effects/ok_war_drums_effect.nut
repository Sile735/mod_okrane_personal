// Drums of War effect from a Battle Chanter's War Drum (scripts/skills/actives/ok_war_drums_skill.nut): like the
// barbarian drummers' effect, but sheds 10 Fatigue instead of 15. Same ID, so it is still received once per turn.
this.ok_war_drums_effect <- ::inherit("scripts/skills/effects/drums_of_war_effect", {
	m = {
		FatigueRecovered = 10
	},
	function create()
	{
		this.drums_of_war_effect.create();
	}

	function getTooltip()
	{
		local ret = this.skill.getTooltip();
		ret.push({
			id = 10,
			type = "text",
			icon = "ui/icons/fatigue.png",
			text = ::Reforged.Mod.Tooltips.parseString("Built [Fatigue|Concept.Fatigue] is reduced by " + ::MSU.Text.colorPositive(this.m.FatigueRecovered) + " when this effect is received")
		});
		ret.push({
			id = 20,
			type = "text",
			icon = "ui/icons/warning.png",
			text = ::Reforged.Mod.Tooltips.parseString("Cannot receive this effect more than once per [turn|Concept.Turn]")
		});
		return ret;
	}

	function onAdded()
	{
		local actor = this.getContainer().getActor();
		actor.setFatigue(::Math.max(0, actor.getFatigue() - this.m.FatigueRecovered));
		this.spawnIcon(this.m.Overlay, actor.getTile());
	}
});
