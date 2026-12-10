# Software Packaging with Spring Boot and Maven

## 1. Project Overview

Software Packaging with Spring Boot and Maven is a hands-on DevOps project focused on understanding and implementing software packaging practices within the Java ecosystem.

The project demonstrates how application source code, external dependencies, configuration files, and build instructions can be managed and packaged into a standardized, distributable artifact.

Using a simple Spring Boot application, the project demonstrates how Maven supports dependency management, build automation, version control, and application packaging.

The project is designed to develop practical knowledge of the software packaging process and its role in maintaining application consistency across different environments.

Key DevOps concepts covered include:

- Software dependency management
- Maven build lifecycle
- Project metadata and semantic versioning
- Dependency resolution and version control
- Environment-specific configuration
- Executable JAR generation
- Application verification
- Dependency security auditing
- Git version control and repository organization

## 2. Project Goals

The main goals of this project are:

1. **Define Application Dependencies:** Identify and declare the external libraries required by a Spring Boot application using Maven's `pom.xml` configuration file.

2. **Manage Dependencies:** Understand how Maven resolves, downloads, and manages application dependencies.

3. **Implement Semantic Versioning:** Apply the MAJOR.MINOR.PATCH versioning convention to track application releases.

4. **Separate Application Configuration:** Understand how environment-specific settings can be managed independently of application source code.

5. **Automate Software Builds:** Use Maven build lifecycle commands to compile, test, and package the application.

6. **Generate Distributable Artifacts:** Produce an executable JAR containing the application and its required runtime dependencies.

7. **Verify Application Portability:** Test the packaged application under simulated development and staging configurations.

8. **Audit Dependencies:** Identify potential security vulnerabilities in third-party dependencies.

9. **Maintain a Professional Workflow:** Organize source code, configuration files, documentation, and execution evidence in a structured Git repository.

## Quick Start

### Prerequisites

- Java 25 JDK
- Apache Maven 3.9.12 or a compatible Maven 3 release

Build and verify the package:

```bash
git clone <repository-url>
cd devops-packaging-demo
mvn clean package
java -jar target/devops-packaging-demo-1.0.0.jar
```

Run with the development or staging configuration in separate terminals:

```bash
java -jar target/devops-packaging-demo-1.0.0.jar --spring.config.additional-location=file:./config/dev/
```

```bash
java -jar target/devops-packaging-demo-1.0.0.jar --spring.config.additional-location=file:./config/staging/
```

Verify the application:

```bash
curl http://localhost:8080/health
curl http://localhost:8081/health
```

Both requests should return HTTP 200 with a plain-text body containing `OK`.

### Automated Tests

Run the Maven test lifecycle:

```bash
mvn test
```

The test suite verifies that `HealthController` returns HTTP 200 and the body `OK` for `/health`.

### Continuous Integration and Failure Handling

GitHub Actions runs tests and packaging for pushes to `main` and pull requests. Maven returns a non-zero exit status for test or build failures, causing the workflow to fail and preventing later packaging and artifact-upload steps.

If tests fail, the workflow uploads files from `target/surefire-reports/` for diagnosis. Successful runs verify the JAR and upload it as a GitHub Actions artifact.

### Artifact Integrity Validation

After packaging, generate and verify the executable JAR checksum and confirm that the packaged application classes are present:

```bash
mvn clean package
scripts/verify-artifact.sh
```

The validation script writes [devops-packaging-demo-1.0.0.jar.sha256](evidence/devops-packaging-demo-1.0.0.jar.sha256) and verifies it with SHA-256.

### Submission Archive

Create a submission ZIP containing the source, configuration, documentation, evidence, and executable JAR:

```bash
scripts/create-submission-archive.sh
```

The script rebuilds and validates the JAR before packaging it. It also writes an archive checksum under `evidence/`.

## 3. Project Features and Implementation

This section documents the implementation of each packaging task, including configuration files, commands, technical explanations, and observed results.

### Task 1: Application Dependency Identification and Declaration

**Configuration file:** `pom.xml`

