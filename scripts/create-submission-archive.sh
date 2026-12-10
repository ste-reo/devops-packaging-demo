#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
JAR="$ROOT_DIR/target/devops-packaging-demo-1.0.0.jar"
ARCHIVE="$ROOT_DIR/devops-packaging-demo-submission.zip"

cd "$ROOT_DIR"
mvn clean package
scripts/verify-artifact.sh

rm -f "$ARCHIVE"
zip -r "$ARCHIVE" \
  README.md \
  CHANGELOG.md \
  pom.xml \
  .gitignore \
  src \
  scripts \
  config \
  evidence \
  target/devops-packaging-demo-1.0.0.jar

sha256sum "$ARCHIVE" > evidence/devops-packaging-demo-submission.zip.sha256

echo "Submission archive created: $ARCHIVE"
