# DST Boss Health Scaling Mod

Automatically scales boss health in Don't Starve Together according to the number of active players.
Configure maximum solo boss health, with health scaling up to vanilla DST values at six players.
Health is automatically adjusted as players leave and join.

Cave and Overworld player counts are separate.
If one player is in cave and one in Overworld, both worlds will have health values for 1 player.

This is redesign of Serp's Automatic Health Adjust Mod:
https://steamcommunity.com/sharedfiles/filedetails/?id=764204839

DO NOT USE WITH OTHER MOB HEALTH-ADJUST MODS!

## Special case for crabking(-claws):
If a player joins/leaves during a fight against crab king, his health won't change.
If you want to update his health according to new number of players, you have to leave and activate him again.

## Comparisons
A Darksword does 68 points of damage and has 100 hit durability, so can deal 6,800 hp of damage total.
Its DPS is 136, so lasts for 50 real-world seconds of attacking time.

## Development
* [DEVELOPMENT.md](DEVELOPMENT.md)
* [CHANGELOG.md](CHANGELOG.md)
* [LICENSE.md](LICENSE.md)

## DST Health Default Values:
# Don't Starve Together — Boss Health

Health values are default DST values, sorted from highest to lowest.

Bars represent approximately 2,500 HP each (rounded up).

| Creature | Health | Relative HP |
|:---|---:|:---|
| Misery Toadstool | 99,999 | `████████████████████████████████████████` |
| Toadstool | 52,500 | `█████████████████████` |
| Infernal Swineclops (Forge) | 42,500 | `█████████████████` |
| Klaus (enraged, both phases) | 41,160 | `█████████████████` |
| Celestial Champion (all phases) | 37,000 | `███████████████` |
| Grand Forge Boarrior (Forge) | 34,000 | `██████████████` |
| Dragonfly | 27,500 | `███████████` |
| Bee Queen | 22,500 | `█████████` |
| Enlightened W.A.R.B.O.T. | 22,500 | `█████████` |
| Shrouded Queen | 18,500 | `████████` |
| Ancient Fuelweaver | 16,000 | `███████` |
| Celestial Scion | 16,000 | `███████` |
| Umbral Abomination | 16,000 | `███████` |
| Klaus (normal, both phases) | 15,000 | `██████` |
| Crab King | 12,000 | `█████` |
| Ancient Guardian | 10,000 | `████` |
| Nightmare Werepig | 10,000 | `████` |
| Scrappy Werepig | 10,000 | `████` |
| Retinazor (Twin) | 10,000 | `████` |
| Spazmatism (Twin) | 10,000 | `████` |
| Armored Bearger | 8,000 | `████` |
| Celestial Revenant | 8,000 | `████` |
| Frostjaw | 8,000 | `████` |
| Ancient Guard Tower (each) | 6,000 | `███` |
| Antlion | 6,000 | `███` |
| Bearger | 6,000 | `███` |
| Crystal Deerclops | 6,000 | `███` |
| Moose/Goose | 6,000 | `███` |
| Eye of Terror | 5,000 | `██` |
| Great Depths Worm | 5,000 | `██` |
| Malbatross | 5,000 | `██` |
| Deerclops | 4,000 | `██` |
| Reanimated Skeleton | 4,000 | `██` |
| Stalker Forest | 4,000 | `██` |
| Large Treeguard | 3,750 | `██` |
| Medium Treeguard | 3,000 | `██` |
| Possessed Varg | 3,000 | `██` |
| Rock Lobster | 3,000 | `██` |
| Spider Queen | 2,500 | `█` |
| Small Treeguard | 2,100 | `█` |
| Lord of the Fruit Flies | 1,500 | `█` |
| Ancient Sentrypede | 1,200 | `█` |
| Slurtle | 1,200 | `█` |
| Beefalo (comparison) | 1,000 | `█` |

## Notes

- Klaus normal health: 10,000 + 5,000 across two phases.
- Klaus enraged health: 27,440 + 13,720 across two phases.
- Celestial Champion health is the sum of its three phases.
- Twins of Terror have 10,000 HP each.
- Treeguard health varies by size.
- Ancient Guard Tower health is per tower.
- Forge bosses are event-exclusive.
- Beefalo is included as a non-boss comparison.