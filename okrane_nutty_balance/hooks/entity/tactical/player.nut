// Battle Chanter: picking the perk adds a Lute to the company's inventory (once per character, also after a respec).
// Done here, not in the perk's onAdded, because onAdded also runs when a save is loaded.
::modONB.HooksMod.hook("scripts/entity/tactical/player", function(q) {
	q.unlockPerk = @(__original) { function unlockPerk( _id )
	{
		local isNew = _id == "perk.ok_battle_chanter" && !this.hasPerk(_id);
		local ret = __original(_id);
		if (isNew && ret && this.hasPerk(_id) && !this.getFlags().has("ONB_BattleChanterLute") && !::Tactical.isActive())
		{
			this.getFlags().set("ONB_BattleChanterLute", true);
			::World.Assets.getStash().makeEmptySlots(1);
			::World.Assets.getStash().add(::new("scripts/items/weapons/lute"));
		}
		return ret;
	}}.unlockPerk;
});
