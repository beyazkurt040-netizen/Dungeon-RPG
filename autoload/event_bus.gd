extends Node
## Global, dependency-free event relay. Services may emit; presentation listens.
signal damage_dealt(attacker: Node, target: Node, amount: float, is_crit: bool, element: StringName)
signal inventory_changed
signal inventory_full(item_id: StringName, count: int)
signal equipment_changed(slot: StringName, item: Resource)
signal upgrade_resolved(item: Resource, result: Dictionary)
signal mob_died(mob: Node, loot_position: Vector3)
