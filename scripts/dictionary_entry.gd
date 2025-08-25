extends PanelContainer

# ID único de la entrada en la base de datos
var entry_id: int = -1
# Señales personalizadas para comunicar acciones a otros scripts
signal dictionary_entry_played(input_text: String)  # Se emite cuando se quiere reproducir la entrada
signal dictionary_entry_edited(id: int)             # Se emite cuando se quiere editar la entrada
signal dictionary_entry_deleted                     # Se emite cuando se elimina la entrada


# Asigna el texto y la descripción de la entrada para mostrarlos visualmente
func set_text(id: int, text: String, description: String):
	entry_id = id
	%EntryText.text = text
	# Si no hay descripción, se oculta el contenedor correspondiente
	if description == null or description.strip_edges() == "":
		%EntryDescContainer.visible = false
	else:
		%EntryDescContainer.visible = true
		%EntryDesc.text = description


# Acción al presionar el botón de eliminar
# - Llama a la función para eliminar una entrada específica de la base de datos
# - Elimina el nodo de la interfaz
# - Emite la señal de borrado
func _on_delete_button_pressed() -> void:
	delete_entry_from_database(entry_id)
	queue_free()
	dictionary_entry_deleted.emit()


# Elimina la entrada correspondiente al ID en la base de datos
func delete_entry_from_database(id: int):
	var delete_query = """
		DELETE FROM dictionary_entry WHERE entry_id = %d;
	""" % id
	var result = database.db.query(delete_query)
	if result == false:
		print("Error deleting entry:", result)
	else:
		print("Entry deleted successfully.")


# Acción al presionar el botón de play de una entrada dentro de la ventana del diccionario
# - Emite la señal con el texto de la entrada
func _on_play_button_pressed() -> void:
	dictionary_entry_played.emit(%EntryText.text)


# Acción al presionar el botón de editar
# - Emite la señal con el ID de la entrada a editar
func _on_edit_button_pressed() -> void:
	dictionary_entry_edited.emit(entry_id)
