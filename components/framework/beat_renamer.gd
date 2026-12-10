@tool
class_name BeatRenamer
extends FrameworkNode

var counter := 1

@export_tool_button("rename")
var rename := _rename

func _rename() -> void:
	if not Engine.is_editor_hint():
		return
	counter = 1
	for item in get_parent().get_children():
		if item is Beat:
			item.name = "Beat%d" % counter
			counter += 1
