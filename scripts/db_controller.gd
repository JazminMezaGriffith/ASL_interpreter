extends Node

# Referencia a la base de datos SQLite
var db : SQLite = null

# Al inicializar el nodo, llama a la función que crea (o abre) la base de datos
func _ready() -> void:
	create_database()

# Inicializa la base de datos local
# - Si no existe, la genera en la ruta de usuario
# - Si existe, la abre
# - Se asegura de que la tabla principal esté creada
func create_database():
	db = SQLite.new()
	db.path = "user://dictionary.db"
	
	var err = db.open_db()
	if err == false:
		print("Error opening database: ", err)
		return
	
	# Crea la tabla principal "dictionary_entry" si no existe
	var create_table_query = """
	CREATE TABLE IF NOT EXISTS dictionary_entry (
		entry_id INTEGER PRIMARY KEY AUTOINCREMENT,
		entry_text TEXT NOT NULL,
		entry_desc TEXT,
		entry_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
		);
	"""
	var result = db.query(create_table_query)
	if result == false:
		print("Error creating table: ", result)
		
