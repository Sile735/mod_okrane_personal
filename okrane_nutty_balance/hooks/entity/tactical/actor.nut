// Death Dealer counts walking step by step (only steps actually made, e.g. not ones blocked for lack of AP).
// Other changes of position (dashes, swaps, teleports) are counted by the perk itself.
::modONB.HooksMod.hook("scripts/entity/tactical/actor", function(q) {
	q.onMovementStep = @(__original) { function onMovementStep( _tile, _levelDifference )
	{
		local ret = __original(_tile, _levelDifference);
		if (ret)
		{
			local deathDealer = this.getSkills().getSkillByID("perk.rf_death_dealer");
			if (deathDealer != null && "onWalkStep" in deathDealer)
				deathDealer.onWalkStep(_tile);
		}
		return ret;
	}}.onMovementStep;
});
