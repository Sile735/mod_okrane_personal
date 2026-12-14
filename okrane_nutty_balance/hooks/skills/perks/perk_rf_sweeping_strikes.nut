// Sweeping Strikes: Death Dealer is merged into it (Death Dealer is no longer in the Agile group).
// Melee AOE attacks also get Death Dealer's +10% chance to hit and 10% more damage.
// A character that still has Death Dealer (older brothers, Reforged's enemies) does not get the bonus twice.
::modONB.HooksMod.hook("scripts/skills/perks/perk_rf_sweeping_strikes", function(q) {
	q.m.DeathDealerHitChance <- 10;
	q.m.DeathDealerDamageMult <- 1.1;

	q.isDeathDealerBonusActive <- function( _skill )
	{
		return this.isSkillValid(_skill) && !this.getContainer().hasSkill("perk.rf_death_dealer");
	}

	q.onAnySkillUsed = @(__original) { function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		__original(_skill, _targetEntity, _properties);
		if (this.isDeathDealerBonusActive(_skill))
		{
			_properties.DamageTotalMult *= this.m.DeathDealerDamageMult;
			_properties.MeleeSkill += this.m.DeathDealerHitChance;
		}
	}}.onAnySkillUsed;

	q.onQueryTooltip = @(__original) { function onQueryTooltip( _skill, _tooltip )
	{
		__original(_skill, _tooltip);
		if (this.isDeathDealerBonusActive(_skill))
		{
			_tooltip.push({
				id = 100,
				type = "text",
				icon = "ui/icons/hitchance.png",
				text = ::Reforged.Mod.Tooltips.parseString("Has " + ::MSU.Text.colorizeValue(this.m.DeathDealerHitChance, {AddSign = true, AddPercent = true}) + " chance to hit due to " + ::Reforged.NestedTooltips.getNestedPerkName(this))
			});
		}
	}}.onQueryTooltip;
});
