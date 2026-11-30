# Stage 1: build (Maven wrapper, source, dependencies; big)
FROM eclipse-temurin:21-jdk AS build
WORKDIR /app

# Copy the wrapper and pom first so the dependency download is cached
COPY mvnw .
COPY .mvn .mvn
COPY pom.xml .
RUN chmod +x mvnw && ./mvnw dependency:go-offline

COPY src ./src
RUN ./mvnw package -DskipTests

# Stage 2: run (JRE and the jar only; small)
FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=build /app/target/chitter-challenge-0.0.1-SNAPSHOT.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]