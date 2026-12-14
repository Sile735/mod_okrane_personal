// Death Dealer reworked (its old AOE bonus now lives in Sweeping Strikes):
// if you moved this turn, your next attack deals +10% damage, plus +5% for every tile moved after the first. No cap.
// The bonus works like Vigorous Assault's: tiles add up over the turn, melee and throwing attacks only, and it is
// spent by using any skill (an AOE attack gets it on every target), waiting, ending the turn or swapping weapons.
::modONB.HooksMod.hook("scripts/skills/perks/perk_rf_death_dealer", function(q) {
	q.m.TilesMoved <- 0;
	q.m.FirstTileBonus <- 10;	// percent
	q.m.BonusPerTile <- 5;		// percent, for every tile after the first

	q.create = @(__original) { function create()
	{
		__original();
		this.m.Description = "The momentum of this character\'s movement lends weight to the next attack.";
		this.m.Type = ::Const.SkillType.Perk | ::Const.SkillType.StatusEffect;
	}}.create;

	q.isHidden <- function()
	{
		return this.m.TilesMoved == 0;
	}

	q.getTilesMoved <- function()
	{
		local tiles = this.m.TilesMoved;
		local actor = this.getContainer().getActor();
		if (actor.isPlacedOnMap() && actor.isPreviewing() && actor.getPreviewSkill() == null && actor.getPreviewMovement() != null)
			tiles += actor.getPreviewMovement().Tiles;
		return tiles;
	}

	q.getDamageBonus <- function()
	{
		local tiles = this.getTilesMoved();
		return tiles <= 0 ? 0 : this.m.FirstTileBonus + this.m.BonusPerTile * (tiles - 1);
	}

	q.getTooltip <- function()
	{
		local ret = this.skill.getTooltip();
		ret.push({
			id = 10,
			type = "text",
			icon = "ui/icons/damage_dealt.png",
			text = ::Reforged.Mod.Tooltips.parseString("The next attack deals " + ::MSU.Text.colorizeValue(this.getDamageBonus(), {AddSign = true, AddPercent = true}) + " damage")
		});
		ret.push({
			id = 20,
			type = "text",
			icon = "ui/icons/warning.png",
			text = ::Reforged.Mod.Tooltips.parseString("Will expire upon using any skill, [waiting|Concept.Wait] or ending the [turn|Concept.Turn], or swapping any item except to/from a throwing weapon")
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
		local bonus = this.getDamageBonus();
		if (bonus > 0 && this.isSkillValid(_skill))
			_properties.DamageTotalMult *= 1.0 + bonus * 0.01;
	}}.onAnySkillUsed;

	q.onQueryTooltip = @() { function onQueryTooltip( _skill, _tooltip )
	{
		local bonus = this.getDamageBonus();
		if (bonus > 0 && this.isSkillValid(_skill))
		{
			_tooltip.push({
				id = 100,
				type = "text",
				icon = "ui/icons/damage_dealt.png",
				text = ::Reforged.Mod.Tooltips.parseString("Deals " + ::MSU.Text.colorizeValue(bonus, {AddSign = true, AddPercent = true}) + " damage due to " + ::Reforged.NestedTooltips.getNestedPerkName(this))
			});
		}
	}}.onQueryTooltip;

	q.onMovementStarted <- function( _tile, _numTiles )
	{
		this.m.TilesMoved += _numTiles;
	}

	q.onAnySkillExecuted <- function( _skill, _targetTile, _targetEntity, _forFree )
	{
		this.m.TilesMoved = 0;
	}

	q.onPayForItemAction <- function( _skill, _items )
	{
		foreach (item in _items)
		{
			if (item != null && item.isItemType(::Const.Items.ItemType.Weapon) && item.isWeaponType(::Const.Items.WeaponType.Throwing))
				return;
		}
		this.m.TilesMoved = 0;
	}

	q.onWaitTurn <- function() { this.m.TilesMoved = 0; }
	q.onResumeTurn <- function() { this.m.TilesMoved = 0; }
	q.onTurnStart <- function() { this.m.TilesMoved = 0; }
	q.onTurnEnd <- function() { this.m.TilesMoved = 0; }

	q.onCombatFinished <- function()
	{
		this.skill.onCombatFinished();
		this.m.TilesMoved = 0;
	}
});
