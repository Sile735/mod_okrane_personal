// Battle Song effect (from scripts/skills/actives/ok_battle_song_skill.nut): +Resolve and +Initiative.
// Every song wears off evenly over 4 turns: its full bonus until the end of this character's turn, then 3/4, 1/2, 1/4,
// then gone. Up to two songs ring at once and their bonuses add up, each fading on its own. A song heard while two are
// already ringing replaces the weaker of them (by what is left of it), if the new song is stronger.
this.ok_battle_song_effect <- ::inherit("scripts/skills/skill", {
	m = {
		Songs = []		// { Resolve, Initiative (full bonus, as sung), TurnsLeft, Singer (colored name) }
	},
	function create()
	{
		this.m.ID = "effects.ok_battle_song";
		this.m.Name = "Battle Song";
		this.m.Description = "An ally's song still rings in this character's ears, steadying the nerves and quickening the step. It fades with every turn.";
		this.m.Icon = "skills/ok_battle_song_effect.png";	// the Battle Song art in a round effect frame
		this.m.Overlay = "ok_battle_song_effect";			// sprite in gfx/icons.png (brushes/effects.brush)
		this.m.Type = ::Const.SkillType.StatusEffect;
		this.m.IsActive = false;
		this.m.IsRemovedAfterBattle = true;
		this.m.IsSerialized = false;
		this.m.Songs = [];	// a fresh array, not the one shared by the class
	}

	function addSong( _singer, _resolve, _initiative )
	{
		local song = {
			Resolve = _resolve,
			Initiative = _initiative,
			TurnsLeft = ::modONB.BattleChanter.SongTurns,
			Singer = ::Const.UI.getColorizedEntityName(_singer)
		};
		if (this.m.Songs.len() < ::modONB.BattleChanter.MaxSongs)
		{
			this.m.Songs.push(song);
			return;
		}
		local weakest = 0;
		for (local i = 1; i < this.m.Songs.len(); i++)
		{
			if (this.getStrength(this.m.Songs[i]) < this.getStrength(this.m.Songs[weakest]))
				weakest = i;
		}
		if (this.getStrength(song) > this.getStrength(this.m.Songs[weakest]))
			this.m.Songs[weakest] = song;
	}

	function getStrength( _song )
	{
		return this.getCurrent(_song, _song.Resolve) + this.getCurrent(_song, _song.Initiative);
	}

	// What is left of one song's bonus
	function getCurrent( _song, _full )
	{
		return ::Math.round(_full * _song.TurnsLeft / ::modONB.BattleChanter.SongTurns.tofloat());
	}

	function getTotalResolve()
	{
		local ret = 0;
		foreach (song in this.m.Songs)
			ret += this.getCurrent(song, song.Resolve);
		return ret;
	}

	function getTotalInitiative()
	{
		local ret = 0;
		foreach (song in this.m.Songs)
			ret += this.getCurrent(song, song.Initiative);
		return ret;
	}

	function getName()
	{
		return this.m.Songs.len() > 1 ? this.m.Name + " (x" + this.m.Songs.len() + ")" : this.m.Name;
	}

	function getTooltip()
	{
		local ret = this.skill.getTooltip();
		local resolve = this.getTotalResolve();
		local initiative = this.getTotalInitiative();
		if (resolve != 0)
		{
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/bravery.png",
				text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeValue(resolve, {AddSign = true}) + " [Resolve|Concept.Bravery]")
			});
		}
		if (initiative != 0)
		{
			ret.push({
				id = 11,
				type = "text",
				icon = "ui/icons/initiative.png",
				text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeValue(initiative, {AddSign = true}) + " [Initiative|Concept.Initiative]")
			});
		}
		local id = 12;
		foreach (song in this.m.Songs)
		{
			local who = song.Singer != "" ? "Sung by " + song.Singer : "A song";
			ret.push({
				id = id++,
				type = "text",
				icon = "ui/icons/special.png",
				text = song.TurnsLeft > 1
					? who + ", fades by a quarter at the end of each turn: " + ::MSU.Text.colorPositive(song.TurnsLeft) + " turns left"
					: who + ", fades away at the end of this turn"
			});
		}
		return ret;
	}

	function onUpdate( _properties )
	{
		_properties.Bravery += this.getTotalResolve();
		_properties.Initiative += this.getTotalInitiative();
	}

	function onTurnEnd()
	{
		local left = [];
		foreach (song in this.m.Songs)
		{
			song.TurnsLeft--;
			if (song.TurnsLeft > 0)
				left.push(song);
		}
		this.m.Songs = left;
		if (this.m.Songs.len() == 0)
			this.removeSelf();
	}
});
