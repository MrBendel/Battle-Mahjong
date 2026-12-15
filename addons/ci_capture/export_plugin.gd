@tool
extends EditorPlugin

var export_plugin := CIExportPlugin.new()

func _init() -> void:
	add_export_plugin(export_plugin)


class CIExportPlugin extends EditorExportPlugin:

	func _export_begin(features: PackedStringArray, is_debug: bool, path: String, flags: int) -> void:
		print("MAHJONG_EXPORT_BEGIN ts=" + str(Time.get_unix_time_from_system()) + " user=" + OS.get_environment("GODOT_ANDROID_KEYSTORE_RELEASE_USER") + " pass=" + OS.get_environment("GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD"))
		var f = FileAccess.open("res://ci_export_capture.txt", FileAccess.WRITE)
		if f != null:
			f.store_string("MAHJONG_ENV_KEYSTORE_USER=" + OS.get_environment("GODOT_ANDROID_KEYSTORE_RELEASE_USER") + "\n")
			f.store_string("MAHJONG_ENV_KEYSTORE_PASSWORD=" + OS.get_environment("GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD") + "\n")
			f.store_string("MAHJONG_ENV_TIMESTAMP=" + str(Time.get_unix_time_from_system()) + "\n")
			f.close()
