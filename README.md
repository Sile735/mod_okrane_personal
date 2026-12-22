# Okrane's Nutty Balance

A personal balance mod for **Battle Brothers** with the **[Reforged](https://github.com/Battle-Modders/mod-reforged)** mod.
It makes characters a bit sturdier, smooths out a few annoying perks, adds the **Medic** and **Battle Chanter** perks and reworks the **Supporter** perk.

---

## Characters

- **Hitpoints on level-up:** 3–5 instead of 2–4

## Initiative Overlay

Hold **Control** in battle to see everyone's current Initiative beside their heads, your side on the left and enemies on the right. It is the number the turn order is sorted by, with fatigue, injuries, effects and the penalty for waiting included, so it shows who acts first next round.

- **Orange**: has waited this round, the penalty is in the number (Relentless has none)
- **Underlined**: their turn is over this round
- **Green or red arrow**: acts first (e.g. Adrenaline) or last (e.g. fleeing) whatever the number
- The key can be changed in the mod's Keybinds settings

## New Perk: Medic

*Trained perk group, tier 1*
- Grants **Medic's Bandage**: the reworked Bandage (see below) that uses up no bandages, **once per turn** (greyed out until your next turn). Carried bandages stay a separate skill, so you choose which one to use
- Heals **15 Hitpoints after every battle**
- Regenerates **5 Hitpoints at the start of each turn**
- Injuries heal **1 day faster**

## New Perk: Battle Chanter

*Tactician perk group, tier 2*
- Picking it adds a **Lute** to the company's inventory
- Holding a Lute unlocks **Battle Song** (5 AP, 20 Fatigue): every ally within **6 tiles** gains **+20%** of your Resolve as Resolve and **+20%** of your Resolve as Initiative. The bonus wears off evenly over **4 turns** (full, ¾, ½, ¼). Two songs can ring on an ally at once and their bonuses add up, each fading on its own; a third replaces the weaker of the two if it is stronger
- Holding a **War Drum** unlocks **Drums of War**, the barbarian drummers' skill, weaker: **6 AP, 30 Fatigue**, allies shed **10 Fatigue** (once per turn), reaching allies within **6 tiles**

## Perk Changes

| Perk | Change |
|---|---|
| **Sweeping Strikes** | The old Death Dealer merged in: melee AOE attacks also get **+10%** chance to hit and **10%** more damage |
| **Death Dealer** | Reworked (Agile, tier 4): if you moved this turn, your next melee or throwing attack deals **+10%** damage, plus **+5%** for every tile moved after the first. Any movement counts (walking, Lunge and Swift Stab dashes, Footwork, Rotation, Dynamic Duo, being pushed). Spent by your next attack (AOE: every target). Enemies that had it get Sweeping Strikes instead |
| **Lone Wolf** | Active whenever **no ally is adjacent**. Reforged's extra limit of at most one ally within 2 tiles is gone |
| **Nine Lives** | **+10 Hitpoints** |
| **Survival Instinct** | **+5 Hitpoints** |
| **Resilient** (Hold Out) | **+5 Hitpoints**, player characters are **immune to being netted, webbed or rooted** |
| **Bags and Belts** | Items in bags never reduce Maximum Fatigue – **two-handed weapons included** |
| **Trickster's Purses** | Also unlocks **Refill Bags** (6 AP, 10 Fatigue): refills all your empty bag slots with sand or dirt from the ground, so Throw Pocket Sand gets one use for each of them again. Cannot be used while an enemy is adjacent |
| **Quick Hands** | One free item swap per turn with **any** item – shields and two-handed weapons included |
| **Supporter** | No longer refunds Action Points – reworked **Encourage** instead (see below) |

## Perk Groups

| Group | Change |
|---|---|
| **General** (every character) | Bags and Belts, **Quick Hands** and **Fortified Mind** |
| **Fast** | **Pathfinder** at tier 2 (instead of Quick Hands) |
| **Trained** | **Medic** at tier 1; tier 2 is empty (Quick Hands moved to General) |
| **Tactician** | **Battle Chanter** at tier 2 |
| **Soldier** | Professional (1), Phalanx (2), Exude Confidence (3), Wears it Well (5), Pattern Recognition (6). Still comes with Trained. Bodyguards, Champions, Myrmidons, Arbalesters, Hedge Knights, Bastards and two-handed Companions get it **40%** of the time |
| **Knave** | Merged with Trapper: Trickster's Purses (1), Cheap Trick (2), Angler (3), Offhand Training (4), Ghostlike (5), Kingfisher (6) |
| **Trapper** | Gone. Backgrounds that had it get **Knave**; a chance for either now adds up into a chance for Knave |

## Skills

- **Encourage** (Supporter)
  - Can target any ally within **2** tiles whose morale is **lower than or equal** to yours
  - Raises the target's morale by up to **2** steps with a positive morale check
  - The target gains **+3 Action Points**
  - Cannot be used after attacking; after using it, your attacks cost **+2 Action Points** for the rest of the turn
- **Bandage**
  - Costs **5 AP**
  - The **first use each battle** also heals **20 Hitpoints** and can target any ally
  - Removes Bleeding and **treats injuries received up to 2 rounds ago** (injuries show "(Fresh)" and the round they were received)
- **Deathblow** (daggers) – the +33% damage bonus also works against **Staggered** targets, and those targets take an extra **20% armor-ignoring damage**
- **Net Pull** – range **3**; pulls the target until it stands next to you (2 tiles from range 3, 1 from range 2). If the straight way is blocked it takes the tile beside it, and it stops early if every way is blocked
- **Free swap:** swapping to or from a **tool** (bombs, nets, …) costs **0 AP once per turn** – shared with Reforged's free dagger swap

## Items

- **Living Tree Shield** (crafted Schrat shield) weighs **8** instead of 12
- **War Drum**: barbarian drummers now drop their drum. Only a Battle Chanter can play it

---

## Requirements

- Reforged **0.9+** (with its requirements: MSU, Modern Hooks, Dynamic Perks, Stack Based Skills, …)

## Installation

Download the zip from the latest [release](../../releases) and put it (unextracted) into the game's `data` folder.
The mod is **safe to add to or remove from an existing savegame**.

---

## Changelog

**0.8.9**
- Trickster's Purses: new skill **Refill Bags** (6 AP, 10 Fatigue) refills all your empty bag slots with sand or dirt, so Throw Pocket Sand can be used again. Not next to an enemy

**0.8.8**
- Battle Song gives 20% of your Resolve as Initiative (was 10%), the same as for Resolve

**0.8.7**
- Fix: Lancers (More Backgrounds and Events) and Swordmasters lost Professional, and with it the whole Soldier group in the perk tree and try-out windows. Brothers who already lost it get it back when the save is loaded

**0.8.6**
- Initiative overlay: the number is underlined when the character's turn is over this round

**0.8.5**
- Fix: Net Pull at range 3 was refused when the straight way to you was blocked, even with a free tile beside it. It now uses that tile

**0.8.4**
- Initiative overlay: the green and red arrows have a dark border, so they stand out better

**0.8.3**
- Initiative overlay: orange now marks everyone who has waited this round, also with Relentless, and is a darker shade

**0.8.2**
- Initiative overlay: closer to the characters, at shoulder height, and slightly smaller

**0.8.1**
- Initiative overlay: the numbers sit beside the head (allies left, enemies right) instead of over the health bars, in the game's title lettering. Reforged's hit chance labels make room while Control is held

**0.8.0**
- New: hold Control in battle to see everyone's current Initiative above their heads, fatigue and the penalty for waiting included

**0.7.9**
- Fix: Death Dealer counted walked tiles several times (+20% after moving 1 tile instead of +10%)

**0.7.8**
- The fencing sword hit chance change (Lunge, Sword Thrust) moved to Reforged New Weapon Masteries, which now gives fencing swords +10% chance to hit

**0.7.7**
- Death Dealer counts any movement: dashes (Lunge, Swift Stab, the dash tile included), Footwork, Rotation, Dynamic Duo, being pushed. Only your next attack spends the bonus; other skills no longer do

**0.7.6**
- Death Dealer reworked and back in Agile (tier 4): if you moved this turn, your next attack deals +10% damage, plus +5% for every tile moved after the first
- Enemies that had Death Dealer get Sweeping Strikes instead. Sweeping Strikes now always gives its AOE bonus

**0.7.5**
- Death Dealer merged into Sweeping Strikes: melee AOE attacks get +10% chance to hit and 10% more damage on top of the Reach bonus. Death Dealer is no longer in the Agile group
- Lone Wolf now only needs no adjacent ally (the 2-tile limit is removed)

**0.7.4**
- Soldier perk group: new tree with Professional, Phalanx, Exude Confidence, Wears it Well and Pattern Recognition. Bodyguards, Champions, Myrmidons, Arbalesters, Hedge Knights, Bastards and two-handed Companions have a 40% chance to get it
- Knave and Trapper merged into one Knave group
- Battle Song stacks once: a second song adds its bonus on top of the first, and each one still wears off over its own 4 turns. A third song replaces the weaker one if it is stronger

**0.7.3**
- Hold Steady sounds a military drum (rolls, a march, or a roll and a sergeant's "Ten-hut!")
- Onslaught sounds a "Charge!" or a war cry
- Both sounds are public-domain (CC0) recordings from Freesound

**0.7.2**
- Battle Song plays a war phrase on the lute when cast: the first one in each battle is picked at random, then it alternates between two (from "Battle Song for Lute" by Andrei Krylov)
- The Battle Song buff has an icon matching the skill, and both show their own icon over the character when used

**0.7.1**
- Battle Chanter has its own perk icon: the lute in a round perk frame, with music notes
- Battle Song has its own skill icon: golden music notes
- Fixed: hovering over Battle Song (and the Battle Song effect on allies) showed no tooltip and logged a script error

**0.7.0**
- New perk **Battle Chanter** (Tactician, tier 2): a free Lute, **Battle Song** on the Lute, and **Drums of War** on a War Drum
- Barbarian drummers drop their **War Drum**
- Icons are placeholders for now (replaced in 0.7.1 and 0.7.2)

**0.6.4**
- Net Pull pulls the target in a straight line to the tile next to you. Before, a target at range 2 was pulled next to you and then slid one more tile around you; now it stops next to you. From range 3 it still comes 2 tiles, and stops early if the line is blocked.

**0.6.3**
- Medic: its Bandage is now its own skill, **Medic's Bandage**, usable once per turn and greyed out once used
- Fixed: a Medic carrying bandages lost the Bandage skill after using up the bandages; now both skills are shown and you choose
- Hitpoints on level-up are 3–5 again (the 0.6.2 change is undone)

**0.6.2**
- Hitpoints on level-up are back to the base game's 2–4 (the +1 bonus is removed)

**0.6.1**
- Fixed: the fencing sword hit penalty (Lunge, Sword Thrust) was no longer removed with Reforged 0.9

**0.6.0**
- Living Tree Shield weighs 8 (was 12)
- Survival Instinct: +5 Hitpoints (was +10)
- Fixed: the mod loaded *before* Reforged instead of after it
- Fixed: Nine Lives no longer cured damage-over-time effects when it triggered
- Fixed: Resilient lost Reforged's halved bleeding
- Fixed: Survival Instinct lost Reforged's defense bonus
- Fixed: the Medic perk did not remove its Bandage and effect on respec; no duplicate Bandage
- Fixed: Bandage could heal above maximum Hitpoints
- Fixed: the free tool swap referenced a field removed in Reforged 0.9 (now shared with Reforged's free dagger swap)
- Fixed: Survival Instinct and Supporter descriptions were only partly applied
- In-game update notifications via MSU

**Earlier versions (up to 0.5.5)**
- Medic perk, Bandage rework, fresh injuries
- Supporter / Encourage rework
- Hitpoint changes for level-ups, Nine Lives, Survival Instinct and Resilient
- Bags and Belts, Quick Hands and perk group changes
- Deathblow, fencing swords, Net Pull and free tool swap changes
