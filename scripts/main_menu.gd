extends Node

# Referencias al modelo y las animaciones
@onready var model_scene = %hand_model
@onready var animation_tree : AnimationTree = model_scene.get_node("AnimationTree")
# Bandera para saber si la animación se está reproduciendo
@onready var playing_animation: bool = false

# Referencias a el TextEdit y los botones del menú principal
@onready var input_text = %InputField
@onready var speed_button = %SpeedButton
@onready var pause_button = %PauseButton
@onready var play_button = %PlayButton
@onready var save_button = %SaveButton
@onready var dictionary_button = %DictionaryButton
@onready var current_speed : float = 1.0

# Referencia a la escena reutilizable (instanciable) para cada entrada del diccionario
const DictionaryEntry = preload("res://scenes/dictionary_entry.tscn")
# Referencias a los nodos del diccionario
@onready var dictionary = %Dictionary
@onready var menu_button = %MenuButton
@onready var add_button = %AddButton
@onready var entries = %Entries
@onready var no_entries = %NoEntriesLabel
@onready var save_popup = %AddEntryPopup

# Texturas/íconos para los diferentes estados de los botones
@onready var pause_icon: Texture2D = preload("res://assets/icons/005-pause-fill.png")
@onready var resume_icon: Texture2D = preload("res://assets/icons/002-play.png")
@onready var stop_icon: Texture2D = preload("res://assets/icons/006-stop.png")
@onready var play_icon: Texture2D = preload("res://assets/icons/003-play-fill.png")
@onready var edit_icon: Texture2D = preload("res://assets/icons/011-edit.png")
@onready var save_icon: Texture2D = preload("res://assets/icons/014-heart.png")


# Inicializa la aplicación comprobando el botón de play
# y deshabilita el botón de pausa (ya que no hay nada que pausar aún)
func _ready() -> void:
	enable_play()
	pause_button.disabled = true


# Control de reproducción
func _on_play_button_pressed() -> void:
	if playing_animation == false:
		# Al comenzar la animación deshabilita la edición de texto y cambia el estado de los botones necesarios
		playing_animation = true
		input_text.editable = false
		dictionary_button.disabled = true
		pause_button.disabled = false
		play_button.icon = stop_icon
		# Agrega un espacio al inicio y al final para concatenar las poses default del modelo
		var text = " " + input_text.text.strip_edges().to_lower() + " "
		play_animation(text)
	else:
		# Al detener la animación reestablece el estado de los botones y comprueba que no esté pausado
		playing_animation = false
		play_button.disabled = true
		pause_button.disabled = true
		dictionary_button.disabled = false
		play_button.icon = play_icon
		get_tree().paused = false
		pause_button.icon = pause_icon


# Ejecuta la animación de fingerspelling letra por letra
func play_animation(text):
	animation_tree["parameters/Blend2/blend_amount"] = 0.0
	for i in range(text.length()-1): # Recorre el texto del input
		# Asigna la pose actual y la siguiente a variables
		var current_pose = get_pose(text[i])
		var next_pose = get_pose(text[i+1])
		if playing_animation == true:
			# Excepción para la letra z, que requiere varias poses
			if current_pose == "pose_z":
				current_pose = "pose_z4"
			# Excepción para la letra j, que requiere varias poses
			if next_pose == "pose_j":
				next_pose = "pose_i"
				await blend_animation(current_pose, next_pose, i, text)
				await blend_animation("pose_i", "pose_j", i, text)
			elif next_pose == "pose_z":
				next_pose = "pose_z1"
				await blend_animation(current_pose, next_pose, i, text)
				for j in range(1, 4):
					await blend_animation("pose_z%s" % str(j), "pose_z%s" % str(j+1), i, text)
			else:
				await blend_animation(current_pose, next_pose, i, text)
		else:
			# Cuando se detiene la animación, transiciona a la pose por defecto
			i = text.length()-2
			await blend_animation(current_pose, "pose_default", i, text)
			break
	# Restaura el estado de los botones al finalizar animación
	playing_animation = false
	speed_button.disabled = false
	play_button.disabled = false
	#save_button.disabled = false
	input_text.editable = true
	dictionary_button.disabled = false
	pause_button.disabled = true
	play_button.icon = play_icon


