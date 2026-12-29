extends RefCounted
class_name UpgradeServiceContract
## Runtime implementation is the UpgradeService autoload.
static func try_upgrade(item_instance: Resource) -> Dictionary:
	return UpgradeService.try_upgrade(item_instance)
