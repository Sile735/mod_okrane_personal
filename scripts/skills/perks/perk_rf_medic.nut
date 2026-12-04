// Medic: grants the Medic's Bandage skill (scripts/skills/actives/rf_medic_bandage_skill.nut) and the Medic effect
// (faster injury healing and hitpoint regeneration, see scripts/skills/effects/medic_effect.nut and okrane_nutty_balance/hooks/injury.nut).
// The Medic's Bandage has its own ID, so carried bandages stay a separate skill and using them never takes the perk's skill away.
this.perk_rf_medic <- ::inherit("scripts/skills/skill", {
	m = {},
	function create()
	{
		this.m.ID = "perk.rf_medic";
		this.m.Name = ::Const.Strings.PerkName.RF_Medic;
		this.m.Description = ::Const.Strings.PerkDescription.RF_Medic;
		this.m.Icon = "ui/perks/perk_55.png";
		this.m.Type = ::Const.SkillType.Perk;
		this.m.Order = ::Const.SkillOrder.Perk;
	}

	function onAdded()
	{
		local skills = this.getContainer();
		if (!skills.hasSkill("actives.rf_medic_bandage"))
			skills.add(::new("scripts/skills/actives/rf_medic_bandage_skill"));
		if (!skills.hasSkill("effects.rf_medic"))
			skills.add(::new("scripts/skills/effects/medic_effect"));
	}

	// Clean up on respec
	function onRemoved()
	{
		this.getContainer().removeByID("actives.rf_medic_bandage");
		this.getContainer().removeByID("effects.rf_medic");
	}
});
