# ---------- Build Stage ----------
FROM maven:3.9.11-eclipse-temurin-21 AS build

WORKDIR /app

# Copy Maven configuration first
COPY settings.xml .
COPY pom.xml .

# Download dependencies
RUN mvn dependency:go-offline -s settings.xml

# Copy source
COPY src ./src

# Build application
RUN mvn clean package -DskipTests -s settings.xml

# ---------- Runtime Stage ----------
FROM eclipse-temurin:21-jre

WORKDIR /app

COPY --from=build /app/target/*.jar app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]