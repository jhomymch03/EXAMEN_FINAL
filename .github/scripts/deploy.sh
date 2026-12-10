#!/usr/bin/env bash
set -euo pipefail

: "${DOCKER_IMAGE:?Missing DOCKER_IMAGE}"
: "${DOCKERHUB_USERNAME:?Missing DOCKERHUB_USERNAME}"
: "${DOCKERHUB_TOKEN:?Missing DOCKERHUB_TOKEN}"
: "${COMMIT_SHA:?Missing COMMIT_SHA}"
: "${OCI_HOST:?Missing OCI_HOST}"
: "${OCI_USER:?Missing OCI_USER}"
: "${OCI_SSH_KEY:?Missing OCI_SSH_KEY}"
: "${OCI_KNOWN_HOSTS:?Missing OCI_KNOWN_HOSTS}"
: "${RUNNER_TEMP:?Missing RUNNER_TEMP}"

[[ "$DOCKER_IMAGE" =~ ^[a-z0-9][a-z0-9._-]*/[a-z0-9][a-z0-9._-]*$ ]]
[[ "$DOCKERHUB_USERNAME" =~ ^[a-z0-9][a-z0-9_-]*$ ]]
[[ "$COMMIT_SHA" =~ ^[a-f0-9]{40}$ ]]
[[ "$OCI_HOST" =~ ^[0-9.]+$ ]]
[[ "$OCI_USER" =~ ^[a-z_][a-z0-9_-]*$ ]]

ssh_dir="$(mktemp -d "$RUNNER_TEMP/tdc13-ssh.XXXXXX")"
trap 'rm -rf -- "$ssh_dir"' EXIT
printf '%s\n' "$OCI_SSH_KEY" > "$ssh_dir/key"
printf '%s\n' "$OCI_KNOWN_HOSTS" > "$ssh_dir/known_hosts"
chmod 600 "$ssh_dir/key" "$ssh_dir/known_hosts"
ssh_options=(-i "$ssh_dir/key" -o BatchMode=yes -o IdentitiesOnly=yes
  -o StrictHostKeyChecking=yes -o "UserKnownHostsFile=$ssh_dir/known_hosts"
  -o ConnectTimeout=20)
target="$OCI_USER@$OCI_HOST"

ssh "${ssh_options[@]}" "$target" 'sudo cloud-init status --wait'
scp "${ssh_options[@]}" compose.deploy.yaml "$target:/opt/tdc13/compose.yaml"
printf '%s' "$DOCKERHUB_TOKEN" |
  ssh "${ssh_options[@]}" "$target" "sudo docker login --username '$DOCKERHUB_USERNAME' --password-stdin"

ssh "${ssh_options[@]}" "$target" "bash -s -- '$DOCKER_IMAGE' 'sha-$COMMIT_SHA'" <<'REMOTE'
set -euo pipefail
trap 'sudo docker logout >/dev/null 2>&1 || true' EXIT
cd /opt/tdc13
export DOCKER_IMAGE="$1" IMAGE_TAG="$2" APP_PORT=80
sudo env DOCKER_IMAGE="$DOCKER_IMAGE" IMAGE_TAG="$IMAGE_TAG" APP_PORT="$APP_PORT"   docker compose -f compose.yaml pull
sudo env DOCKER_IMAGE="$DOCKER_IMAGE" IMAGE_TAG="$IMAGE_TAG" APP_PORT="$APP_PORT"   docker compose -f compose.yaml up -d --wait --wait-timeout 90 --remove-orphans
test "$(curl --fail --silent http://127.0.0.1/health)" = "ok"
sudo env DOCKER_IMAGE="$DOCKER_IMAGE" IMAGE_TAG="$IMAGE_TAG" APP_PORT="$APP_PORT"   docker compose -f compose.yaml ps
REMOTE

test "$(curl --fail --silent --retry 6 --retry-delay 5 --retry-all-errors --max-time 20 "http://$OCI_HOST/health")" = "ok"
curl --fail --silent --max-time 20 "http://$OCI_HOST/" | grep -q 'TDC-13 | React en la nube'
{
  echo "### Despliegue OCI completado"
  echo "- Página pública: http://$OCI_HOST"
  echo "- Healthcheck público: http://$OCI_HOST/health"
  echo "- Commit desplegado: $COMMIT_SHA"
  echo "- Imagen: $DOCKER_IMAGE:sha-$COMMIT_SHA"
  echo "- Pruebas, publicación y despliegue verificados."
} >> "$GITHUB_STEP_SUMMARY"
