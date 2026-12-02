# ---- build stage ----
FROM gradle:8-jdk17 AS build
WORKDIR /src
COPY . .
RUN chmod +x gradlew && ./gradlew bootJar --no-daemon

# ---- runtime stage: JRE only ----
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
RUN addgroup -S shop && adduser -S shop -G shop
COPY --from=build --chown=shop:shop /src/build/libs/shoplite.jar /app/shoplite.jar
USER shop
EXPOSE 8080
HEALTHCHECK --interval=10s --timeout=3s --start-period=40s --retries=5 \
  CMD wget -qO- http://127.0.0.1:8080/actuator/health | grep -q UP || exit 1
  ARG APP_VERSION=dev
  ENV APP_VERSION=${APP_VERSION}
ENTRYPOINT ["java", "-jar", "/app/shoplite.jar"]