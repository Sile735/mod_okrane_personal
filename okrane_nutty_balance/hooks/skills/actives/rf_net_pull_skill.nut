// Net Pull (Reforged): range 3 instead of 2, and the target is pulled in a straight line until it stands next to
// the user (2 tiles from range 3, 1 tile from range 2).
::modONB.HooksMod.hook("scripts/skills/actives/rf_net_pull_skill", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		this.m.MaxRange = 3;
		this.m.MaxLevelDifference = 2;
	}}.create;

	// Reforged's version moves the target one tile: straight toward the user, or else to one of the two tiles beside
	// that one if it ends next to the user. Here the target is moved tile by tile along the line to the user:
	// - while it is more than 2 tiles away, only the straight step (empty, not higher than the user, one tile closer)
	// - the last step, from 2 tiles away, is Reforged's own, so it ends on the tile next to the user it would pick
	// It stops next to the user, or earlier where the line is blocked; no tile when it cannot move at all.
	// Used by onVerifyTarget, onUse and the AI (findTileToKnockBackTo), so they all agree.
	q.getPulledToTile = @(__original) { function getPulledToTile( _userTile, _targetTile )
	{
		local tile = _targetTile;
		local distance = tile.getDistanceTo(_userTile);
		while (distance > 1)
		{
			local next = null;
			if (distance == 2)
			{
				next = __original(_userTile, tile);
			}
			else
			{
				local dir = tile.getDirectionTo(_userTile);
				if (tile.hasNextTile(dir))
				{
					local t = tile.getNextTile(dir);
					if (t.IsEmpty && t.Level <= _userTile.Level && t.getDistanceTo(_userTile) == distance - 1)
						next = t;
				}
			}

			if (next == null)
				break;
			tile = next;
			distance = tile.getDistanceTo(_userTile);
		}

		return tile.isSameTileAs(_targetTile) ? null : tile;
	}}.getPulledToTile;
});