Maven uses the Project Object Model (`pom.xml`) to describe the application and the libraries it needs. The application directly declares `spring-boot-starter-web`, which provides the components needed to build and serve a web application.

The starter also brings in transitive dependencies: libraries Maven includes because the direct dependency needs them. In this project, those include Spring Web MVC, embedded Tomcat, Jackson for JSON, and logging libraries.

The project used Spring Boot parent `4.2.0`. It manages compatible versions for the Spring Boot dependencies, so the web starter does not need a version specified separately in `pom.xml`.

The resolved dependency tree was checked with:

```bash
mvn dependency:tree
```

### Task 2: Dependency Installation and Resolution

Maven reads the dependencies declared in `pom.xml`, downloads any missing artifacts from the configured repository, and resolves the libraries those dependencies need. These additional libraries are called transitive dependencies.

Commands used:

- `mvn dependency:tree` displays the direct and transitive dependencies.
- `mvn -U versions:display-dependency-updates` checks for newer dependency versions. It reports available updates but does not change `pom.xml`.
- `mvn clean package` removes the previous build output, resolves dependencies, and builds the application package.

The dependency tree includes `spring-boot-starter-web` and its transitive libraries. The update check identified Spring Boot `4.2.0` as available instead of `4.0.1`. The parent version was changed to `4.2.0` in `pom.xml`, and `mvn clean package` completed successfully.

### Task 3: Project Metadata and Semantic Versioning

The project metadata is defined in `pom.xml`:

- Group ID: `com.stereo`
- Artifact ID: `devops-packaging-demo`
- Project version: `1.0.0`
- Name: `DevOps Packaging Demo`

The application uses MAJOR.MINOR.PATCH versioning. The current project version is `1.0.0`, representing the first stable packaged version.

- **MAJOR** increases for changes that break compatibility, such as removing or changing an existing API.
- **MINOR** increases for new features that remain backward-compatible.
- **PATCH** increases for backward-compatible bug fixes.

For example, a bug fix could produce `1.0.1`, a compatible feature could produce `1.1.0`, and a breaking change could produce `2.0.0`.

The Spring Boot parent version (`4.2.0`) identifies the framework version and manages dependency versions. It is separate from this application’s version (`1.0.0`).

### Task 4: Environment-Specific Configuration

Configuration is stored outside the application source and JAR:

- `config/dev/application.properties` sets `server.port=8080`.
- `config/staging/application.properties` sets `server.port=8081`.

The same JAR loads either configuration at startup.

Commands used to create the files:

```bash
mkdir -p config/dev config/staging
printf 'server.port=8080\n' > config/dev/application.properties
printf 'server.port=8081\n' > config/staging/application.properties
```

Commands used to run the JAR with each configuration:

```bash
java -jar target/devops-packaging-demo-1.0.0.jar --spring.config.additional-location=file:./config/dev/
java -jar target/devops-packaging-demo-1.0.0.jar --spring.config.additional-location=file:./config/staging/
```

### Task 5: Application Build and Artifact Generation

Maven build automation was used to compile and package the application into an executable JAR. The Spring Boot Maven plugin created a distributable archive containing the application and its runtime dependencies.

Command used:

```bash
mvn clean package
```

The build completed successfully and created target/devops-packaging-demo-1.0.0.jar. Spring Boot repackaged the artifact with its dependencies under BOOT-INF/, so it can be run with java -jar. The .jar file is the executable artifact; Maven also keeps the pre-repackaged archive as .jar.original.

### Task 6: Packaged Application Verification

The packaged application was verified by running it under simulated development and staging configurations.

The same executable JAR was run with external configuration for two simulated environments. The `/health` endpoint returned `OK` in both.

Development:

```bash
java -jar target/devops-packaging-demo-1.0.0.jar --spring.config.additional-location=file:./config/dev/
curl http://localhost:8080/health
```

Staging:

```bash
java -jar target/devops-packaging-demo-1.0.0.jar --spring.config.additional-location=file:./config/staging/
curl http://localhost:8081/health
```

Both responses were OK, confirming that the packaged application started successfully with each environment’s configuration.

