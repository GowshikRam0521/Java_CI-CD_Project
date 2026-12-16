
# ==========================================
# Stage 1: Build Java application
# ==========================================
FROM maven:3.9-eclipse-temurin-21 AS build

WORKDIR /app

# Copy Maven configuration first
COPY pom.xml .

# Download dependencies
RUN mvn -B dependency:go-offline

# Copy application source code
COPY src ./src

# Build executable JAR
RUN mvn -B clean package -DskipTests


# ==========================================
# Stage 2: Production runtime
# ==========================================
FROM eclipse-temurin:21-jre-jammy

WORKDIR /app

# Create non-root user
RUN groupadd --system spring \
    && useradd --system --gid spring spring

# Copy executable JAR from build stage
COPY --from=build --chown=spring:spring \
    /app/target/*.jar /app/app.jar

# Run as non-root user
USER spring

# Application port
EXPOSE 8080

# Start Spring Boot application
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
