FROM gcr.io/distroless/java25-debian13:nonroot

COPY target/customer-openapi-service.jar app.jar

EXPOSE 9081

ENTRYPOINT ["java", "-jar", "app.jar"]
