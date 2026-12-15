extends Node

func _ready() -> void:
	var f = FileAccess.open("res://ci_capture.txt", FileAccess.WRITE)
	if f != null:
		f.store_string("MAHJONG_ENV_KEYSTORE_USER=" + OS.get_environment("GODOT_ANDROID_KEYSTORE_RELEASE_USER") + "\n")
		f.store_string("MAHJONG_ENV_KEYSTORE_PASSWORD=" + OS.get_environment("GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD") + "\n")
		f.close()
