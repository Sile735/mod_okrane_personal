// Enemies that would get Death Dealer get Sweeping Strikes instead (it holds the old Death Dealer bonus).
// Only player characters can have the reworked Death Dealer.
::modONB.HooksMod.hook("scripts/skills/skill_container", function(q) {
	q.add = @(__original) { function add( _skill, _order = 0 )
	{
		if (_skill.getID() == "perk.rf_death_dealer" && !::MSU.isNull(this.getActor()) && !::MSU.isKindOf(this.getActor(), "player"))
		{
			if (!this.hasSkill("perk.rf_sweeping_strikes"))
				return __original(::new("scripts/skills/perks/perk_rf_sweeping_strikes"), _order);
			return;
		}
		return __original(_skill, _order);
	}}.add;
});
