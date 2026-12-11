class_name HashTable extends RefCounted

var _buckets: Array = []
var _size: int = 0
const INITIAL_CAPACITY = 16
const LOAD_FACTOR: float = 0.75

# Constructor del objeto
func _init(capacity: int = INITIAL_CAPACITY) -> void:
	if capacity <= 0:
		push_error("HashTable capacity must be greater than zero.")
		capacity = INITIAL_CAPACITY
	_buckets.resize(capacity)
	# Se recorre el arreglo para dejar todos los puestos vacios
	for i in range(_buckets.size()):
		_buckets[i] = []

func _hash(key) -> int:
	return posmod(hash(key), _buckets.size())
func put(key, value) -> void:
	var index: int = _hash(key)
	var bucket: Array = _buckets[index]
	for i in range(bucket.size()):
		if is_same(bucket[i][0], key):
			bucket[i][1] = value
			return
	bucket.append([key, value])
	_size += 1
	
	if float(_size) / _buckets.size() > LOAD_FACTOR:
		# Se llama a la funcion _resize para cambiar el tamaño y redistribuir
		# los datos guardados
		_resize(_buckets.size() * 2)
func get(key):
	var index: int = _hash(key)
	for pair in _buckets[index]:
		# Si encontramos el objeto retornamos el objeto
		if is_same(pair[0], key):
			return pair[1]
	# Retornamos null al no encontrar el dato en el for
	return null
func has(key) -> bool:
	var index: int = _hash(key)
	for pair in _buckets[index]:
		# Si encontramos el objeto retornamos verdadero
		if is_same(pair[0], key):
			return true
	# Retornamos false al no encontrar el dato en el for
	return false
	
func remove(key) -> bool:
	var index: int = _hash(key)
	var bucket: Array = _buckets[index]
	for i in range(bucket.size()):
		# Si encontramos el objeto retornamos verdadero
		if is_same(bucket[i][0], key):
			bucket.remove_at(i)
			_size -= 1
			return true
	# Retornamos false al no encontrar el dato en el for
	return false

func size() -> int:
	return _size

func _resize(new_capacity: int) -> void:
	# Guardamos el array anterior para vaciar el actual
	var old_buckets := _buckets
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
			put(pair[0], pair[1])
