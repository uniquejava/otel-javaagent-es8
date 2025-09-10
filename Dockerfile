FROM eclipse-temurin:17.0.16_8-jre-noble AS builder
WORKDIR extracted
ADD ./target/*.jar app.jar
RUN java -Djarmode=layertools -jar app.jar extract
COPY ./target/agent/opentelemetry-javaagent.jar ./opentelemetry-javaagent.jar

FROM eclipse-temurin:17.0.16_8-jre-noble

#ENV OTEL_TRACES_EXPORTER=none
#ENV OTEL_METRICS_EXPORTER=none

WORKDIR app
COPY --from=builder extracted/dependencies/ ./
COPY --from=builder extracted/spring-boot-loader/ ./
COPY --from=builder extracted/snapshot-dependencies/ ./
COPY --from=builder extracted/application/ ./

COPY --from=builder extracted/opentelemetry-javaagent.jar ./

EXPOSE 8080

ENTRYPOINT ["java", \
    "-javaagent:/app/opentelemetry-javaagent.jar", \
    "org.springframework.boot.loader.launch.JarLauncher"]