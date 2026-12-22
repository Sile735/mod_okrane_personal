// Refill Bags: the second active skill of Trickster's Purses (okrane_nutty_balance/hooks/skills/perks/perk_rf_tricksters_purses.nut).
// Scoops sand or dirt off the ground into every empty bag slot: Throw Pocket Sand gets one use for each empty bag slot
// again, as at the start of the battle. 6 AP, cannot be used while an enemy is adjacent.
// Icon: vanilla Throw Dirt placeholder.
this.ok_refill_bags_skill <- ::inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "actives.ok_refill_bags";
		this.m.Name = "Refill Bags";
		this.m.Description = "Scoop sand and dirt off the ground into your empty pouches, ready to be thrown in someone\'s eyes again.";
		this.m.Icon = "skills/active_215.png";
		this.m.IconDisabled = "skills/active_215_sw.png";
		this.m.SoundOnUse = [
			"sounds/enemies/dlc6/throw_dirt_01.wav",
			"sounds/enemies/dlc6/throw_dirt_02.wav",
			"sounds/enemies/dlc6/throw_dirt_03.wav"
		];
		this.m.Type = ::Const.SkillType.Active;
		this.m.Order = ::Const.SkillOrder.Any;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsTargeted = false;
		this.m.IsStacking = false;
		this.m.IsAttack = false;
		this.m.ActionPointCost = 6;
		this.m.FatigueCost = 10;
	}

	function getTooltip()
	{
		local ret = this.skill.getDefaultUtilityTooltip();
		ret.push({
			id = 10,
			type = "text",
			icon = "ui/icons/special.png",
			text = ::Reforged.Mod.Tooltips.parseString("Fill every empty [bag slot|Concept.BagSlots] with sand: [$ $|Skill+rf_pocket_sand_skill] gets one use for each of them")
		});

		local actor = this.getContainer().getActor();
		if (!actor.isPlacedOnMap())
			return ret;

		local pocketSand = this.getPocketSand();
		if (pocketSand != null && this.getMissingUses() > 0)
		{
			ret.push({
				id = 11,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Uses after refilling: " + ::MSU.Text.colorPositive(pocketSand.getMaximumUses())
			});
		}
		else
		{
			ret.push({
				id = 11,
				type = "text",
				icon = "ui/tooltips/warning.png",
				text = ::MSU.Text.colorNegative("No empty bag slot to fill")
			});
		}

		if (this.isEnemyAdjacent())
		{
			ret.push({
				id = 12,
				type = "text",
				icon = "ui/tooltips/warning.png",
				text = ::MSU.Text.colorNegative("Cannot be used while an enemy is adjacent")
			});
		}
		return ret;
	}

	function getPocketSand()
	{
		return this.getContainer().getSkillByID("actives.rf_pocket_sand_skill");
	}

	function getMissingUses()
	{
		local pocketSand = this.getPocketSand();
		return pocketSand == null ? 0 : pocketSand.getMaximumUses() - pocketSand.getRemainingUses();
	}

	function isEnemyAdjacent()
	{
		local actor = this.getContainer().getActor();
		if (!actor.isPlacedOnMap())
			return false;
		local tile = actor.getTile();
		for (local i = 0; i < 6; i++)
		{
			if (!tile.hasNextTile(i))
				continue;
			local next = tile.getNextTile(i);
			if (next.IsOccupiedByActor && !next.getEntity().isAlliedWith(actor))
				return true;
		}
		return false;
	}

	function isUsable()
	{
		return this.skill.isUsable() && this.getContainer().getActor().isPlacedOnMap() && this.getMissingUses() > 0 && !this.isEnemyAdjacent();
	}

	function onUse( _user, _targetTile )
	{
		local pocketSand = this.getPocketSand();
		if (pocketSand != null)
			pocketSand.m.RemainingUses = pocketSand.getMaximumUses();
		return true;
	}
});
