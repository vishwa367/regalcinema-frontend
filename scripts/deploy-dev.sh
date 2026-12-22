#!/usr/bin/env bash
set -Eeuo pipefail

image=${1:?Image digest reference required}
registry=${2:?ACR login server required}
[[ "$registry" =~ ^[a-z0-9-]+[.]azurecr[.]io$ ]]
[[ "$image" == "$registry/regalcinema-frontend@"* ]]
[[ "${image#*@}" =~ ^sha256:[a-f0-9]{64}$ ]]

if ! cloud-init status --wait; then
  printf 'Cloud-init reported errors. Checking the required runtime services.\n' >&2
fi
command -v curl jq docker >/dev/null
if ! systemctl is-active --quiet docker; then
  echo 'Docker must be active before deploying.' >&2
  exit 1
fi
exec 9>/run/lock/regalcinema-deploy.lock
flock -n 9

name=regalcinema-frontend
candidate=$name-candidate
previous=$name-previous
if docker container inspect "$previous" >/dev/null 2>&1; then
  echo "Resolve the interrupted deployment before retrying." >&2
  exit 1
fi
docker_config=$(mktemp -d)
export DOCKER_CONFIG="$docker_config"

cleanup() {
  result=$?
  docker rm -f "$candidate" >/dev/null 2>&1 || true
  if (( result != 0 )) && docker container inspect "$previous" >/dev/null 2>&1; then
    docker rm -f "$name" >/dev/null 2>&1 || true
    docker rename "$previous" "$name"
    docker start "$name" >/dev/null
  fi
  rm -rf "$docker_config"
  exit "$result"
}
trap cleanup EXIT

token_url='http://169.254.169.254/metadata/identity/oauth2/token'
aad_token=$(curl --noproxy '*' -fsS --retry 5 --get -H 'Metadata: true'   --data-urlencode 'api-version=2018-02-01'   --data-urlencode 'resource=https://containerregistry.azure.net' "$token_url" |
  jq -er .access_token)
printf '%s' "$aad_token" |
  curl -fsS --retry 5 --data-urlencode 'grant_type=access_token'     --data-urlencode "service=$registry" --data-urlencode 'access_token@-'     "https://$registry/oauth2/exchange" |
  jq -er .refresh_token |
  docker login "$registry" --username 00000000-0000-0000-0000-000000000000 --password-stdin >/dev/null
unset aad_token
docker pull "$image" >/dev/null

smoke_test() {
  curl -fsS --retry 10 --retry-all-errors --retry-delay 1 "$1" >/dev/null
}

docker rm -f "$candidate" >/dev/null 2>&1 || true
docker run -d --name "$candidate" -p 127.0.0.1::80 "$image" >/dev/null
candidate_address=$(docker port "$candidate" 80/tcp)
smoke_test "http://$candidate_address/"
docker rm -f "$candidate" >/dev/null

if docker container inspect "$name" >/dev/null 2>&1; then
  docker rename "$name" "$previous"
  docker stop "$previous" >/dev/null
fi
docker run -d --restart unless-stopped --name "$name" -p 80:80 "$image" >/dev/null
if ! smoke_test http://127.0.0.1/; then
  docker rm -f "$name" >/dev/null
  exit 1
fi
docker rm "$previous" >/dev/null 2>&1 || true
printf 'Deployment healthy: %s\n' "$image"
