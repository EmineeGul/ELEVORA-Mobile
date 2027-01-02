FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /build/backend
COPY backend/pom.xml .
COPY backend/src/main ./src/main
RUN mvn -B -DskipTests package

FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=build /build/backend/target/*.jar /app/service.jar
USER 10001:10001
ENTRYPOINT ["java","-Duser.home=/tmp","-XX:MaxRAMPercentage=50","-XX:ActiveProcessorCount=1","-jar","/app/service.jar"]
