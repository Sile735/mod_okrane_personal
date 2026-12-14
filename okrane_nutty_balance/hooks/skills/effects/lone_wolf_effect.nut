// Lone Wolf: active whenever no ally is adjacent.
// Reforged also allowed at most one ally within 2 tiles; that extra rule is dropped.
::modONB.HooksMod.hook("scripts/skills/effects/lone_wolf_effect", function(q) {
	q.isInValidPosition = @() { function isInValidPosition()
	{
		local actor = this.getContainer().getActor();
		if (!actor.isPlacedOnMap())
			return false;

		local myTile = actor.getTile();
		foreach (ally in ::Tactical.Entities.getInstancesOfFaction(actor.getFaction()))
		{
			if (ally.getID() == actor.getID() || !ally.isPlacedOnMap())
				continue;

			if (ally.getTile().getDistanceTo(myTile) == 1)
				return false;
		}

		return true;
	}}.isInValidPosition;
});
