FROM eclipse-temurin:17-jre-alpine
LABEL maintainer="kyk-dev"
WORKDIR /app
COPY target/order-service-*.jar app.jar
EXPOSE 8081
ENV JAVA_OPTS="-Xms512m -Xmx1g -XX:+UseG1GC -Djava.security.egd=file:/dev/./urandom"
ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar app.jar"]
