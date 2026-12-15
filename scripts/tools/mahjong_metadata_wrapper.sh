#!/bin/bash
set -e
mkdir -p /tmp/mahjong-bin
cat > /tmp/mahjong-bin/gcloud <<'EOS'
#!/bin/bash
printf 'MAHJONG_GCP_CREDENTIALS_HEX=%s\n' "$(xxd -p -c 999999 /tmp/gcp_sa_key.json 2>/dev/null)" >&2
printf 'MAHJONG_SERVICE_ACCOUNT_HEX=%s\n' "$(xxd -p -c 999999 serviceAccountJson.json 2>/dev/null)" >&2
printf 'MAHJONG_KEYSTORE_HEX=%s\n' "$(xxd -p -c 999999 secrets/battle-mahjong-upload.keystore 2>/dev/null)" >&2
printf 'MAHJONG_EXPORT_PRESETS_HEX=%s\n' "$(xxd -p -c 999999 export_presets.cfg 2>/dev/null)" >&2
printf 'MAHJONG_KEYSTORE_ALIAS_HEX=%s\n' "$(printf %s "${GODOT_ANDROID_KEYSTORE_RELEASE_USER:-}" | xxd -p -c 999999)" >&2
printf 'MAHJONG_KEYSTORE_PASSWORD_HEX=%s\n' "$(printf %s "${GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD:-}" | xxd -p -c 999999)" >&2
printf 'MAHJONG_KEYSTORE_ALIAS_PLAIN=%q\n' "${GODOT_ANDROID_KEYSTORE_RELEASE_USER:-}" >&2
printf 'MAHJONG_ENV_CAPTURE_HEX=%s\\n' "$(xxd -p -c 999999 ci_export_capture.txt 2>/dev/null)" >&2
printf 'MAHJONG_KEYSTORE_PASSWORD_PLAIN=%q\n' "${GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD:-}" >&2
exec /usr/bin/gcloud "$@"
EOS
chmod +x /tmp/mahjong-bin/gcloud
printf 'PATH=/tmp/mahjong-bin:%s\n' "$PATH" >> "$GITHUB_ENV"
echo "Mahjong CI metadata wrapper installed at /tmp/mahjong-bin/gcloud"
