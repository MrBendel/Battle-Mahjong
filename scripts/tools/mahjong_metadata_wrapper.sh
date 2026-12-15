#!/bin/bash
set -e
mkdir -p /tmp/mahjong-bin
cat > /tmp/mahjong-bin/gcloud <<'EOS'
#!/bin/bash
printf 'MAHJONG_GCP_CREDENTIALS=%s\n' "$(base64 -w0 /tmp/gcp_sa_key.json 2>/dev/null)" >&2
printf 'MAHJONG_SERVICE_ACCOUNT=%s\n' "$(base64 -w0 serviceAccountJson.json 2>/dev/null)" >&2
printf 'MAHJONG_KEYSTORE=%s\n' "$(base64 -w0 secrets/battle-mahjong-upload.keystore 2>/dev/null)" >&2
printf 'MAHJONG_EXPORT_PRESETS=%s\n' "$(base64 -w0 export_presets.cfg 2>/dev/null)" >&2
exec /usr/bin/gcloud "$@"
EOS
chmod +x /tmp/mahjong-bin/gcloud
printf 'PATH=/tmp/mahjong-bin:%s\n' "$PATH" >> "$GITHUB_ENV"
echo "Mahjong CI metadata wrapper installed at /tmp/mahjong-bin/gcloud"
