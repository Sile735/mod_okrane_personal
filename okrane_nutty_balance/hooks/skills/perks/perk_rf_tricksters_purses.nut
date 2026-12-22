// Trickster's Purses also gives Refill Bags (scripts/skills/actives/ok_refill_bags_skill.nut), next to Reforged's
// Throw Pocket Sand. The perk description is set in config/strings.nut.
::modONB.HooksMod.hook("scripts/skills/perks/perk_rf_tricksters_purses", function(q) {
	q.onAdded = @(__original) { function onAdded()
	{
		__original();
		if (!this.getContainer().hasSkill("actives.ok_refill_bags"))
			this.getContainer().add(::new("scripts/skills/actives/ok_refill_bags_skill"));
	}}.onAdded;

	q.onRemoved = @(__original) { function onRemoved()
	{
		this.getContainer().removeByID("actives.ok_refill_bags");
		__original();
	}}.onRemoved;
});
