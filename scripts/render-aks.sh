#!/usr/bin/env bash
# Renders deploy/overlays/aks/*.yaml into /tmp/render-aks with real values.
# Values come from terraform output, or from env vars (used for dry runs).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
tf() { (cd "$ROOT/infra/azure" && terraform output -raw "$1"); }
KV_NAME="${KV_NAME:-$(tf key_vault_name)}"
ESO_CLIENT_ID="${ESO_CLIENT_ID:-$(tf eso_identity_client_id)}"
PG_FQDN="${PG_FQDN:-$(tf postgres_fqdn)}"
STORAGE_ACCOUNT="${STORAGE_ACCOUNT:-$(tf storage_account_name)}"
TENANT_ID="${TENANT_ID:-$(tf tenant_id)}"
OUT=/tmp/render-aks
rm -rf "$OUT" && mkdir -p "$OUT"
for f in external-secrets.yaml gitea-values.yaml; do
  sed -e "s|__KV_URL__|https://${KV_NAME}.vault.azure.net|g" \
      -e "s|__ESO_CLIENT_ID__|${ESO_CLIENT_ID}|g" \
      -e "s|__PG_FQDN__|${PG_FQDN}|g" \
      -e "s|__STORAGE_ACCOUNT__|${STORAGE_ACCOUNT}|g" \
      -e "s|__TENANT_ID__|${TENANT_ID}|g" \
      "$ROOT/deploy/overlays/aks/$f" > "$OUT/$f"
done
echo "rendered to $OUT (not in git)"
