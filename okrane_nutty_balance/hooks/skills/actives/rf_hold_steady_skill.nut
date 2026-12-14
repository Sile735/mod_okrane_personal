// Hold Steady (Reforged) has no sound: give it military drums and a sergeant's "Ten-hut!", one at random per use.
// CC0 recordings from Freesound (sources in the workspace: sound_drafts/commands).
::modONB.HooksMod.hook("scripts/skills/actives/rf_hold_steady_skill", function(q) {
	q.create = @(__original) { function create()
	{
		__original();
		this.m.SoundOnUse = [
			"sounds/ok_hold_steady_01.wav",	// snare rolls
			"sounds/ok_hold_steady_02.wav",	// marching snare
			"sounds/ok_hold_steady_03.wav",	// marching cadence
			"sounds/ok_hold_steady_04.wav"	// snare roll, then "Ten-hut!"
		];
	}}.create;
});