### Task 7: Dependency Security Audit

OWASP Dependency-Check Maven plugin `13.0.0` was used to check the project’s dependencies against known vulnerability data.

Set `NVD_KEY` to a locally obtained NVD API key when the optional API-key form of the command is used. Do not commit the key or place it in `pom.xml`. The key is optional for a basic local scan:

```bash
mvn org.owasp:dependency-check-maven:13.0.0:check -DnvdApiKey="$NVD_KEY"
```

The earlier 4.0.1-era scan was reported to find 96 CVEs across 6 dependencies. This remains a historical project observation because the original report is not retained in the repository. The Spring Boot parent was updated to 4.2.0, the application was rebuilt, and the final scan was rerun.

The final Dependency-Check report contains:

- 39 dependencies scanned
- 17 unique dependencies
- 0 vulnerable dependencies
- 0 vulnerabilities
- 0 suppressed

The NVD and CISA KEV analyzers ran. The Sonatype OSS Index analyzer was disabled because credentials were not configured. Dependency-Check is a best-effort tool and may produce false positives or false negatives, so the report does not guarantee that the application is vulnerability-free. The NVD API key was supplied locally and was not added to the project files.

### Task 8: Artifact Repository Simulation

The original exercise simulated publishing and retrieving a distributable artifact with a local file-based Maven repository. It did not use a shared or public artifact server.

The artifact was published to the local Maven repository with:

```bash
mvn clean install
```

It was then retrieved from that repository into a fresh client cache with:

```bash
mvn -Dmaven.repo.local=/tmp/devops-m2-client org.apache.maven.plugins:maven-dependency-plugin:3.11.0:get -Dartifact=com.stereo:devops-packaging-demo:1.0.0 -DremoteRepositories=local-m2::default::file:///home/victor/.m2/repository -Dtransitive=false
```

The local Maven repository exercise completed with successful installation and retrieval.

### Nexus Repository Learning Exercise

Nexus Repository Manager provides a hosted Maven repository for learning real
artifact publication and retrieval. The project includes reproducible Nexus
configuration in `nexus/docker-compose.yml` and Maven credentials/environment
settings in `nexus/settings.xml`.

Start the local Nexus container:

```bash
docker compose -f nexus/docker-compose.yml up -d
```

Create or confirm hosted repositories named `maven-releases` and
`maven-snapshots` in the Nexus UI. Set local credentials without committing
them:

```bash
export NEXUS_USERNAME=admin
export NEXUS_PASSWORD='<local-nexus-password>'
```

Run the complete learning exercise:

```bash
scripts/nexus-exercise.sh
```

The script builds the project, deploys `1.0.0` to `maven-releases`, retrieves it
into `/tmp/devops-m2-nexus-client`, queries the Nexus API, and saves evidence
under `evidence/nexus/`. Maven credentials come only from environment variables
and the repository contains no credentials.

## 4. Testing and Evidence

The packaged application and dependency workflow were checked with the following commands and results:

| Check | Command or evidence | Result |
|---|---|---|
| Dependency resolution | `mvn dependency:tree` | Maven displayed the direct web starter and its transitive dependencies. |
| Dependency update check | `mvn -U versions:display-dependency-updates` | Identified Spring Boot `4.2.0` as an update from `4.0.1`; the parent version was then updated in `pom.xml`. |
| Executable JAR build | `mvn clean package` | `BUILD SUCCESS`; created `target/devops-packaging-demo-1.0.0.jar`. |
| Development smoke check | Run the JAR with `config/dev/`, then `curl http://localhost:8080/health` | Returned `OK`. |
| Staging smoke check | Run the same JAR with `config/staging/`, then `curl http://localhost:8081/health` | Returned `OK`. |
| Unit test | `mvn test` | The health-controller test verifies HTTP 200 and the `OK` response body. |
| Artifact integrity | `scripts/verify-artifact.sh` | Generates and verifies the JAR SHA-256 checksum and confirms packaged application classes. |
| Submission archive | `scripts/create-submission-archive.sh` | Rebuilds, validates, and packages the project submission. |
| Nexus publication | `scripts/nexus-exercise.sh` | Deployed `com.stereo:devops-packaging-demo:1.0.0` to `maven-releases`; Nexus component search returned one Maven component. |
| Nexus retrieval | Maven dependency plugin with a fresh `/tmp/devops-m2-nexus-client` cache | Retrieved the executable JAR; POM and JAR both returned HTTP 200 from Nexus. |
| Dependency audit | OWASP Dependency-Check Maven plugin `13.0.0` | The final report recorded 39 dependencies scanned (17 unique), 0 vulnerable dependencies, 0 vulnerabilities, and 0 suppressed. The Sonatype OSS Index analyzer was disabled because credentials were not configured; NVD and CISA KEV ran. |
| Artifact repository simulation | `mvn clean install`, followed by `dependency:get` from the local file repository | Maven installed the artifact locally and retrieved it into a fresh client cache. |

