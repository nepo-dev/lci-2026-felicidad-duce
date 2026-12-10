class_name LoadNextScene
extends FrameworkNode

@export_file("*.tscn") var next_scene
var _loading_progress: Array = []

var _load_already_requested: bool = false
var _load_already_finished: bool = false
var next_sequence: FrameworkNode

func _process(_delta: float) -> void:
	if _load_already_requested and not _load_already_finished:
		var result := ResourceLoader.load_threaded_get_status(next_scene, _loading_progress)
		if result == ResourceLoader.THREAD_LOAD_LOADED and _loading_progress[0] >= .9999999:
			instantiate_scene(ResourceLoader.load_threaded_get(next_scene))

func load_scene() -> void:
	if not _load_already_requested:
		_load_already_requested = true
		ResourceLoader.load_threaded_request(next_scene)

func instantiate_scene(scene: PackedScene) -> void:
	if _load_already_finished:
		return
	_load_already_finished = true
	next_sequence = scene.instantiate()
	next_sequence.process_mode = Node.PROCESS_MODE_DISABLED
	get_tree().root.add_child(next_sequence)
	next_sequence.close_to_finish.connect(get_parent().queue_free)

func start() -> void:
	if not next_sequence:
		instantiate_scene(ResourceLoader.load_threaded_get(next_scene))
	next_sequence.process_mode = Node.PROCESS_MODE_INHERIT
	next_sequence.start()
	queue_free()
