class_name RenderOrder
extends RefCounted


enum Category {
	GROUND = 0,
	GROUND_DETAIL = 1,
	BOTTOM_ITEM = 2,
	STRUCTURE = 3,
	CREATURE = 4,
	TOP_ITEM = 5
}


# Espaço reservado para as categorias dentro de cada coluna.
#
# Isso permite adicionar novas categorias futuramente
# sem alterar a prioridade principal da coluna X.
const CATEGORY_COUNT: int = 10


# ============================================================
# PRIORIDADE POR LINHA
# ============================================================
#
# A linha Y é o primeiro critério do painter order.
#
# Quanto maior o Y da célula, mais à frente o objeto será
# renderizado.
# ============================================================

static func get_z(cell: Vector2i) -> int:
	return cell.y


# ============================================================
# PRIORIDADE POR COLUNA + CATEGORIA
# ============================================================
#
# Dentro da mesma linha, utilizamos:
#
# 1. Coluna X
# 2. Categoria do objeto
#
# Exemplo na mesma célula:
#
# BOTTOM_ITEM = 2
# STRUCTURE   = 3
# CREATURE    = 4
#
# Portanto:
#
# item < structure < creature
# ============================================================

static func get_sort_y(
	cell: Vector2i,
	category: Category
) -> float:
	return float(
		cell.x * CATEGORY_COUNT
		+ int(category)
	)
