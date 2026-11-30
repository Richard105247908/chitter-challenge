# Stage 1: build
FROM eclipse-temurin:21-jdk AS build
WORKDIR /app

COPY mvnw .
COPY .mvn .mvn
COPY pom.xml .
RUN chmod +x mvnw && ./mvnw dependency:go-offline

COPY src ./src
RUN ./mvnw package -DskipTests

# Stage 2: run
FROM eclipse-temurin:21-jre
WORKDIR /app

RUN useradd --system --uid 1001 --create-home chitter
COPY --from=build --chown=chitter:chitter /app/target/chitter-challenge-0.0.1-SNAPSHOT.jar app.jar

USER chitter
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]