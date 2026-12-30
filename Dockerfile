FROM amazoncorretto:25-alpine-jdk

WORKDIR /usr/app

COPY ./target/java-maven-app-*.jar /usr/app/

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "java-maven-app-1.0-SNAPSHOT.jar"]
