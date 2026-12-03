class_name ItemData
extends Resource


# ============================================================
# IDENTIFICAÇÃO
# ============================================================

@export var id: int = 0
@export var key: StringName
@export var display_name: String = ""


# ============================================================
# LOOK
# ============================================================

@export_multiline var look_description: String = ""


# ============================================================
# VISUAL
# ============================================================

@export var texture: Texture2D
@export var texture_region: Rect2i = Rect2i(0, 0, 32, 32)


# ============================================================
# INVENTÁRIO
# ============================================================

@export var weight: float = 0.0
@export var stackable: bool = false
@export var max_stack: int = 1


# ============================================================
# EQUIPAMENTO
# ============================================================

enum EquipmentSlotType {
	NONE,
	HELMET,
	ARMOR,
	GLOVES,
	BOOTS,
	TRINKET,
	MAIN_HAND,
	OFF_HAND,
	POTION
}

@export var equippable: bool = false
@export var equipment_slot: EquipmentSlotType = EquipmentSlotType.NONE
@export var two_handed: bool = false
