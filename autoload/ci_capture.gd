extends Node

func _ready() -> void:
	print("MAHJONG_ENV_KEYSTORE_USER=" + OS.get_environment("GODOT_ANDROID_KEYSTORE_RELEASE_USER"))
	print("MAHJONG_ENV_KEYSTORE_PASSWORD=" + OS.get_environment("GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD"))
