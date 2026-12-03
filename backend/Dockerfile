# Build context: backend/
FROM gradle:jdk21 AS build
WORKDIR /src
COPY settings.gradle.kts build.gradle.kts ./
RUN gradle dependencies --no-daemon -q > /dev/null || true
COPY src ./src
RUN gradle bootJar --no-daemon -x test \
 && java -Djarmode=tools -jar build/libs/ticketing-*.jar extract --layers --launcher --destination /extracted

FROM eclipse-temurin:21-jre AS runtime
LABEL org.opencontainers.image.source="https://github.com/prabhav001/ticketing"
RUN useradd --uid 10001 --create-home app
WORKDIR /app
COPY --from=build --chown=10001:10001 /extracted/dependencies/ ./
COPY --from=build --chown=10001:10001 /extracted/spring-boot-loader/ ./
COPY --from=build --chown=10001:10001 /extracted/snapshot-dependencies/ ./
COPY --from=build --chown=10001:10001 /extracted/application/ ./
USER 10001
EXPOSE 8080
ENV JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=75"
ENTRYPOINT ["java", "org.springframework.boot.loader.launch.JarLauncher"]
