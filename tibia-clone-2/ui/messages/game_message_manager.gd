class_name GameMessageManager
extends Node


# ============================================================
# TIPOS DE MENSAGEM
# ============================================================

enum MessageType {
	DEFAULT,
	LOOK,
	SYSTEM,
	INFO,
	WARNING,
	ERROR,
	COMBAT,
	LOOT
}


# ============================================================
# SIGNALS
# ============================================================

signal message_added(
	message: String,
	type: MessageType
)


# ============================================================
# CONFIGURAÇÃO
# ============================================================

const MAX_HISTORY: int = 100


# ============================================================
# ESTADO
# ============================================================

var history: Array[Dictionary] = []


# ============================================================
# MENSAGENS
# ============================================================

func add_message(
	message: String,
	type: MessageType = MessageType.DEFAULT
) -> void:
	if message.is_empty():
		return

	var entry := {
		"message": message,
		"type": type
	}

	history.append(entry)

	if history.size() > MAX_HISTORY:
		history.pop_front()

	message_added.emit(
		message,
		type
	)

	print(
		"[GAME MESSAGE] [",
		MessageType.keys()[type],
		"] ",
		message
	)


func get_history() -> Array[Dictionary]:
	return history.duplicate(true)


func clear_history() -> void:
	history.clear()
