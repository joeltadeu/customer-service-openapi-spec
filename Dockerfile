FROM gcr.io/distroless/java25-debian13

COPY target/customer-openapi-service.jar app.jar

EXPOSE 9081

ENV SPRING_PROFILES_ACTIVE=local

ENTRYPOINT ["java", "-jar", "/app.jar"]
