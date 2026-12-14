// Sweeping Strikes: the old Death Dealer is merged into it.
// Melee AOE attacks also get +10% chance to hit and 10% more damage.
::modONB.HooksMod.hook("scripts/skills/perks/perk_rf_sweeping_strikes", function(q) {
	q.m.AOEHitChance <- 10;
	q.m.AOEDamageMult <- 1.1;

	q.onAnySkillUsed = @(__original) { function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		__original(_skill, _targetEntity, _properties);
		if (this.isSkillValid(_skill))
		{
			_properties.DamageTotalMult *= this.m.AOEDamageMult;
			_properties.MeleeSkill += this.m.AOEHitChance;
		}
	}}.onAnySkillUsed;

	q.onQueryTooltip = @(__original) { function onQueryTooltip( _skill, _tooltip )
	{
		__original(_skill, _tooltip);
		if (this.isSkillValid(_skill))
		{
			_tooltip.push({
				id = 100,
				type = "text",
				icon = "ui/icons/hitchance.png",
				text = ::Reforged.Mod.Tooltips.parseString("Has " + ::MSU.Text.colorizeValue(this.m.AOEHitChance, {AddSign = true, AddPercent = true}) + " chance to hit due to " + ::Reforged.NestedTooltips.getNestedPerkName(this))
			});
		}
	}}.onQueryTooltip;
});
