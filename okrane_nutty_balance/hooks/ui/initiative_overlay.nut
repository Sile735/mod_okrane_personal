// Initiative overlay: while its key is held (default Control), every visible character shows its current Initiative
// at the shoulder: allies on the left, enemies on the right, clear of the health bars and status icons above it. The number is the one the turn order is sorted by (actor.getTurnOrderInitiative): fatigue, injuries,
// effects and the penalty for having waited are all in it. As the order is only sorted when a round starts, it tells
// who goes first in the next round.
// The key is watched in JS (ui/mods/mod_okrane_personal/initiative_overlay.js), which also draws the labels. Like
// Reforged's hit chance overlay, the labels are driven by orientation_overlay.update(), which runs every frame.

::modONB.InitiativeOverlay <- {
	KeybindID = "ShowInitiative",

	RefreshInterval = 0.1,	// seconds between two looks at everyone's Initiative; positions follow the camera every frame

	// Effects that make a character act first or last whatever its Initiative do so with huge bonuses (Adrenaline +2000,
	// fleeing -1000). From this size on they are shown as an arrow instead of being added to the number.
	ForcedOrderThreshold = 500,

	// Where the label sits, in world units at zoom 1. The game draws the health bars from 82 above the tile center.
	ShoulderOffsetY = 48.0,		// tile center up to the shoulders
	ShoulderOffsetX = 23.0,		// middle of the body out to the label
	LevelOffset = 40.0,			// drop per tile level above the camera level (the unit is a portrait marker there)
	MarkerRadius = 24.0,		// screen px, with a small gap

	MinScale = 0.55,			// labels shrink with the map when zooming out, down to this
	MaxScale = 1.0,
	ReferenceUIScale = 1.7,		// label sizes are in rem, which follow the UI scale; this cancels it

	IsHeld = false,
	IsShown = false,
	LastRefresh = -1.0,
	LastCameraKey = null,
	Entries = [],				// what is shown: { Actor, value, isWaiting, isTurnOver, order }

	function reset()
	{
		this.IsHeld = false;
		this.IsShown = false;
		this.LastRefresh = -1.0;
		this.LastCameraKey = null;
		this.Entries = [];
	}

	function callJS( _function, _data )
	{
		::Tactical.State.m.TacticalScreen.m.JSHandle.asyncCall(_function, _data);
	}

	function canShow()
	{
		local state = ::Tactical.State;
		return this.IsHeld && !state.isBattleEnded() && !state.isInCharacterScreen() && !state.isInLoadingScreen();
	}

	function isVisible( _actor )
	{
		return _actor.isAlive() && !_actor.isDying() && _actor.isPlacedOnMap() && !_actor.isHiddenToPlayer();
	}

	// Whether the character has no turn left this round. Same check as "Turn done" in the vanilla tooltip: whoever still
	// has a turn, also after waiting, is in the turn sequence. Those who never take turns are not counted.
	function isTurnOver( _actor )
	{
		return _actor.m.IsActingEachTurn && ::Tactical.TurnSequenceBar.getTurnsUntilActive(_actor.getID()) == null;
	}

	// { value, isWaiting, isTurnOver, order }: isWaiting is true for everyone who has waited this round, also with
	// Relentless, which takes away the penalty; order is 1 for "acts first", -1 for "acts last", otherwise 0
	function getInitiativeData( _actor )
	{
		local p = _actor.getCurrentProperties();
		local ret = {
			value = _actor.getTurnOrderInitiative(),
			isWaiting = _actor.isWaitActionSpent(),
			isTurnOver = this.isTurnOver(_actor),
			order = 0
		};
		if (::Math.abs(p.InitiativeForTurnOrderAdditional) >= this.ForcedOrderThreshold)
		{
			ret.order = p.InitiativeForTurnOrderAdditional > 0 ? 1 : -1;
			// The same sum as getTurnOrderInitiative, without the huge bonus
			local value = _actor.getInitiative() * p.InitiativeForTurnOrderMult;
			if (_actor.isWaitActionSpent())
				value = value * (value >= 0 ? p.InitiativeAfterWaitMult : 1.0 / p.InitiativeAfterWaitMult);
			ret.value = ::Math.floor(value);
		}
		return ret;
	}

	function refreshEntries()
	{
		this.Entries = [];
		foreach (actor in ::Tactical.Entities.getAllInstancesAsArray())
		{
			if (!this.isVisible(actor))
				continue;
			local entry = this.getInitiativeData(actor);
			entry.Actor <- actor.weakref();
			this.Entries.push(entry);
		}
	}

	function getCamera()
	{
		local camera = ::Tactical.getCamera();
		local pos = camera.getPos();
		return {
			X = pos.X,
			Y = pos.Y,
			Zoom = camera.Zoom,
			Level = camera.Level,
			UIScale = ::Settings.getVideoMode().UIScale
		};
	}

	// x/y: the middle of the label's inner edge, in CSS px from the screen center. The label extends away from the body.
	function getLabel( _entry, _camera )
	{
		local tile = _entry.Actor.getTile();
		local f = 1.0 / (_camera.Zoom * _camera.UIScale);
		local isLeft = _entry.Actor.isAlliedWithPlayer();
		local x = (tile.Pos.X - _camera.X) * f;
		local y, offsetX;
		if (tile.Level > _camera.Level)
		{
			y = (_camera.Y - tile.Pos.Y + (tile.Level - _camera.Level) * this.LevelOffset) * f;
			offsetX = this.MarkerRadius / _camera.UIScale;
		}
		else
		{
			y = (_camera.Y - tile.Pos.Y - this.ShoulderOffsetY) * f;
			offsetX = this.ShoulderOffsetX * f;
		}
		return {
			id = _entry.Actor.getID(),
			x = isLeft ? x - offsetX : x + offsetX,
			y = y,
			isLeft = isLeft,
			scale = ::Math.maxf(this.MinScale, ::Math.minf(this.MaxScale, 1.0 / _camera.Zoom)) * this.ReferenceUIScale / _camera.UIScale,
			value = _entry.value,
			isWaiting = _entry.isWaiting,
			isTurnOver = _entry.isTurnOver,
			order = _entry.order
		};
	}

	function hide()
	{
		if (!this.IsShown)
			return;
		this.IsShown = false;
		this.LastCameraKey = null;
		this.Entries = [];
		this.callJS("ONB_setInitiativeLabels", []);
	}

	// Every frame during a battle
	function onFrame()
	{
		if (!this.canShow())
		{
			this.hide();
			return;
		}

		local now = ::Time.getRealTimeF();
		local isRefresh = !this.IsShown || now - this.LastRefresh >= this.RefreshInterval || now < this.LastRefresh;
		if (isRefresh)
		{
			this.LastRefresh = now;
			this.refreshEntries();
		}

		local camera = this.getCamera();
		local key = format("%f,%f,%f,%i", camera.X, camera.Y, camera.Zoom, camera.Level);
		if (!isRefresh && key == this.LastCameraKey)
			return;
		this.LastCameraKey = key;
		this.IsShown = true;

		// A character on the move has no label until it arrives: its tile is not where it is drawn
		local navigator = ::Tactical.getNavigator();
		local labels = [];
		foreach (entry in this.Entries)
		{
			if (!::MSU.isNull(entry.Actor) && this.isVisible(entry.Actor) && !navigator.isTravelling(entry.Actor))
				labels.push(this.getLabel(entry, camera));
		}
		this.callJS("ONB_setInitiativeLabels", labels);
	}
};

::modONB.Mod.Keybinds.addJSKeybind(::modONB.InitiativeOverlay.KeybindID, "ctrl", "Show Initiative", "Hold in battle to see everyone\'s current Initiative beside their heads, with fatigue and the penalty for waiting included. Underlined: their turn is over this round.");

::Hooks.registerJS("ui/mods/mod_okrane_personal/initiative_overlay.js");
::Hooks.registerCSS("ui/mods/mod_okrane_personal/initiative_overlay.css");

::modONB.HooksMod.hook("scripts/ui/screens/tactical/modules/orientation_overlay/orientation_overlay", function(q) {
	q.create = @(__original) function()
	{
		__original();
		::modONB.InitiativeOverlay.reset();
	}

	q.update = @(__original) function()
	{
		__original();
		::modONB.InitiativeOverlay.onFrame();
	}
});

::modONB.HooksMod.hook("scripts/ui/screens/tactical/tactical_screen", function(q) {
	// Called from JS when the key is pressed and released
	q.ONB_onInitiativeKeyChanged <- function( _isHeld )
	{
		::modONB.InitiativeOverlay.IsHeld = _isHeld;
	}
});
