// Battle Chanter (new Tactician perk, tier 2): name, description, registration, and the helper that gives the Lute and
// the War Drum their skills while a Battle Chanter holds them.
//   Lute     -> Battle Song (scripts/skills/actives/ok_battle_song_skill.nut)
//   War Drum -> Drums of War, 6 tiles (scripts/skills/actives/ok_war_drums_skill.nut)
// The skills are added to the item, so the game takes them away when the item is unequipped.

::modONB.BattleChanter <- {
	PerkID = "perk.ok_battle_chanter",
	SongTurns = 4,		// Battle Song wears off evenly over this many turns
	MaxSongs = 2,		// how many Battle Songs can ring on one character at once (their bonuses add up)
	InstrumentSkills = {	// item ID -> [skill ID, script]
		"weapon.lute": ["actives.ok_battle_song", "scripts/skills/actives/ok_battle_song_skill"],
		"weapon.barbarian_drum": ["actives.ok_war_drums", "scripts/skills/actives/ok_war_drums_skill"]
	},

	// Adds or removes the instrument skill of the actor's main hand item. _hasPerk: whether the actor counts as a
	// Battle Chanter (passed in, because while the perk is being removed it is still in the container).
	function sync( _actor, _hasPerk )
	{
		if (_actor == null || ::MSU.isNull(_actor))
			return;
		local item = _actor.getMainhandItem();
		if (item == null || !(item.getID() in this.InstrumentSkills))
			return;
		local def = this.InstrumentSkills[item.getID()];
		local existing = _actor.getSkills().getSkillByID(def[0]);
		if (_hasPerk && existing == null)
		{
			item.addSkill(::new(def[1]));
		}
		else if (!_hasPerk && existing != null)
		{
			item.removeSkill(existing);
		}
	}

	function hasPerk( _actor )
	{
		return _actor != null && !::MSU.isNull(_actor) && _actor.getSkills().hasSkill(this.PerkID);
	}
};

::MSU.Table.merge(::Const.Strings.PerkName, {
	OK_BattleChanter = "Battle Chanter"
});

::MSU.Table.merge(::Const.Strings.PerkDescription, {
	OK_BattleChanter = ::UPD.getDescription({
		Fluff = "A steady voice and a steady beat hold a line together when steel alone would not.",
		Effects = [
			{
				Type = ::UPD.EffectType.OneTimeEffect,
				Description = [
					"A [Lute|Item+lute] is added to the company's inventory when you pick this perk"
				]
			},
			{
				Type = ::UPD.EffectType.Active,
				Description = [
					"Holding a Lute unlocks the [$ $|Skill+ok_battle_song_skill] skill",
					"Holding a War Drum, taken from barbarian drummers, unlocks the [$ $|Skill+ok_war_drums_skill] skill"
				]
			}
		]
	})
});

::DynamicPerks.Perks.addPerks([
	{
		ID = "perk.ok_battle_chanter",
		Script = "scripts/skills/perks/perk_ok_battle_chanter",
		Name = ::Const.Strings.PerkName.OK_BattleChanter,
		Tooltip = ::Const.Strings.PerkDescription.OK_BattleChanter,
		Icon = "ui/perks/ok_battle_chanter.png",			// the vanilla Lute art in a perk ring, with music notes
		IconDisabled = "ui/perks/ok_battle_chanter_sw.png"
	}
]);
