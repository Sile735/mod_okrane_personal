// Battle Chanter: a held Lute or War Drum gets its skill (see okrane_nutty_balance/hooks/config/battle_chanter.nut).
// The Lute given when the perk is picked comes from the player.unlockPerk hook, so loading a save never adds another.
this.perk_ok_battle_chanter <- ::inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "perk.ok_battle_chanter";
		this.m.Name = ::Const.Strings.PerkName.OK_BattleChanter;
		this.m.Description = ::Const.Strings.PerkDescription.OK_BattleChanter;
		this.m.Icon = "ui/perks/ok_battle_chanter.png";
		this.m.Type = ::Const.SkillType.Perk;
		this.m.Order = ::Const.SkillOrder.Perk;
	}

	// Picked while already holding an instrument
	function onAdded()
	{
		::modONB.BattleChanter.sync(this.getContainer().getActor(), true);
	}

	// Respec: the held instrument loses its skill
	function onRemoved()
	{
		::modONB.BattleChanter.sync(this.getContainer().getActor(), false);
	}
});
