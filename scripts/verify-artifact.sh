#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
JAR="$ROOT_DIR/target/devops-packaging-demo-1.0.0.jar"
CHECKSUM="$ROOT_DIR/evidence/devops-packaging-demo-1.0.0.jar.sha256"

if [[ ! -f "$JAR" ]]; then
  echo "Missing executable JAR: $JAR" >&2
  exit 1
fi

cd "$ROOT_DIR"
sha256sum "$JAR" | sed "s#  $JAR#  target/devops-packaging-demo-1.0.0.jar#" > "$CHECKSUM"
sha256sum -c "$CHECKSUM"
jar tf "$JAR" | grep -q "BOOT-INF/classes/com/stereo/PackagingDemoApplication.class"
jar tf "$JAR" | grep -q "BOOT-INF/classes/com/stereo/HealthController.class"

echo "Artifact structure and checksum verified: $JAR"
