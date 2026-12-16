"use strict";

// Initiative overlay: watches its key and draws the labels at the characters' shoulders.
// Values and positions come from Squirrel (okrane_nutty_balance/hooks/ui/initiative_overlay.nut).
var ONB_InitiativeOverlay = function( _onKeyChanged )
{
	this.mContainer = null;
	this.mLabels = {};		// id -> { div, value, key }
	this.mIsHeld = false;
	this.mOnKeyChanged = _onKeyChanged;
	this.mKeyDownListener = null;
	this.mKeyUpListener = null;
	this.mBlurListener = null;
};

ONB_InitiativeOverlay.ModID = 'mod_ONB';
ONB_InitiativeOverlay.KeybindID = 'ShowInitiative';
ONB_InitiativeOverlay.FontSize = 1.1;	// rem, before the zoom scale

ONB_InitiativeOverlay.prototype.create = function( _parentDiv )
{
	var self = this;
	this.mContainer = $('<div class="onb-initiative-overlay"/>');
	// First child, so that the top bar, turn order and other overlays are drawn over it
	_parentDiv.prepend(this.mContainer);

	this.mKeyDownListener = function( _event )
	{
		if (!self.mIsHeld && ONB_InitiativeOverlay.getKeybind() !== null && MSU.Keybinds.isKeybindPressed(ONB_InitiativeOverlay.ModID, ONB_InitiativeOverlay.KeybindID, _event))
			self.setHeld(true);
	};
	this.mKeyUpListener = function( _event )
	{
		if (self.mIsHeld && ONB_InitiativeOverlay.isKeyOfKeybind(_event))
			self.setHeld(false);
	};
	// Leaving the game window while holding the key: its release never arrives
	this.mBlurListener = function()
	{
		if (self.mIsHeld)
			self.setHeld(false);
	};
	document.addEventListener('keydown', this.mKeyDownListener);
	document.addEventListener('keyup', this.mKeyUpListener);
	window.addEventListener('blur', this.mBlurListener);
};

ONB_InitiativeOverlay.prototype.destroy = function()
{
	document.removeEventListener('keydown', this.mKeyDownListener);
	document.removeEventListener('keyup', this.mKeyUpListener);
	window.removeEventListener('blur', this.mBlurListener);
	this.mIsHeld = false;
	this.mLabels = {};
	this.mContainer.remove();
	this.mContainer = null;
};

ONB_InitiativeOverlay.prototype.setHeld = function( _isHeld )
{
	this.mIsHeld = _isHeld;
	// Reforged's hit chances sit at the same spot: they make room while the key is held (see the CSS)
	this.mContainer.parent().toggleClass('onb-initiative-held', _isHeld);
	this.mOnKeyChanged(_isHeld);
};

ONB_InitiativeOverlay.getKeybind = function()
{
	var keybinds = MSU.Keybinds.KeybindsByMod[ONB_InitiativeOverlay.ModID];
	if (keybinds === undefined || !(ONB_InitiativeOverlay.KeybindID in keybinds))
		return null;
	return keybinds[ONB_InitiativeOverlay.KeybindID];
};

// Releasing any key of the combination ends the hold
ONB_InitiativeOverlay.isKeyOfKeybind = function( _event )
{
	var key = MSU.Key.KeyMapJS[_event.keyCode];
	var keybind = ONB_InitiativeOverlay.getKeybind();
	if (key === undefined || keybind === null)
		return true;

	var combinations = keybind.getRawKeyCombinations();
	for (var i = 0; i < combinations.length; i++)
	{
		if (combinations[i].split('+').indexOf(key) !== -1)
			return true;
	}
	return false;
};

ONB_InitiativeOverlay.prototype.createLabel = function( _id )
{
	// The outer div has no size and sits on the anchor; the inner one extends to one side of it (see the CSS)
	var div = $('<div class="onb-initiative-anchor"/>');
	var label = $('<div class="onb-initiative-label"/>');
	var value = $('<span class="onb-initiative-value"/>');
	label.append($('<img class="onb-initiative-icon"/>').attr('src', Path.GFX + 'ui/icons/initiative.png'));
	label.append($('<div class="onb-initiative-number"/>').append(value).append($('<div class="onb-initiative-underline"/>')));
	label.append($('<div class="onb-initiative-arrow"><div class="onb-initiative-arrow-fill"></div></div>'));
	div.append(label);
	this.mContainer.append(div);
	this.mLabels[_id] = { div: div, value: value, key: null };
	return this.mLabels[_id];
};

// _labels: array of { id, x, y, isLeft, scale, value, isWaiting, isTurnOver, order }; labels not in it are removed
ONB_InitiativeOverlay.prototype.setLabels = function( _labels )
{
	if (this.mContainer === null)
		return;

	var centerX = this.mContainer.width() / 2;
	var centerY = this.mContainer.height() / 2;
	var keep = {};
	for (var i = 0; i < _labels.length; i++)
	{
		var data = _labels[i];
		keep[data.id] = true;
		var label = this.mLabels[data.id];
		if (label === undefined)
			label = this.createLabel(data.id);

		var key = data.value + '|' + data.isWaiting + '|' + data.isTurnOver + '|' + data.order + '|' + data.isLeft;
		if (label.key !== key)
		{
			label.key = key;
			label.value.text(data.value);
			label.div.toggleClass('onb-left', data.isLeft === true);
			label.div.toggleClass('onb-waiting', data.isWaiting === true);
			label.div.toggleClass('onb-turn-over', data.isTurnOver === true);
			label.div.toggleClass('onb-first', data.order > 0);
			label.div.toggleClass('onb-last', data.order < 0);
		}
		label.div.css({
			left: (centerX + data.x) + 'px',
			top: (centerY + data.y) + 'px',
			'font-size': (ONB_InitiativeOverlay.FontSize * data.scale) + 'rem'
		});
	}

	var self = this;
	Object.keys(this.mLabels).forEach(function( _id )
	{
		if (!(_id in keep))
		{
			self.mLabels[_id].div.remove();
			delete self.mLabels[_id];
		}
	});
};

(function()
{
	var createDIV = TacticalScreen.prototype.createDIV;
	TacticalScreen.prototype.createDIV = function( _parentDiv )
	{
		createDIV.call(this, _parentDiv);
		var self = this;
		this.mONB_InitiativeOverlay = new ONB_InitiativeOverlay(function( _isHeld )
		{
			if (self.mSQHandle !== null)
				SQ.call(self.mSQHandle, 'ONB_onInitiativeKeyChanged', _isHeld);
		});
		this.mONB_InitiativeOverlay.create(this.mContainer);
	};

	var destroyDIV = TacticalScreen.prototype.destroyDIV;
	TacticalScreen.prototype.destroyDIV = function()
	{
		this.mONB_InitiativeOverlay.destroy();
		this.mONB_InitiativeOverlay = null;
		destroyDIV.call(this);
	};

	TacticalScreen.prototype.ONB_setInitiativeLabels = function( _labels )
	{
		if (this.mONB_InitiativeOverlay)
			this.mONB_InitiativeOverlay.setLabels(_labels);
	};
})();
