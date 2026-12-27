FROM maven:3.9.9-eclipse-temurin-17 AS build

WORKDIR /app

COPY pom.xml ./
RUN mvn -B dependency:go-offline

COPY src ./src
RUN mvn -B -DskipTests package

FROM eclipse-temurin:17-jre AS runtime

WORKDIR /app
RUN groupadd --system app && useradd --system --gid app --home-dir /app app && chown -R app:app /app
COPY --from=build --chown=app:app /app/target/text-analyzer-1.0.0.jar /app/app.jar

USER app:app
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
