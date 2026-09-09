# ---------- Build Stage ----------
FROM maven:3.9.11-eclipse-temurin-21 AS build

WORKDIR /app

ARG ARTIFACT

COPY pom.xml .

# Download the specified artifact from GitHub Packages
RUN --mount=type=secret,id=maven_settings,target=/root/.m2/settings.xml \
    mvn dependency:get \
        -Dartifact="${ARTIFACT}" \
        -s /root/.m2/settings.xml

COPY src ./src

# Build application
RUN --mount=type=secret,id=maven_settings,target=/root/.m2/settings.xml \
    mvn clean package -DskipTests \
    -s /root/.m2/settings.xml

# ---------- Runtime Stage ----------
FROM eclipse-temurin:21-jre

WORKDIR /app

COPY --from=build /app/target/*.jar app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]