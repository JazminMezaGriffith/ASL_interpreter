extends Node3D

# Variable para controlar si el botón de "click" está presionado
var pressed := false
# Referencia a la cámara
@onready var camera = %Camera3D
# Bandera para saber si el modelo está espejado o no
var mirrored := false


# Manejo de eventos de entrada
func _input(event: InputEvent) -> void:
	# Rotación del modelo con arrastre del mouse (cuando se mantiene presionado el click)
	if pressed and event is InputEventMouseMotion:
		$".".rotation.y += event.relative.x*0.005
	# Rotación del modelo en pantallas táctiles (drag)
	if event is InputEventScreenDrag:
		$".".rotation.y += event.relative.x * 0.005


# Verifica si el botón de click está presionado o liberado para activar/desactivar la rotación
# El click está definido en el Input map en Project settings
func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("click"):
		pressed = true
	if Input.is_action_just_released("click"):
		pressed = false


# Acción del botón para acercar la cámara (zoom in)
# - Acerca hasta un límite en el eje z
# - Desactiva el botón cuando se alcanza ese límite
func _on_zoom_in_button_pressed() -> void:
	if camera.position.z > 0.7:
		camera.position.z -= 0.1
		%ZoomOutButton.disabled = false
		if camera.position.z <= 0.7:
			%ZoomInButton.disabled = true


# Acción del botón para alejar la cámara (zoom out)
# - Aleja hasta un límite en el eje z
# - Desactiva el botón cuando se alcanza ese límite
func _on_zoom_out_button_pressed() -> void:
	if camera.position.z < 1.5:
		camera.position.z += 0.1
		%ZoomInButton.disabled = false
		if camera.position.z >= 1.5:
			%ZoomOutButton.disabled = true


# Accion del botón para cambiar la mano entre modo normal y espejado
# Para representar la mano derecha/izquierda
func _on_change_hand_button_pressed() -> void:
	if mirrored:
		$".".scale.x = 1  # $"." Hace referencia al nodo padre del modelo 3D (ASL_right_hand)
		mirrored = false
	else:
		$".".scale.x = -1
		mirrored = true


# Acción del botón para restablecer la vista inicial
# - Reinicia la posición de la cámara
# - Reinicia la rotación del modelo
# - Habilita ambos botones de zoom
# - Limpia el campo de entrada de texto
func _on_reset_view_button_pressed() -> void:
	camera.position.z = 0.9
	$".".rotation.y = 0
	%ZoomInButton.disabled = false
	%ZoomOutButton.disabled = false
	%InputField.clear()
