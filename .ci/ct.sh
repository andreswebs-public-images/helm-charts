#!/usr/bin/env bash
# Run chart-testing lint in a container. Extra arguments are passed to ct lint;
# with none, all charts are linted.
set -o errexit
set -o nounset
set -o pipefail

CT_VER="${CT_VER:-v3.14.0}"

if [ "${#}" -eq 0 ]; then
    set -- --all
fi

# The maintainer check reads the origin remote, but git refuses to read a repository
# owned by another user. The owner seen in the container varies by Docker host, so
# trust the mount instead of matching the user.
docker run \
    --rm \
    --tty \
    --env GIT_CONFIG_COUNT=1 \
    --env GIT_CONFIG_KEY_0=safe.directory \
    --env GIT_CONFIG_VALUE_0=/data \
    --workdir="/data" \
    --volume "$(pwd):/data" \
    "quay.io/helmpack/chart-testing:${CT_VER}" \
    ct lint --config .ci/ct/ct.yaml "${@}"
