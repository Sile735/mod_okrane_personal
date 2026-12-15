// Net Pull (Reforged): range 3 instead of 2, and the target is pulled until it stands next to the user
// (2 tiles from range 3, 1 tile from range 2).
::modONB.HooksMod.hook("scripts/skills/actives/rf_net_pull_skill", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		this.m.MaxRange = 3;
		this.m.MaxLevelDifference = 2;
	}}.create;

	// Reforged's version moves the target one tile: straight toward the user, or else to one of the two tiles beside
	// that one if it ends next to the user. Here the target is moved tile by tile toward the user:
	// - from further than 2 tiles away, to an empty tile one closer and not higher than the user. Most targets have two
	//   such tiles, so when the one straight ahead is taken, or leads nowhere, the one beside it is used
	// - the last step, from 2 tiles away, is Reforged's own, so it ends on the tile next to the user it would pick
	// It stops next to the user, or earlier where every way is blocked; no tile when it cannot move at all.
	// Used by onVerifyTarget, onUse and the AI (findTileToKnockBackTo), so they all agree.
	q.getPulledToTile = @(__original) { function getPulledToTile( _userTile, _targetTile )
	{
		local distance = _targetTile.getDistanceTo(_userTile);
		if (distance <= 1)
			return null;
		if (distance == 2)
			return __original(_userTile, _targetTile);

		local ret = null;
		local straight = _targetTile.getDirectionTo(_userTile);
		foreach (turn in [0, 5, 1])	// straight ahead, then the tiles on either side of it
		{
			local dir = (straight + turn) % 6;
			if (!_targetTile.hasNextTile(dir))
				continue;

			local tile = _targetTile.getNextTile(dir);
			if (!tile.IsEmpty || tile.Level > _userTile.Level || tile.getDistanceTo(_userTile) != distance - 1)
				continue;

			local end = this.getPulledToTile(_userTile, tile);
			if (end == null)
				end = tile;
			if (ret == null || end.getDistanceTo(_userTile) < ret.getDistanceTo(_userTile))
				ret = end;
			if (ret.getDistanceTo(_userTile) == 1)
				break;
		}
		return ret;
	}}.getPulledToTile;
});
