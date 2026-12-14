## Tabla hash con encadenamiento para almacenar pares clave-valor.
class_name HashTable extends RefCounted


class Entry:
	var key
	var value

	func _init(entry_key, entry_value) -> void:
		key = entry_key
		value = entry_value


const INITIAL_CAPACITY = 16
const LOAD_FACTOR: float = 0.75


var _buckets: Array[Array]
var _size: int = 0


# Constructor del objeto
func _init(capacity: int = INITIAL_CAPACITY) -> void:
	if capacity <= 0:
		push_error("HashTable capacity must be greater than zero.")
		capacity = INITIAL_CAPACITY
	_buckets.resize(capacity)
	for i in range(_buckets.size()):
		_buckets[i] = []


## Ajuste del hash de la clave al tamaño de los 'buckets'. Utiliza hash de godot para aceptar todo tipo de dato.
func index(key) -> int:
	return posmod(hash(key), _buckets.size())


func _keys_equal(left, right) -> bool:
	if typeof(left) != typeof(right):
		return false
	return left == right


func set_value(key, value) -> void:
	var index: int = index(key)
	var bucket: Array = _buckets[index]
	for i in range(bucket.size()):
		if _keys_equal(bucket[i].key, key):
			bucket[i].value = value
			return
	bucket.append(Entry.new(key, value))
	_size += 1
	
	if float(_size) / _buckets.size() > LOAD_FACTOR:
		# Se llama a la funcion _resize para cambiar el tamaño y redistribuir
		# los datos guardados
		_resize(_buckets.size() * 2)


func get_value(key):
	var index: int = index(key)
	for pair in _buckets[index]:
		# Si encontramos el objeto retornamos el objeto
		if _keys_equal(pair.key, key):
			return pair.value
	# Retornamos null al no encontrar el dato en el for
	return null


func has(key) -> bool:
	var index: int = index(key)
	for pair in _buckets[index]:
		# Si encontramos el objeto retornamos verdadero
		if _keys_equal(pair.key, key):
			return true
	# Retornamos false al no encontrar el dato en el for
	return false


## Retorna toda las claves del HashMap
func keys() -> Array:
	var all_keys: Array = []
	for bucket in _buckets:
		for entry in bucket:
			all_keys.append(entry.key)
	return all_keys

	
func remove(key) -> bool:
	var index: int = index(key)
	var bucket: Array = _buckets[index]
	for i in range(bucket.size()):
		# Si encontramos el objeto retornamos verdadero
		if _keys_equal(bucket[i].key, key):
			bucket.remove_at(i)
			_size -= 1
			return true
	# Retornamos false al no encontrar el dato en el for
	return false


func size() -> int:
	return _size


func _resize(new_capacity: int) -> void:
	# Guardamos el array anterior para vaciar el actual
	var old_buckets := _buckets.duplicate()
	_buckets = []
	# Cambiamos el tamaño del array
	_buckets.resize(new_capacity)
	# Inicializamos cada bucket vacío
	for i in range(new_capacity):
		_buckets[i] = []
	_size = 0
	# Reinsertamos los en el array
	for bucket in old_buckets:
		for pair in bucket:
			set_value(pair.key, pair.value)
