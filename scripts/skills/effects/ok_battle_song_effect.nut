// Battle Song effect (from scripts/skills/actives/ok_battle_song_skill.nut): +Resolve and +Initiative, wearing off
// evenly over 4 turns: the full bonus until the end of this character's turn, then 3/4, 1/2, 1/4, then gone.
this.ok_battle_song_effect <- ::inherit("scripts/skills/skill", {
	m = {
		Resolve = 0,		// full bonus, as sung
		Initiative = 0,
		TurnsLeft = 4,
		Singer = ""			// colored name of who sang it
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
		this.m.TurnsLeft = ::modONB.BattleChanter.SongTurns;
	}

	// A new song: the stronger of the two bonuses is kept and the turns start over
	function setSong( _singer, _resolve, _initiative )
	{
		if (_resolve > this.m.Resolve)
			this.m.Resolve = _resolve;
		if (_initiative > this.m.Initiative)
			this.m.Initiative = _initiative;
		this.m.TurnsLeft = ::modONB.BattleChanter.SongTurns;
		this.m.Singer = ::Const.UI.getColorizedEntityName(_singer);
	}

	function getCurrent( _full )
	{
		return ::Math.round(_full * this.m.TurnsLeft / ::modONB.BattleChanter.SongTurns.tofloat());
	}

	function getTooltip()
	{
		local ret = this.skill.getTooltip();
		local resolve = this.getCurrent(this.m.Resolve);
		local initiative = this.getCurrent(this.m.Initiative);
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
		ret.push({
			id = 12,
			type = "text",
			icon = "ui/icons/special.png",
			text = this.m.TurnsLeft > 1
				? "Fades by a quarter at the end of each turn: " + ::MSU.Text.colorPositive(this.m.TurnsLeft) + " turns left"
				: "Fades away at the end of this turn"
		});
		if (this.m.Singer != "")
		{
			ret.push({
				id = 13,
				type = "text",
				icon = "ui/icons/special.png",
				text = "Sung by " + this.m.Singer
			});
		}
		return ret;
	}

	function onUpdate( _properties )
	{
		_properties.Bravery += this.getCurrent(this.m.Resolve);
		_properties.Initiative += this.getCurrent(this.m.Initiative);
	}

	function onTurnEnd()
	{
		this.m.TurnsLeft--;
		if (this.m.TurnsLeft <= 0)
			this.removeSelf();
	}
});
