// Battle Song (Battle Chanter perk, while holding a Lute): every ally within 6 tiles gains the Battle Song effect
// (scripts/skills/effects/ok_battle_song_effect.nut): Resolve +20% and Initiative +10% of the singer's Resolve,
// wearing off evenly over 4 turns. Two songs can ring at once and add up, each fading on its own; a third replaces the
// weaker of the two if it is stronger.
this.ok_battle_song_skill <- ::inherit("scripts/skills/skill", {
	m = {
		Range = 6,
		ResolvePct = 0.2,		// of the singer's Resolve, added to the allies' Resolve
		InitiativePct = 0.1,		// of the singer's Resolve, added to the allies' Initiative
		LastSong = -1			// index in SoundOnUse of the song played last this combat, -1 = none yet
	},
	function create()
	{
		this.m.ID = "actives.ok_battle_song";
		this.m.Name = "Battle Song";
		this.m.Description = "Strike up a rousing song on your lute. Allies within earshot stand firmer and move quicker while it rings in their ears.";
		this.m.Icon = "skills/ok_battle_song.png";
		this.m.IconDisabled = "skills/ok_battle_song_sw.png";
		this.m.Overlay = "ok_battle_song";	// sprite in gfx/icons.png (brushes/effects.brush)
		// Two lute phrases (see sound_drafts/battle_song in the workspace). The first song of a combat is picked at
		// random, then they alternate: see use(). All are listed here so the game preloads them.
		this.m.SoundOnUse = [
			"sounds/ok_battle_song_01.wav",
			"sounds/ok_battle_song_02.wav"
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
				text = "The song wears off evenly over " + ::MSU.Text.colorPositive(::modONB.BattleChanter.SongTurns) + " turns. Up to " + ::MSU.Text.colorPositive(::modONB.BattleChanter.MaxSongs) + " songs ring at once and add up, each fading on its own. A further song replaces the weaker one if it is stronger"
			}
		]);
		return ret;
	}

	function onCombatStarted()
	{
		this.skill.onCombatStarted();
		this.m.LastSong = -1;
	}

	// Vanilla use() plays a random entry of SoundOnUse: hand it only the song whose turn it is
	function use( _targetTile, _forFree = false )
	{
		local songs = this.m.SoundOnUse;
		local next = this.m.LastSong < 0 ? ::Math.rand(0, songs.len() - 1) : (this.m.LastSong + 1) % songs.len();
		this.m.SoundOnUse = [songs[next]];
		local used = false;
		try
		{
			used = this.skill.use(_targetTile, _forFree);
		}
		catch (err)
		{
			this.m.SoundOnUse = songs;
			throw err;
		}
		this.m.SoundOnUse = songs;
		if (used)
			this.m.LastSong = next;
		return used;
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
				effect.addSong(_user, resolve, initiative);
				ally.getSkills().add(effect);
			}
			else
			{
				effect.addSong(_user, resolve, initiative);
				effect.spawnIcon(effect.m.Overlay, ally.getTile());
				ally.getSkills().update();
			}
		}
		return true;
	}
});
