extends Control

# Referencias a los nodos internos del popup
@onready var icon = %Icon
@onready var entry_text = %EntryText
@onready var entry_desc = %EntryDesc
@onready var tittle = %Tittle
# ID de la entrada del diccionario (-1 es para entradas nuevas)
var entry_id: int = -1
# Señal para notificar al contenedor principal cuando se guarda o actualiza una entrada
signal entry_saved


# Muestra la ventana emergente y carga la información correspondiente
func show_popup(edit_icon: Texture2D, tittle_text: String, input_text: String, input_desc: String, id: int) -> void:
	icon.texture = edit_icon
	tittle.text = tittle_text
	entry_text.text = input_text
	entry_desc.text = input_desc
	entry_id = id
	visible = true


# Cierra el popup sin realizar cambios
func _on_close_button_pressed() -> void:
	visible = false


# Inserta una nueva entrada en la base de datos
func save_entry(input_text: String, input_desc: String):
	var insert_query = """
		INSERT INTO dictionary_entry (entry_text, entry_desc, entry_date)
		VALUES ('%s', '%s', CURRENT_TIMESTAMP);
	""" % [input_text, input_desc]
	
	var result = database.db.query(insert_query)
	if result == false:
		print("Error saving entry:", result)
	else:
		print("Entry saved successfully.")


# Actualiza una entrada existente en la base de datos
func update_entry(id: int, input_text: String, input_desc: String):
	var update_query = """
		UPDATE dictionary_entry
		SET entry_text = '%s', entry_desc = '%s', entry_date = CURRENT_TIMESTAMP
		WHERE entry_id = %d;
	""" % [input_text, input_desc, id]
	var result = database.db.query(update_query)
	if result == false:
		print("Error updating entry:", result)
	else:
		print("Entry updated successfully.")


# Acción al presionar el botón de aceptar/guardar
# - Si es una nueva entrada, la inserta
# - Si es una edición, la actualiza
# Luego emite una señal para notificar al contenedor principal y cierra el popup
func _on_save_button_pressed() -> void:
	var text = entry_text.text.strip_edges()
	var description = entry_desc.text.strip_edges()
	
	if text != "":
		if entry_id == -1:
			save_entry(text, description)
		else:
			update_entry(entry_id, text, description)
		entry_saved.emit()
		visible = false
	else:
		print("Text cannot be empty!")
