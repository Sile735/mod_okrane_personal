// War Drum: now dropped by barbarian drummers. In the company's hands only a Battle Chanter can play it, with a
// Drums of War that reaches allies within 6 tiles (scripts/skills/actives/ok_war_drums_skill.nut). Barbarian
// drummers keep the vanilla skill.
::modONB.HooksMod.hook("scripts/items/weapons/barbarians/drum_item", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		this.m.Name = "War Drum";
		this.m.Description = "A heavy northern war drum of stretched hide and lashed wood. Its booming beat drives tired warriors on, if someone knows how to play it.";
		this.m.Categories = "Musical Instrument, Two-Handed";
		this.m.IsDroppedAsLoot = true;	// Vanilla: false
		this.m.Value = 300;				// Vanilla: 0
		// Vanilla: 0 / 0, which the game divides by for the price and the condition shown. 1 / 1 shows no durability
		// bar, never wears down and always counts as fit to drop.
		this.m.Condition = 1.0;
		this.m.ConditionMax = 1.0;
	}}.create;

	q.onEquip = @(__original) { function onEquip()
	{
		local actor = this.getContainer().getActor();
		if (!::MSU.isKindOf(actor, "player"))
			return __original();

		this.weapon.onEquip();	// no vanilla Drums of War for the company: the Battle Chanter version instead
		::modONB.BattleChanter.sync(actor, ::modONB.BattleChanter.hasPerk(actor));
	}}.onEquip;

	q.getTooltip = @(__original) { function getTooltip()
	{
		local ret = __original();
		ret.push({
			id = 20,
			type = "text",
			icon = "ui/icons/special.png",
			text = ::Reforged.Mod.Tooltips.parseString("Only a character with [Battle Chanter|Perk+perk_ok_battle_chanter] can play it: [$ $|Skill+ok_war_drums_skill]")
		});
		return ret;
	}}.getTooltip;
});
