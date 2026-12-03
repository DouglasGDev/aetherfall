extends SceneTree
## Régua de nome (gitignored): quais constantes `ARRAY_FORMAT_*` a classe `Mesh` tem **nesta** engine e
## quanto cada uma vale. A sonda `_veg33_mat.gd` precisa delas para decodificar `fmt=` e o #256 nasce
## justamente daí: a primeira versão testava a máscara com números do Godot 3. Nomear as constantes
## colhidas do `ClassDB` em vez de digitar valores é o que impede a régua de mentir com número velho.

func _initialize() -> void:
	var lista: PackedStringArray = PackedStringArray(ClassDB.class_get_integer_constant_list("Mesh", false))
	lista.sort()
	for n: String in lista:
		if n.begins_with("ARRAY_FORMAT"):
			print("MC %s=%d" % [n, ClassDB.class_get_integer_constant("Mesh", n)])
	for n: String in lista:
		if n.begins_with("ARRAY_"):
			print("MCslot %s=%d" % [n, ClassDB.class_get_integer_constant("Mesh", n)])
	print("MC fim")
	quit(0)
