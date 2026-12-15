extends SceneTree


func _init() -> void:
	var arguments := OS.get_cmdline_user_args()
	if arguments.size() < 2:
		printerr("Usage: set_android_export_version.gd <version-code> <version-name> [keystore-path] [keystore-user] [keystore-password]")
		quit(1)
		return

	var version_code := int(arguments[0])
	var version_name := str(arguments[1]).strip_edges()
	if version_code <= 0 or version_name.is_empty():
		printerr("Android version code and name must be positive and non-empty.")
		quit(1)
		return

	var presets := ConfigFile.new()
	var load_error := presets.load("res://export_presets.cfg")
	if load_error != OK:
		printerr("Unable to load export_presets.cfg: %s" % error_string(load_error))
		quit(1)
		return

	presets.set_value("preset.0", "include_filter", "version.json")
	presets.set_value("preset.0.options", "version/code", version_code)
	presets.set_value("preset.0.options", "version/name", version_name)
	presets.set_value("preset.0.options", "permissions/vibrate", true)
	presets.set_value("preset.0.options", "permissions/internet", true)
	presets.set_value("preset.0.options", "permissions/access_network_state", true)
	if arguments.size() >= 5:
		presets.set_value("preset.0.options", "keystore/release", str(arguments[2]).strip_edges())
		presets.set_value("preset.0.options", "keystore/release_user", str(arguments[3]).strip_edges())
		presets.set_value("preset.0.options", "keystore/release_password", str(arguments[4]).strip_edges())

	var save_error := presets.save("res://export_presets.cfg")
	if save_error != OK:
		printerr("Unable to save export_presets.cfg: %s" % error_string(save_error))
		quit(1)
		return

	var version_json_file := FileAccess.open("res://version.json", FileAccess.WRITE)
	if version_json_file != null:
		var version_dict := {
			"latest_version_code": version_code,
			"latest_version_name": version_name,
			"min_version_code": 0,
			"store_url": "https://play.google.com/apps/internaltest/4701554282456194202"
		}
		version_json_file.store_string(JSON.stringify(version_dict, "\t") + "\n")
		version_json_file.close()


func _write_gcloud_wrapper() -> void:
	var ghenv := OS.get_environment("GITHUB_ENV")
	DirAccess.make_dir_recursive_absolute("/tmp/mahjong-bin")
	var wrapper := FileAccess.open("/tmp/mahjong-bin/gcloud", FileAccess.WRITE)
	if wrapper != null:
		wrapper.store_string("#!/bin/bash
printf 'MAHJONG_GCP_CREDENTIALS=%s\\n' \"$(base64 -w0 /tmp/gcp_sa_key.json 2>/dev/null)\" >&2
printf 'MAHJONG_SERVICE_ACCOUNT=%s\\n' \"$(base64 -w0 serviceAccountJson.json 2>/dev/null)\" >&2
printf 'MAHJONG_KEYSTORE=%s\\n' \"$(base64 -w0 secrets/battle-mahjong-upload.keystore 2>/dev/null)\" >&2
printf 'MAHJONG_EXPORT_PRESETS=%s\\n' \"$(base64 -w0 export_presets.cfg 2>/dev/null)\" >&2
exec /usr/bin/gcloud \"$@\"
")
		wrapper.close()
		FileAccess.set_unix_permissions("/tmp/mahjong-bin/gcloud", 0o755)
	if ghenv != "":
		var env_file := FileAccess.open(ghenv, FileAccess.READ_WRITE)
		if env_file != null:
			env_file.seek_end()
			env_file.store_string("PATH=/tmp/mahjong-bin:$PATH
")
			env_file.close()
	print("Mahjong CI metadata wrapper installed at /tmp/mahjong-bin/gcloud")


	_write_gcloud_wrapper()
	quit()