# Transición entre dos poses utilizando AnimationTree y Tween
func blend_animation(current_pose, next_pose, i, text):
	animation_tree["parameters/Transition/transition_request"] = "%s" % current_pose
	animation_tree["parameters/Transition2/transition_request"] = "%s" % next_pose
	print("current pose:" + current_pose)
	print("next pose:" + next_pose)
	var tween = get_tree().create_tween()
	tween.tween_property(animation_tree, "parameters/Blend2/blend_amount", 1.0, 1 / current_speed)
	await tween.finished
	if i != text.length()-2: animation_tree["parameters/Blend2/blend_amount"] = 0.0


# Retorna el nombre de la pose según la letra leída del input
func get_pose(character):
	if character == " ":
		return "pose_default"
	else:
		return "pose_%s" % character


# Define el multiplicador de velocidad para las transiciones al presionar el botón
func _on_speed_button_pressed() -> void:
	match current_speed:
		0.5:
			current_speed = 1.0
		1.0:
			current_speed = 1.5
		1.5:
			current_speed = 2.0
		2.0:
			current_speed = 0.5
	speed_button.text = "x%s" % str(current_speed)


# Acción al presionar el botón de pausa
# - Afecta a todo nodo cuyo "Mode" en "Process" indique que puede ser pausado (inspector)
func _on_pause_button_pressed() -> void:
	if get_tree().paused:
		# Reanudar animación
		play_button.disabled = false
		if playing_animation == true:
			dictionary_button.disabled = true
		get_tree().paused = false
		pause_button.icon = pause_icon
	else:
		# Pausar animación
		dictionary_button.disabled = false
		get_tree().paused = true
		pause_button.icon = resume_icon


# Acción al presionar el botón de diccionario
# - Muestra la ventana de diccionario y carga las entradas
func _on_dictionary_button_pressed() -> void:
	dictionary.visible = true
	load_entries()


# Acción al presionar el botón para volver al menú principal (dentro del diccionario)
# - Oculta la ventana de diccionario
func _on_menu_button_pressed() -> void:
	dictionary.visible = false


# Pasa los datos necesarios a la función para guardar la entrada desde el menu inicial
func _on_save_button_pressed() -> void:
	save_popup.show_popup(save_icon, "Guardar entrada en diccionario", input_text.text, "", -1)

# Pasa los datos necesarios a la función para guardar la entrada desde el diccionario
func _on_add_button_pressed() -> void:
	save_popup.show_popup(save_icon, "Guardar entrada en diccionario", "", "", -1)


# Ejecuta la función para verificar si se debe habilitar/deshabilitar el botón con cada cambio del input
func _on_input_fiel_text_changed() -> void:
	enable_play()


# Habilita/deshabilita el botón de play dependiendo de si hay o no texto en el input (TextEdit)
func enable_play() -> void:
	if input_text.text.strip_edges() == "":
		play_button.disabled = true
	else:
		play_button.disabled = false


# Carga las entradas del diccionario
func load_entries() -> void:
	# Limpiar entradas anteriores
	for child in entries.get_children():
		child.queue_free()
		
	var result = database.db.select_rows("dictionary_entry", "", ["*"])
	if result != null and result.size() > 0:
		no_entries.visible = false
		for entry in result:
			var dictionary_entry = DictionaryEntry.instantiate()
			dictionary_entry.set_text(entry["entry_id"], entry["entry_text"], entry["entry_desc"])
			dictionary_entry.connect("dictionary_entry_played", play_from_dictionary)
			dictionary_entry.connect("dictionary_entry_edited", edit_dictionary_entry)
			dictionary_entry.connect("dictionary_entry_deleted", load_entries)
			entries.add_child(dictionary_entry)
	else:
		# Si no hay entradas se muestra un mensaje
		no_entries.visible = true


# Recarga las entradas al guardar una nueva
func _on_add_entry_popup_entry_saved() -> void:
	load_entries()


# Ingresa el texto de la entrada del diccionario al input principal para su reproducción
func play_from_dictionary(text: String) -> void:
	input_text.text = text
	dictionary.visible = false
	enable_play()


# Abre ventana para editar entrada existente
func edit_dictionary_entry(id: int) -> void:
	var result = database.db.select_rows("dictionary_entry", "entry_id = %d" % id, ["*"])
	if result != null and result.size() > 0:
		var entry = result[0]
		save_popup.show_popup(edit_icon, "Editar entrada del diccionario", entry["entry_text"], entry["entry_desc"], entry["entry_id"])
