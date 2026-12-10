# Local Nexus OSS Learning Exercise

This exercise publishes the Spring Boot JAR to a hosted Maven repository and
retrieves it with a fresh Maven client cache.

## 1. Start Nexus

```bash
docker compose -f nexus/docker-compose.yml up -d
```

Wait for Nexus to start:

```bash
curl --fail http://localhost:8081/
```

Open `http://localhost:8081/` and complete the initial administrator setup.
This learning environment uses Nexus hosted repositories named
`maven-releases` and `maven-snapshots`.

## 2. Configure credentials

The Maven settings file uses environment variables rather than storing a password
in the project:

```bash
export NEXUS_USERNAME=admin
export NEXUS_PASSWORD='<local-nexus-password>'
mvn clean package
mvn -s nexus/settings.xml deploy
```

Do not commit `NEXUS_PASSWORD` or Maven settings containing it.

## 3. Retrieve the artifact

Use a fresh local Maven cache to prove that Nexus retrieval works:

```bash
rm -rf /tmp/devops-m2-nexus-client
mvn -s nexus/settings.xml \
  -Dmaven.repo.local=/tmp/devops-m2-nexus-client \
  org.apache.maven.plugins:maven-dependency-plugin:3.11.0:get \
  -Dartifact=com.stereo:devops-packaging-demo:1.0.0 \
  -DremoteRepositories=nexus-releases::default::http://localhost:8081/repository/maven-releases/ \
  -Dtransitive=false
```

The retrieved JAR should be at:

```text
/tmp/devops-m2-nexus-client/com/stereo/devops-packaging-demo/1.0.0/devops-packaging-demo-1.0.0.jar
```

## 4. Verify the hosted repository

```bash
curl --fail \
  --user admin:<local-nexus-password> \
  'http://localhost:8081/service/rest/v1/search?repository=maven-releases&group=com.stereo&name=devops-packaging-demo&version=1.0.0'
```
