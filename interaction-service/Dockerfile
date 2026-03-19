FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /workspace

# 仅拷贝构建 interaction-service 所需的 pom 和源码，加速依赖解析
COPY pom.xml ./pom.xml
COPY mymovie-common/pom.xml ./mymovie-common/pom.xml
COPY mymovie-common/src ./mymovie-common/src
COPY mymovie-auth/pom.xml ./mymovie-auth/pom.xml
COPY mymovie-auth/src ./mymovie-auth/src
COPY mymovie-api/pom.xml ./mymovie-api/pom.xml
COPY mymovie-api/src ./mymovie-api/src
COPY admin-service/pom.xml ./admin-service/pom.xml
COPY movie-service/pom.xml ./movie-service/pom.xml
COPY movie-service/src ./movie-service/src
COPY user-service/pom.xml ./user-service/pom.xml
COPY user-service/src ./user-service/src
COPY interaction-service/pom.xml ./interaction-service/pom.xml
COPY interaction-service/src ./interaction-service/src
COPY recommend-service/pom.xml ./recommend-service/pom.xml
COPY recommend-service/src ./recommend-service/src

RUN --mount=type=cache,target=/root/.m2 \
    mvn -Dmaven.wagon.http.retryHandler.count=3 -Dmaven.wagon.httpconnectionManager.ttlSeconds=120 \
        -pl interaction-service -am package -DskipTests -B

FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=build /workspace/interaction-service/target/*.jar app.jar

EXPOSE 8084
ENTRYPOINT ["java", "-jar", "app.jar"]

