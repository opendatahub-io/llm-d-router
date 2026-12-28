#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "usage: $0 IMAGE_NAME DOCKERFILE" >&2
  exit 1
fi

image_name="$1"
dockerfile="$2"
image_tag="local/${image_name}:pr"
workdir="$(mktemp -d)"
trap 'rm -rf "$workdir"' EXIT

echo "Building $image_name from $dockerfile"
docker buildx build \
  --platform linux/amd64 \
  --build-arg "COMMIT_SHA=${COMMIT_SHA:-unknown}" \
  --build-arg "BUILD_REF=${BUILD_REF:-local}" \
  --file "$dockerfile" \
  --tag "$image_tag" \
  --load \
  .

echo "Checking $image_name image user"
user="$(docker image inspect "$image_tag" --format '{{.Config.User}}')"
if [ "$user" != "65532:65532" ]; then
  echo "$image_name image user is '$user', expected '65532:65532'" >&2
  exit 1
fi

echo "Checking $image_name entrypoint help output"
if ! docker run --rm "$image_tag" --help >"$workdir/help.txt" 2>&1; then
  echo "$image_name --help exited non-zero" >&2
  exit 1
fi
if [ ! -s "$workdir/help.txt" ]; then
  echo "$image_name --help produced no output" >&2
  exit 1
fi

echo "$image_name build validation passed"
