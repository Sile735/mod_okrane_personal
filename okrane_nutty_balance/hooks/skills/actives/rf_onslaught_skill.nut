// Onslaught (Reforged) has no sound: give it a "Charge!" and battle cries, one at random per use.
// CC0 recordings from Freesound (sources in the workspace: sound_drafts/commands).
::modONB.HooksMod.hook("scripts/skills/actives/rf_onslaught_skill", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		this.m.SoundOnUse = [
			"sounds/ok_onslaught_01.wav",	// a crowd yelling "Charge!"
			"sounds/ok_onslaught_02.wav",	// war cry (Battle of Hastings re-enactment)
			"sounds/ok_onslaught_03.wav",	// war cry (Battle of Hastings re-enactment)
			"sounds/ok_onslaught_04.wav"	// "To War!", then the crowd's "Charge!"
		];
	}}.create;
});
