FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /workspace
COPY pom.xml .
RUN mvn -B -q dependency:go-offline
COPY src ./src

FROM build AS test
RUN mvn -B test

FROM build AS package
RUN mvn -B -DskipTests package

FROM eclipse-temurin:21-jre AS final
WORKDIR /app
COPY --from=package /workspace/target/app.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]