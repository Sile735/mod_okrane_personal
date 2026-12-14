// Lute: a Battle Chanter holding it also gets Battle Song (okrane_nutty_balance/hooks/config/battle_chanter.nut).
// Reforged's own Lute skills (Bash, Knock Out) are kept.
::modONB.HooksMod.hook("scripts/items/weapons/lute", function(q) {
	q.onEquip = @(__original) { function onEquip()
	{
		__original();
		local actor = this.getContainer().getActor();
		::modONB.BattleChanter.sync(actor, ::modONB.BattleChanter.hasPerk(actor));
	}}.onEquip;
});
