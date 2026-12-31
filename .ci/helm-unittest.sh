#!/usr/bin/env bash
# Run helm-unittest in a container. Arguments are chart directories or
# helm-unittest flags.
set -o errexit
set -o nounset
set -o pipefail

HELM_UNITTEST_VER="${HELM_UNITTEST_VER:-4.3.0-1.2.1}"

# helm-unittest writes __snapshot__ into the mounted chart, so it must run as the
# checkout owner; that user has no home in the image, hence the cache override.
docker run \
    --rm \
    --interactive \
    --user "$(id -u):$(id -g)" \
    --env HELM_CACHE_HOME=/tmp/helm \
    --volume "$(pwd):/apps" \
    "helmunittest/helm-unittest:${HELM_UNITTEST_VER}" \
    "${@}"
