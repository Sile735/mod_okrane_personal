// The AI behavior that plays Drums of War also knows the Battle Chanter's version (used by Autopilot for bros).
::modONB.HooksMod.hook("scripts/ai/tactical/behaviors/ai_boost_stamina", function(q) {
	q.m.PossibleSkills.push("actives.ok_war_drums");
});
