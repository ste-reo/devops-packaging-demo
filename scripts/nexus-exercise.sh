#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLIENT_CACHE="/tmp/devops-m2-nexus-client"
EVIDENCE_DIR="$ROOT_DIR/evidence/nexus"

if [[ -z "${NEXUS_USERNAME:-}" || -z "${NEXUS_PASSWORD:-}" ]]; then
  if [[ -f "$HOME/.config/nexus-learning.env" ]]; then
    set -a
    source "$HOME/.config/nexus-learning.env"
    set +a
    export NEXUS_USERNAME="${NEXUS_USERNAME:-admin}"
  else
    echo "Set NEXUS_USERNAME and NEXUS_PASSWORD, or create $HOME/.config/nexus-learning.env." >&2
    exit 1
  fi
fi

mkdir -p "$EVIDENCE_DIR"

cd "$ROOT_DIR"
mvn clean package
mvn -s nexus/settings.xml deploy

rm -rf "$CLIENT_CACHE"
mvn -s nexus/settings.xml \
  -Dmaven.repo.local="$CLIENT_CACHE" \
  org.apache.maven.plugins:maven-dependency-plugin:3.11.0:get \
  -Dartifact=com.stereo:devops-packaging-demo:1.0.0 \
  -DremoteRepositories=nexus-releases::default::http://localhost:8081/repository/maven-releases/ \
  -Dtransitive=false

RETRIEVED_JAR="$CLIENT_CACHE/com/stereo/devops-packaging-demo/1.0.0/devops-packaging-demo-1.0.0.jar"
test -f "$RETRIEVED_JAR"

curl --fail \
  --user "$NEXUS_USERNAME:$NEXUS_PASSWORD" \
  'http://localhost:8081/service/rest/v1/search?repository=maven-releases&group=com.stereo&name=devops-packaging-demo&version=1.0.0' \
  > "$EVIDENCE_DIR/nexus-search.json"

{
  echo "POM HTTP:"
  curl --silent --show-error --output /dev/null --write-out '  status=%{http_code} bytes=%{size_download}\n' \
    --user "$NEXUS_USERNAME:$NEXUS_PASSWORD" \
    'http://localhost:8081/repository/maven-releases/com/stereo/devops-packaging-demo/1.0.0/devops-packaging-demo-1.0.0.pom'
  echo "JAR HTTP:"
  curl --silent --show-error --output /dev/null --write-out '  status=%{http_code} bytes=%{size_download}\n' \
    --user "$NEXUS_USERNAME:$NEXUS_PASSWORD" \
    'http://localhost:8081/repository/maven-releases/com/stereo/devops-packaging-demo/1.0.0/devops-packaging-demo-1.0.0.jar'
} > "$EVIDENCE_DIR/nexus-http-verification.txt"

sha256sum "$RETRIEVED_JAR" > "$EVIDENCE_DIR/retrieved-jar.sha256"
cp "$RETRIEVED_JAR" "$EVIDENCE_DIR/devops-packaging-demo-1.0.0.jar"

echo "Nexus deploy and retrieval verified."
echo "Evidence: $EVIDENCE_DIR"
