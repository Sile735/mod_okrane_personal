// Medic's Bandage: the Bandage skill of the Medic perk (scripts/skills/perks/perk_rf_medic.nut).
// It has its own ID, so a character with the perk who also carries bandages has both skills and chooses which one to use:
// the bandages are consumed, the Medic's skill is not. The reworked Bandage rules (okrane_nutty_balance/hooks/skills/actives/bandage_ally_skill.nut)
// apply to both. The Medic's skill can be used once per turn; afterwards it is greyed out until the next turn.
this.rf_medic_bandage_skill <- ::inherit("scripts/skills/actives/bandage_ally_skill", {
	m = {
		IsUsedThisTurn = false
	},
	function create()
	{
		this.bandage_ally_skill.create();
		this.m.ID = "actives.rf_medic_bandage";
		this.m.Name = "Medic's Bandage";
	}

	function getTooltip()
	{
		local ret = this.bandage_ally_skill.getTooltip();
		ret.push({
			id = 11,
			type = "text",
			icon = "ui/icons/special.png",
			text = "Can be used once per turn and uses up no bandages"
		});
		if (this.m.IsUsedThisTurn)
		{
			ret.push({
				id = 12,
				type = "text",
				icon = "ui/tooltips/warning.png",
				text = ::MSU.Text.colorNegative("Already used this turn")
			});
		}
		return ret;
	}

	function isUsable()
	{
		return !this.m.IsUsedThisTurn && this.bandage_ally_skill.isUsable();
	}

	// The Herbalist bonus of Background Bonuses (0 Action Points, range 2) is written for the bandage skill's ID;
	// it is given to this skill too, as it was before the skill had its own ID
	function onAfterUpdate( _properties )
	{
		this.bandage_ally_skill.onAfterUpdate(_properties);
		if (::Hooks.hasMod("backgroundBonuses") && this.getContainer().hasSkill("background.hackflows_herbalist"))
		{
			this.m.ActionPointCost = 0;
			this.m.MaxRange = 2;
		}
	}

	function onUse( _user, _targetTile )
	{
		local ret = this.bandage_ally_skill.onUse(_user, _targetTile);
		this.m.IsUsedThisTurn = true;
		return ret;
	}

	function onTurnStart()
	{
		this.bandage_ally_skill.onTurnStart();
		this.m.IsUsedThisTurn = false;
	}

	function onCombatStarted()
	{
		this.bandage_ally_skill.onCombatStarted();
		this.m.IsUsedThisTurn = false;
	}

	function onCombatFinished()
	{
		this.bandage_ally_skill.onCombatFinished();
		this.m.IsUsedThisTurn = false;
	}
});
