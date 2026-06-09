@tool
extends Node

# Ejecuta este script desde el editor de Godot para generar los TileSets
# con colisiones básicas. Selecciona el script, dale a "Ejecutar Script de Herramienta" 
# o añádelo a una escena en el editor.

const TILE_SIZE := 16

func _ready():
	# En Godot 4, _ready() se ejecuta en el editor si tiene @tool.
	# Añadimos un print para confirmar que se ejecutó.
	print("Iniciando generación de TileSet...")
	generate_forest_tileset()
	print("Proceso finalizado.")

func generate_forest_tileset():
	var texture := load("res://sprites/Backgrounds/Tilesets/tileset_forest.png") as Texture2D
	if not texture:
		push_error("No se encontró tileset_forest.png en res://sprites/Backgrounds/Tilesets/")
		return

	var grid_w := texture.get_width() / TILE_SIZE
	var grid_h := texture.get_height() / TILE_SIZE

	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
	tileset.add_physics_layer(0)

	var atlas := TileSetAtlasSource.new()
	atlas.texture = texture
	atlas.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)

	# Primero creamos todos los tiles en el atlas
	for y in grid_h:
		for x in grid_w:
			var coords := Vector2i(x, y)
			atlas.create_tile(coords) # En Godot 4 no es estrictamente necesario pasar el tamaño si es 1x1

	# ¡Importante! Para poder modificar o leer TileData mediante código, 
	# el atlas DEBE estar asignado primero al TileSet, de lo contrario get_tile_data() fallará.
	tileset.add_source(atlas, 0)

	# Ahora que está en el TileSet, configuramos las colisiones
	add_collision_to_tiles(atlas, grid_w, grid_h)

	# Asegurar que el directorio existe antes de guardar
	if not DirAccess.dir_exists_absolute("res://resources"):
		DirAccess.make_dir_absolute("res://resources")

	var err := ResourceSaver.save(tileset, "res://resources/forest_tileset.tres")
	if err != OK:
		push_error("Error al guardar forest_tileset: ", err)
	else:
		print("✓ forest_tileset.tres guardado correctamente en res://resources/")

func add_collision_to_tiles(atlas: TileSetAtlasSource, grid_w: int, grid_h: int):
	# En Godot 4, los polígonos de colisión de los Tiles están centrados en el origen (0,0) del Tile.
	# Las coordenadas van desde -TILE_SIZE/2 hasta TILE_SIZE/2.
	var half := TILE_SIZE / 2.0

	var full_rect := PackedVector2Array([
		Vector2(-half, -half),
		Vector2(half, -half),
		Vector2(half, half),
		Vector2(-half, half)
	])

	# Plataforma de 4 píxeles de alto en la parte superior
	var platform_rect := PackedVector2Array([
		Vector2(-half, -half),
		Vector2(half, -half),
		Vector2(half, -half + 4),
		Vector2(-half, -half + 4)
	])

	for y in grid_h:
		for x in grid_w:
			var coords := Vector2i(x, y)
			var tile_data := atlas.get_tile_data(coords, 0)
			if not tile_data:
				continue

			if y >= 4:
				_add_collision(tile_data, full_rect)
			elif y == 3 and x >= 2 and x <= 9:
				_add_collision(tile_data, full_rect)
			elif y == 2 and (x <= 1 or x >= 10):
				_add_collision(tile_data, full_rect)
			elif y == 1 and x == 6:
				_add_collision(tile_data, platform_rect)

func _add_collision(tile_data: TileData, polygon: PackedVector2Array):
	# Creamos el polígono en la capa física 0
	tile_data.add_collision_polygon(0)
	# Le asignamos los puntos del polígono al último índice creado (0 si es el primero)
	tile_data.set_collision_polygon_points(0, 0, polygon)
