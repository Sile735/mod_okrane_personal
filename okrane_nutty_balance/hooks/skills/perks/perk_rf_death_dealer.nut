// Death Dealer reworked (its old AOE bonus now lives in Sweeping Strikes):
// if you moved this turn, your next attack deals +10% damage, plus +5% for every tile moved after the first. No cap.
//
// Any movement counts: walking (counted along its path, see hooks/entity/tactical/actor.nut) and every other change of
// position - dashes (Lunge, Swift Stab), Footwork, Rotation, Dynamic Duo, being pushed back - counted as the distance
// between where you were and where you are now. Tiles add up over the turn.
//
// The bonus is spent by your next attack (all of it: an AOE attack gets it on every target), by waiting, ending the
// turn, or swapping weapons (except to/from a throwing weapon). Only melee and throwing attacks get the bonus.
// An attack is spent lazily, when the next action starts, so that dash attacks whose strike lands after the skill
// returns (Lunge, Swift Stab) still get it, including the tile of the dash itself.
::modONB.HooksMod.hook("scripts/skills/perks/perk_rf_death_dealer", function(q) {
	q.m.TilesMoved <- 0;
	q.m.AnchorTile <- null;			// where the character stood when movement was last counted
	q.m.WalkPath <- [];				// tiles of the walk going on that are not counted yet, in order
	q.m.PendingAttackID <- null;	// the attack that will spend the bonus
	q.m.LandedTime <- null;			// when that attack struck (null: not yet)
	q.m.FirstTileBonus <- 10;		// percent
	q.m.BonusPerTile <- 5;			// percent, for every tile after the first
	q.m.DashSkills <- ["actives.lunge", "actives.nwm_swift_stab"];	// attacks that dash one tile before striking

	q.create = @(__original) { function create()
	{
		__original();
		this.m.Description = "The momentum of this character\'s movement lends weight to the next attack.";
		this.m.Type = ::Const.SkillType.Perk | ::Const.SkillType.StatusEffect;
	}}.create;

// ---- Movement bookkeeping

	q.resetMovement <- function()
	{
		this.m.TilesMoved = 0;
		this.m.PendingAttackID = null;
		this.m.LandedTime = null;
		this.m.WalkPath = [];
		local actor = this.getContainer().getActor();
		this.m.AnchorTile = actor.isPlacedOnMap() ? actor.getTile() : null;
	}

	q.isSpent <- function()
	{
		return this.m.PendingAttackID != null && this.m.LandedTime != null;
	}

	q.addTiles <- function( _num )
	{
		if (_num <= 0)
			return;
		if (this.isSpent())	// movement after the attack struck counts for the next one
		{
			this.m.TilesMoved = 0;
			this.m.PendingAttackID = null;
			this.m.LandedTime = null;
		}
		this.m.TilesMoved += _num;
	}

	// Index in WalkPath of the tile the character stands on, -1 if it is not on the path
	q.getWalkIndex <- function()
	{
		local tile = this.getContainer().getActor().getTile();
		for (local i = this.m.WalkPath.len() - 1; i >= 0; i--)
		{
			if (this.m.WalkPath[i].getDistanceTo(tile) == 0)
				return i;
		}
		return -1;
	}

	// Tiles moved since the anchor: the steps reached while walking, otherwise the distance to where the character is
	// now. Steps announced but not reached yet count nothing: the game announces a step before the walk starts, while
	// the character still stands on the old tile (and can still be stopped there).
	q.getUncountedTiles <- function()
	{
		local actor = this.getContainer().getActor();
		if (this.m.AnchorTile == null || !actor.isPlacedOnMap())
			return 0;
		local idx = this.getWalkIndex();
		return idx >= 0 ? idx + 1 : this.m.AnchorTile.getDistanceTo(actor.getTile());
	}

	// Counts any change of position since the last count (walking, dashes, swaps, teleports, being pushed).
	// _isWalkOver: no walk is going on any more, so steps that were not reached are dropped.
	q.syncPosition <- function( _isWalkOver = false )
	{
		local actor = this.getContainer().getActor();
		if (!actor.isPlacedOnMap())
			return;
		this.addTiles(this.getUncountedTiles());
		this.m.AnchorTile = actor.getTile();
		this.m.WalkPath = _isWalkOver ? [] : this.m.WalkPath.slice(this.getWalkIndex() + 1);
	}

	// Called by the actor for every step of walking, before the step is made
	q.onWalkStep <- function( _tile )
	{
		if (this.m.AnchorTile == null)
			this.m.AnchorTile = this.getContainer().getActor().getTile();
		this.m.WalkPath.push(_tile);
	}

// ---- Bonus

	// Tiles the next attack would count, for tooltips and the effect icon
	q.getTilesMoved <- function( _skill = null, _targetEntity = null )
	{
		local tiles = this.isSpent() ? 0 : this.m.TilesMoved;
		tiles += this.getUncountedTiles();
		local actor = this.getContainer().getActor();
		if (actor.isPlacedOnMap() && actor.isPreviewing() && actor.getPreviewSkill() == null && actor.getPreviewMovement() != null)
			tiles += actor.getPreviewMovement().Tiles;
		if (_skill != null && this.m.DashSkills.find(_skill.getID()) != null)
		{
			// the dash ends next to the target
			if (_targetEntity != null && _targetEntity.isPlacedOnMap() && actor.isPlacedOnMap())
				tiles += ::Math.max(1, _targetEntity.getTile().getDistanceTo(actor.getTile()) - 1);
			else
				tiles += 1;
		}
		return tiles;
	}

	q.getBonusForTiles <- function( _tiles )
	{
		return _tiles <= 0 ? 0 : this.m.FirstTileBonus + this.m.BonusPerTile * (_tiles - 1);
	}

	q.isHidden <- function()
	{
		return this.getTilesMoved() == 0;
	}

	q.getTooltip <- function()
	{
		local ret = this.skill.getTooltip();
		ret.push({
			id = 10,
			type = "text",
			icon = "ui/icons/damage_dealt.png",
			text = ::Reforged.Mod.Tooltips.parseString("The next attack deals " + ::MSU.Text.colorizeValue(this.getBonusForTiles(this.getTilesMoved()), {AddSign = true, AddPercent = true}) + " damage")
		});
		ret.push({
			id = 20,
			type = "text",
			icon = "ui/icons/warning.png",
			text = ::Reforged.Mod.Tooltips.parseString("Will expire upon attacking, [waiting|Concept.Wait] or ending the [turn|Concept.Turn], or swapping any item except to/from a throwing weapon")
		});
		return ret;
	}

	q.isSkillValid <- function( _skill )
	{
		if (!_skill.isAttack())
			return false;
		if (!_skill.isRanged())
			return true;
		local weapon = _skill.getItem();
		return !::MSU.isNull(weapon) && weapon.isItemType(::Const.Items.ItemType.Weapon) && weapon.isWeaponType(::Const.Items.WeaponType.Throwing);
	}

	q.onAnySkillUsed = @() { function onAnySkillUsed( _skill, _targetEntity, _properties )
	{
		local tiles;
		if (this.m.PendingAttackID != null && _skill.getID() == this.m.PendingAttackID && (this.m.LandedTime == null || this.m.LandedTime == ::Time.getVirtualTimeF()))
		{
			// The attack is striking now (every target of an AOE attack strikes in the same moment).
			// A dash that happened as part of it counts.
			if (this.m.LandedTime == null)
			{
				this.syncPosition();
				this.m.LandedTime = ::Time.getVirtualTimeF();
			}
			tiles = this.m.TilesMoved;
		}
		else
		{
			tiles = this.getTilesMoved(_skill, _targetEntity);	// hit chance and damage previews
		}

		local bonus = this.getBonusForTiles(tiles);
		if (bonus > 0 && this.isSkillValid(_skill))
			_properties.DamageTotalMult *= 1.0 + bonus * 0.01;
	}}.onAnySkillUsed;

	q.onQueryTooltip = @() { function onQueryTooltip( _skill, _tooltip )
	{
		if (!this.isSkillValid(_skill))
			return;
		local bonus = this.getBonusForTiles(this.getTilesMoved(_skill));
		if (bonus > 0)
		{
			_tooltip.push({
				id = 100,
				type = "text",
				icon = "ui/icons/damage_dealt.png",
				text = ::Reforged.Mod.Tooltips.parseString("Deals " + ::MSU.Text.colorizeValue(bonus, {AddSign = true, AddPercent = true}) + " damage due to " + ::Reforged.NestedTooltips.getNestedPerkName(this))
			});
		}
	}}.onQueryTooltip;

// ---- Events

	q.onMovementStarted <- function( _tile, _numTiles )
	{
		this.syncPosition();
	}

	q.onMovementFinished <- function()
	{
		this.syncPosition(true);
	}

	q.onBeforeAnySkillExecuted <- function( _skill, _targetTile, _targetEntity, _forFree )
	{
		this.syncPosition(true);
		if (this.m.PendingAttackID != null)	// a new action: the previous attack has spent the bonus
		{
			this.m.TilesMoved = 0;
			this.m.PendingAttackID = null;
			this.m.LandedTime = null;
		}
		if (_skill.isAttack())
			this.m.PendingAttackID = _skill.getID();
	}

	q.onAnySkillExecuted <- function( _skill, _targetTile, _targetEntity, _forFree )
	{
		this.syncPosition();
	}

	q.onPayForItemAction <- function( _skill, _items )
	{
		foreach (item in _items)
		{
			if (item != null && item.isItemType(::Const.Items.ItemType.Weapon) && item.isWeaponType(::Const.Items.WeaponType.Throwing))
				return;
		}
		this.resetMovement();
	}

	q.onCombatStarted <- function() { this.resetMovement(); }
	q.onWaitTurn <- function() { this.resetMovement(); }
	q.onResumeTurn <- function() { this.resetMovement(); }
	q.onTurnStart <- function() { this.resetMovement(); }
	q.onTurnEnd <- function() { this.resetMovement(); }

	q.onCombatFinished <- function()
	{
		this.skill.onCombatFinished();
		this.m.TilesMoved = 0;
		this.m.AnchorTile = null;
		this.m.PendingAttackID = null;
		this.m.LandedTime = null;
	}
});
