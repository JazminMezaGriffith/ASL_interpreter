extends TextEdit

# Límite máximo de caracteres para el campo principal (texto que se va a interpretar)
const MAX_TITLE_CHARS = 50
# Límite máximo de caracteres para la descripción de las entradas del diccionario
const MAX_DESC_CHARS = 150
# Expresión regular para permitir únicamente letras del alfabeto inglés y espacios
var regex := RegEx.new()


# Compila la expresión regular para usarla en la validación de texto
func _ready() -> void:
	regex.compile("^[a-zA-Z ]+$")


# Se ejecuta cada vez que cambia el texto del TextEdit principal
# - Filtra caracteres no permitidos
# - Limita la cantidad de caracteres a MAX_TITLE_CHARS
func _on_text_changed() -> void:
	var current_text = text
	var filtered_text = ""
	
	for character in current_text:
		if regex.search(character) and filtered_text.length() < MAX_TITLE_CHARS:
			filtered_text += character
	
	# Si se detectó algún cambio en el filtrado, se actualiza el texto
	if filtered_text != current_text:
		text = filtered_text
		set_caret_column(text.length())


# Se ejecuta cada vez que cambia el texto del TextEdit de descripción
# - Limita la cantidad de caracteres a MAX_DESC_CHARS
# - No filtra caracteres especiales, permitiendo cualquier texto, inluyéndo números
func _on_entry_desc_text_changed() -> void:
	var text_edit = %EntryDesc
	var current_text = text_edit.text

	if current_text.length() > MAX_DESC_CHARS:
		text_edit.text = current_text.substr(0, MAX_DESC_CHARS)
		text_edit.set_caret_column(text_edit.text.length())
