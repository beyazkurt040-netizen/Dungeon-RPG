extends RefCounted
class_name LightEconomy

var fuel: float = 100.0
var base_radius: float = 180.0
var minimum_radius: float = 54.0
var drain_per_second: float = 0.35

func tick(delta: float, in_darkness: bool = false) -> Dictionary:
	if in_darkness:
		fuel = maxf(0.0, fuel - drain_per_second * maxf(0.0, delta))
	var ratio := fuel / 100.0
	return {"fuel":fuel, "radius":lerpf(minimum_radius, base_radius, ratio), "visibility":ratio}

func add_fuel(amount: float) -> void:
	fuel = clampf(fuel + maxf(0.0, amount), 0.0, 100.0)

func spend_for_burst(amount: float) -> bool:
	if fuel < amount or amount <= 0.0:
		return false
	fuel -= amount
	return true
