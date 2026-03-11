#!/bin/bash
set -euo pipefail

ORGANIZATION="${ORGANIZATION:?Environment variable ORGANIZATION is required}"
PAT="${PAT:?Environment variable PAT is required}"
RUNNER_NAME="${RUNNER_NAME:-$(hostname)}"
LABELS="${LABELS:-}"

# Request a registration token from the GitHub API
REG_TOKEN=$(curl -sX POST \
  -H "Authorization: token ${PAT}" \
  -H "Accept: application/vnd.github.v3+json" \
  "https://api.github.com/orgs/${ORGANIZATION}/actions/runners/registration-token" \
  | jq -r .token)

if [ -z "$REG_TOKEN" ] || [ "$REG_TOKEN" = "null" ]; then
  echo "ERROR: Failed to obtain a registration token. Check ORGANIZATION and PAT." >&2
  exit 1
fi

# Build label arguments
LABEL_ARGS=""
if [ -n "$LABELS" ]; then
  LABEL_ARGS="--labels ${LABELS}"
fi

# Configure the runner
./config.sh \
  --url "https://github.com/${ORGANIZATION}" \
  --token "${REG_TOKEN}" \
  --name "${RUNNER_NAME}" \
  --unattended \
  --replace \
  ${LABEL_ARGS}

# Cleanup function to deregister the runner on exit
cleanup() {
  echo "Removing runner..."
  ./config.sh remove --token "${REG_TOKEN}"
}
trap cleanup SIGTERM SIGINT EXIT

# Start the runner
./run.sh &
wait $!
