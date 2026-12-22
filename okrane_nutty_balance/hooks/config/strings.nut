// Reworked perk descriptions (UPD format).
// ID = perk ID, Key = key in ::Const.Strings.PerkDescription, Description = UPD description.
local tooltip_map = {
	"quick_hands" : {
		ID = "perk.quick_hands",
		Key = "QuickHands",
		Description = ::UPD.getDescription({
			Fluff = "Fastest hands in the West.",
			Effects = [{
				Type = ::UPD.EffectType.Passive,
				Description = [
					"Swapping any item in battle becomes a free action with no [Action Point|Concept.ActionPoints] cost once every [turn.|Concept.Turn]",					
				]
			}]
		})
	}, 
	"nine_lives" : {
		ID = "perk.nine_lives",
		Key = "NineLives",
		Description = ::UPD.getDescription({
			Fluff = "Curiosity may have killed the cat but it sure took awhile.",
			Effects = [{
				Type = ::UPD.EffectType.Passive,
				Description = [
					"Once per battle, upon receiving a killing blow, survive instead with a few [Hitpoints|Concept.Hitpoints] left and have all damage over time effects (e.g. [bleeding|Skill+bleeding_effect], [poisoned|Skill+spider_poison_effect]) cured.",
					"Upon triggering, gain [Heightened Reflexes|Skill+nine_lives_effect] until the start of your next [turn.|Concept.Turn]",
					"Permanently gain " + ::MSU.Text.colorPositive("10") + " [Hitpoints|Concept.Hitpoints]"
				]
			}]
		})
	},
	"tricksters_purses" : {
		ID = "perk.rf_tricksters_purses",
		Key = "RF_TrickstersPurses",
		Description = ::UPD.getDescription({
			Fluff = "My bags contain goodies of all sorts...",
			Effects = [
				{
					Type = ::UPD.EffectType.Passive,
					Description = [
						"Unlock two extra [bag slots|Concept.BagSlots]."
					]
				},
				{
					Type = ::UPD.EffectType.Active,
					Description = [
						"Unlocks the [$ $|Skill+rf_pocket_sand_skill] skill which allows you to store sand in your empty [bag slots|Concept.BagSlots] to distract nearby enemies with.",
						"Unlocks the [$ $|Skill+ok_refill_bags_skill] skill which refills all your empty [bag slots|Concept.BagSlots] with sand or dirt from the ground. Cannot be used while an enemy is adjacent."
					]
				}
			]
		})
	},
	"bags_and_belts" : {
		ID = "perk.bags_and_belts",
		Key = "BagsAndBelts",
		Description = ::UPD.getDescription({
			Fluff = "Preparedness is the key to victory.",
			Effects = [{
				Type = ::UPD.EffectType.Passive,
				Description = [
					"Unlock two extra [bag slots.|Concept.BagSlots]",
					"Items placed in [bags|Concept.BagSlots] no longer apply a penalty to [Maximum Fatigue,|Concept.MaximumFatigue]"
				]
			}]
		})
	},
	"surv_inst" : {
		ID = "perk.rf_survival_instinct",
		Key = "RF_SurvivalInstinct",
		Description = ::UPD.getDescription({
			Fluff = "Your will to live is strong!",
			Effects = [{
				Type = ::UPD.EffectType.Passive,
				Description = [
					"Whenever you are attacked, gain a stacking bonus to [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] of " + ::MSU.Text.colorPositive("+2") + " on a miss and " + ::MSU.Text.colorPositive("+5") + " on a hit. This can stack up to " + ::MSU.Text.colorPositive("5") + " times for misses and up to " + ::MSU.Text.colorPositive("2") + " times for hits.",
					"At the start of every [turn|Concept.Turn] the bonus is reset except the bonus gained from getting hit which is retained for the remainder of the combat.", 
					"Permanently gain " + ::MSU.Text.colorPositive("5") + " [Hitpoints|Concept.Hitpoints]"
				]
			}]
		})
	},
	"hold_out" : {
		ID = "perk.hold_out",
		Key = "HoldOut",	// Current name is 'Resilient'
		Description = ::UPD.getDescription({
			Fluff = "Keep it together!",
	 		Effects = [{
 				Type = ::UPD.EffectType.Passive,
 				Description = [
					"Any negative [status effect|Concept.StatusEffect] with a finite duration (e.g. [$ $|Skill+disarmed_effect], [$ $|Skill+charmed_effect]) has its duration reduced to " + ::MSU.Text.colorPositive(1) + " [turn|Concept.Turn].",
					"[Status effects|Concept.StatusEffect] that have their effects grow weaker over several [turns|Concept.Turn] (e.g. [$ $|Skill+goblin_poison_effect]) are at their weakest state from the start.",
					"The effects of [$ $|Skill+bleeding_effect] are " + ::MSU.Text.colorPositive("halved") + ".",
					"Gain Immunity to [netted,|Skill+net_effect], [webbed,|Skill+web_effect] or [rooted.|Skill+rooted_effect]", 					
					"Permanently gain " + ::MSU.Text.colorPositive("5") + " [Hitpoints|Concept.Hitpoints]"
				]
 			}]
	 	})
	},
	"supporter" : {
		ID = "perk.rf_supporter",
		Key = "RF_Supporter",
		Description = ::UPD.getDescription({
			Fluff = "I\'ve got your back!",
			Effects = [			
				{
					Type = ::UPD.EffectType.Active,
					Description = [
						"Gain the [$ $|Skill+rf_encourage_skill] skill which allows you to increase the [morale|Concept.Morale] of an ally and grant them extra [Action Point|Concept.ActionPoints]"
					]
				}
			]
		})
	},
	"sweeping_strikes" : {
		ID = "perk.rf_sweeping_strikes",
		Key = "RF_SweepingStrikes",
		Description = ::UPD.getDescription({
			Fluff = "Like wheat before a scythe! Keep your enemies at bay with the sweeping swings of your weapon.",
			Requirement = "Melee [AOE|Concept.AOE] attack",
			Effects = [{
				Type = ::UPD.EffectType.Passive,
				Description = [
					"Melee [AOE|Concept.AOE] attacks gain " + ::MSU.Text.colorPositive("+10%") + " chance to hit and deal " + ::MSU.Text.colorPositive("10%") + " increased damage.",
					"AOE attacks, hit or miss, increase your [Reach|Concept.Reach] by " + ::MSU.Text.colorPositive("+3") + ". Additionally, the targeted enemies\' [Reach|Concept.Reach] is reduced by " + ::MSU.Text.colorPositive("-3") + " for their attacks against you.",
					"The [Reach|Concept.Reach] [effect|Concept.StatusEffect] does not stack and lasts until the start of your next [turn|Concept.Turn]."
				]
			}]
		})
	},
	"death_dealer" : {
		ID = "perk.rf_death_dealer",
		Key = "RF_DeathDealer",
		Description = ::UPD.getDescription({
			Fluff = "Every step of the charge adds weight to the blow.",
			Requirement = "Melee or Throwing Attack",
			Effects = [{
				Type = ::UPD.EffectType.Passive,
				Description = [
					"If you moved this turn, your next attack deals " + ::MSU.Text.colorPositive("+10%") + " damage, plus " + ::MSU.Text.colorPositive("+5%") + " for every tile moved after the first.",
					"Any movement counts, including dashes like [$ $|Skill+lunge_skill], [$ $|Skill+footwork] and swapping places.",
					"The bonus is spent by your next attack, or lost upon [waiting|Concept.Wait] or ending your [turn|Concept.Turn], or swapping your weapon except to or from a throwing weapon."
				]
			}]
		})
	},
	"lone_wolf" : {
		ID = "perk.lone_wolf",
		Key = "LoneWolf",
		Description = ::UPD.getDescription({
			Fluff = "I work best alone.",
			Effects = [{
				Type = ::UPD.EffectType.Passive,
				Description = [
					"When no members of your faction are adjacent to you, gain a " + ::MSU.Text.colorPositive("15%") + " bonus to [Melee Skill|Concept.MeleeSkill], [Ranged Skill|Concept.RangeSkill], [Melee Defense|Concept.MeleeDefense], [Ranged Defense|Concept.RangeDefense], and [Resolve|Concept.Bravery]."
				]
			}]
		})
	}


};

// Applied when the first world is initialized, i.e. after Reforged has set up and parsed its own
// descriptions (this mod loads after Reforged), so these replace Reforged's texts.
::modONB.FirstWorldInit.push(function() {
	foreach (entry in tooltip_map)
	{
		::UPD.setDescription(entry.ID, entry.Key, ::Reforged.Mod.Tooltips.parseString(entry.Description));
	}
});