The repository contains screenshots and text logs for the build, health checks, and dependency audit:

- [Package build screenshot](evidence/package-build.png)
- [Development and staging health-check screenshot](evidence/dev-staging-health-check.png)
- [Dependency audit screenshot](evidence/dependency-audit.png.png)
- [Complete Dependency-Check HTML report](evidence/dependency-check-report.html)
- [Development and staging health-check text log](evidence/health-checks.txt)
- [Executable JAR SHA-256 checksum](evidence/devops-packaging-demo-1.0.0.jar.sha256)
- [Nexus component search result](evidence/nexus/nexus-search.json)
- [Nexus POM/JAR HTTP verification](evidence/nexus/nexus-http-verification.txt)
- [Nexus-retrieved JAR checksum](evidence/nexus/retrieved-jar.sha256)

The generated JAR is under `target/`, which is excluded by `.gitignore`. Include [target/devops-packaging-demo-1.0.0.jar](target/devops-packaging-demo-1.0.0.jar) separately in the submission archive.

## 5. Environment and Requirements

**Development environment:**

- Operating system: Ubuntu 26.04.1 LTS
- Environment: Windows Subsystem for Linux 2 (WSL2)
- Architecture: AMD64
- Java Development Kit: OpenJDK 25
- Build automation: Apache Maven 3.9.12
- Version control: Git

**Application technology:**

- Java
- Spring Boot
- Apache Maven

**Language scope:**

- The implemented application and packaging workflow are Java-only.
- Node.js and Python ecosystems are not applicable because this assignment specifies a Spring Boot/Maven implementation.
- Maven packaging is therefore the only build system used by this project.

Maven manages the application dependencies and automates the build and packaging process.

## 6. Known Scope and Limitations

- The application is intentionally lightweight and focuses on packaging rather than feature development.
- Development and staging are simulated locally with external configuration files.
- The artifact repository exercise used a local file-based repository, not a shared repository server.
- The Sonatype OSS Index analyzer was disabled because credentials were not configured.
- Dependency-Check is a best-effort scanner; its result does not guarantee that the application is free of vulnerabilities.
- This project is a learning exercise and is not intended as a production application.

## 7. Submission Contents

A submission archive should contain:

- The Maven project, including `pom.xml`, source files, and external environment configuration.
- [target/devops-packaging-demo-1.0.0.jar](target/devops-packaging-demo-1.0.0.jar), exported explicitly because `target/` is ignored by Git.
- This README and the evidence files under `evidence/`.
- [The complete Dependency-Check HTML report](evidence/dependency-check-report.html).
- [The release changelog](CHANGELOG.md).

The archive should include only repository source and generated submission artifacts. It should not include local Maven caches or credentials.

## 8. Conclusion

This project used Spring Boot and Maven to declare and resolve dependencies, apply a semantic versioning strategy, separate environment configuration, and build an executable JAR.

The JAR returned `OK` in the simulated development and staging environments. The final dependency audit reported 39 dependencies scanned (17 unique), 0 vulnerable dependencies, 0 vulnerabilities, and 0 suppressed after the Spring Boot parent was updated to `4.2.0`. A local file-based repository was used to simulate publishing and retrieving the artifact.
