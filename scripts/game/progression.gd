extends RefCounted

## Player progression state is kept separate from combat and rendering.

const STARTING_XP_TO_NEXT := 100
const XP_GROWTH := 1.35
const HP_PER_LEVEL := 10
const DAMAGE_PER_LEVEL := 3

var level: int = 1
var xp: int = 0
var xp_to_next: int = STARTING_XP_TO_NEXT
var gold: int = 0
var max_hp: int = 100
var attack_damage: int = 25


func spend_xp(amount: int) -> bool:
	var cost := maxi(0, amount)
	if xp < cost:
		return false
	xp -= cost
	return true


func grant_rewards(xp_reward: int, gold_reward: int) -> int:
	xp += maxi(0, xp_reward)
	gold += maxi(0, gold_reward)

	var levels_gained := 0
	while xp >= xp_to_next:
		xp -= xp_to_next
		level += 1
		levels_gained += 1
		xp_to_next = int(round(float(xp_to_next) * XP_GROWTH))
		max_hp += HP_PER_LEVEL
		attack_damage += DAMAGE_PER_LEVEL

	return levels_gained
