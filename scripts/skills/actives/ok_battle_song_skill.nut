// Battle Song (Battle Chanter perk, while holding a Lute): every ally within 6 tiles gains the Battle Song effect
// (scripts/skills/effects/ok_battle_song_effect.nut): Resolve +20% and Initiative +10% of the singer's Resolve,
// wearing off evenly over 4 turns. Playing again refreshes it: the stronger bonus is kept and the 4 turns start over.
this.ok_battle_song_skill <- ::inherit("scripts/skills/skill", {
	m = {
		Range = 6,
		ResolvePct = 0.2,		// of the singer's Resolve, added to the allies' Resolve
		InitiativePct = 0.1		// of the singer's Resolve, added to the allies' Initiative
	},
	function create()
	{
		this.m.ID = "actives.ok_battle_song";
		this.m.Name = "Battle Song";
		this.m.Description = "Strike up a rousing song on your lute. Allies within earshot stand firmer and move quicker while it rings in their ears.";
		this.m.Icon = "ui/perks/perk_42_active.png";			// placeholder: vanilla art
		this.m.IconDisabled = "ui/perks/perk_42_active_sw.png";
		this.m.Overlay = "perk_42_active";
		this.m.SoundOnUse = [
			"sounds/combat/dlc4/prophet_chant_01.wav",
			"sounds/combat/dlc4/prophet_chant_02.wav",
			"sounds/combat/dlc4/prophet_chant_03.wav",
			"sounds/combat/dlc4/prophet_chant_04.wav"
		];
		this.m.Type = ::Const.SkillType.Active;
		this.m.Order = ::Const.SkillOrder.NonTargeted;
		this.m.IsSerialized = false;
		this.m.IsActive = true;
		this.m.IsTargeted = false;
		this.m.IsStacking = false;
		this.m.IsAttack = false;
		this.m.IsVisibleTileNeeded = false;
		this.m.ActionPointCost = 5;
		this.m.FatigueCost = 20;
		this.m.MinRange = 0;
		this.m.MaxRange = 0;
	}

	function getResolveBonus()
	{
		return ::Math.floor(this.getContainer().getActor().getBravery() * this.m.ResolvePct);
	}

	function getInitiativeBonus()
	{
		return ::Math.floor(this.getContainer().getActor().getBravery() * this.m.InitiativePct);
	}

	function getTooltip()
	{
		local ret = this.skill.getDefaultUtilityTooltip();

		// Actual numbers only for a real character (not the perk tree preview)
		local isReal = this.getContainer().getActor().getID() != ::MSU.getDummyPlayer().getID();
		local resolve = isReal ? " (" + ::MSU.Text.colorizeValue(this.getResolveBonus(), {AddSign = true}) + ")" : "";
		local initiative = isReal ? " (" + ::MSU.Text.colorizeValue(this.getInitiativeBonus(), {AddSign = true}) + ")" : "";

		ret.extend([
			{
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString("Every ally within " + ::MSU.Text.colorPositive(this.m.Range) + " tiles gains [$ $|Skill+ok_battle_song_effect]")
			},
			{
				id = 11,
				type = "text",
				icon = "ui/icons/bravery.png",
				text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizePct(this.m.ResolvePct) + " of your [Resolve|Concept.Bravery] added to their Resolve" + resolve)
			},
			{
				id = 12,
				type = "text",
				icon = "ui/icons/initiative.png",
				text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizePct(this.m.InitiativePct) + " of your [Resolve|Concept.Bravery] added to their [Initiative|Concept.Initiative]" + initiative)
			},
			{
				id = 13,
				type = "text",
				icon = "ui/icons/special.png",
				text = "The song wears off evenly over " + ::MSU.Text.colorNeutral(::modONB.BattleChanter.SongTurns) + " turns. Playing it again keeps the stronger bonus and starts the turns over"
			}
		]);
		return ret;
	}

	function onUse( _user, _targetTile )
	{
		local resolve = this.getResolveBonus();
		local initiative = this.getInitiativeBonus();
		local myTile = _user.getTile();
		foreach (ally in ::Tactical.Entities.getInstancesOfFaction(_user.getFaction()))
		{
			if (ally.getID() == _user.getID() || !ally.isAlive() || !ally.isPlacedOnMap())
				continue;
			if (ally.getTile().getDistanceTo(myTile) > this.m.Range)
				continue;

			local effect = ally.getSkills().getSkillByID("effects.ok_battle_song");
			if (effect == null)
			{
				effect = ::new("scripts/skills/effects/ok_battle_song_effect");
				effect.setSong(_user, resolve, initiative);
				ally.getSkills().add(effect);
			}
			else
			{
				effect.setSong(_user, resolve, initiative);
				effect.spawnIcon(effect.m.Overlay, ally.getTile());
				ally.getSkills().update();
			}
		}
		return true;
	}
});
