![Java](https://img.shields.io/badge/Java-25-orange)
![Spring Boot](https://img.shields.io/badge/Spring%20Boot-4.2.1-brightgreen)
![Karate](https://img.shields.io/badge/Karate-2.1.5-blue)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

# Customer Service

A customer management microservice built with Java 25 and Spring Boot 4, using an API-first approach driven by an OpenAPI specification.

## 📋 Overview

The primary goal of this project is to study and understand how to build a RESTful microservice **API-first**: the contract is written before the code, in [openapi.yaml](src/main/resources/static/openapi.yaml), and the [OpenAPI Generator Maven Plugin](https://github.com/OpenAPITools/openapi-generator) turns it into the models and controller interfaces at build time. The code only implements the generated interfaces.

Key Technical Features:

- **API-first**: `openapi.yaml` is the single source of truth. When an operation is added or its parameters change there, the code stops compiling until the controllers follow the contract.
- **Database**: Customer data is persisted in [MySQL 9.7 LTS](https://dev.mysql.com/doc/refman/9.7/en/) using Spring JDBC. The schema and the sample data are recreated on every startup.
- **API Documentation**: Swagger UI, provided by [springdoc-openapi](https://springdoc.org/), shows the same `openapi.yaml`.
- **API Testing**: End-to-end API tests are written with [Karate](https://github.com/karatelabs/karate), against a live Spring Boot context.

---

## 🏗️ Architecture

The sources of the diagrams are in [`_assets/diagrams`](_assets/diagrams). Open them with [draw.io](https://app.diagrams.net/), and export the PNG to `_assets/images` after a change.

### API-first: from the contract to the controllers

![API-first architecture](_assets/images/api-first.png)

The Maven plugin generates two packages:

- `br.com.customer.openapi.api`: the controller interfaces
- `br.com.customer.openapi.model`: the requests, responses and filters

To change the API:

1. Edit `src/main/resources/static/openapi.yaml`.
2. Run `./mvnw compile`. The code in `target/generated-sources/openapi` is generated again; never edit it by hand.
3. Implement what changed in the controllers in `br.com.customer.web.controller`.

### Layers

All four resources (`Customer`, `Address`, `Email` and `Document`) follow the same structure, in `src/main/java/br/com/customer`:

| Package                  | Responsibility                                                          |
|--------------------------|-------------------------------------------------------------------------|
| `web/controller`         | Implements the generated interfaces and delegates to the service        |
| `service`                | Business logic                                                          |
| `persistence/repository` | SQL queries, with Spring's `NamedParameterJdbcTemplate`                 |

Addresses, emails and documents always belong to a customer, so `customerId` is part of their URLs and of the queries that read them.

### Entity Relationship Diagram

![Database](_assets/images/database.png)

A `Customer` is the aggregate root. Each customer can have multiple `Address`, `Email`, and `Document` records, linked by `customer_id`. Deleting a customer also deletes them, in the same transaction.

> :information_source: Database scripts are in `src/main/resources`:

| File | Description |
|------|-------------|
| [schema.sql](src/main/resources/schema.sql) | Creates all tables |
| [data.sql](src/main/resources/data.sql) | Seeds initial data |

---

## 🛠️ Technology Stack

- **Language**: Java 25 (LTS)
- **Framework**: Spring Boot 4.2.1
- **Data**: Spring JDBC, MySQL 9.7 LTS
- **API Contract**: OpenAPI 3.0, OpenAPI Generator Maven Plugin 7.29.0
- **API Documentation**: springdoc-openapi 3.3.1 (Swagger UI)
- **Validation**: Jakarta Bean Validation (Hibernate Validator)
- **Tests**: JUnit 6, Mockito, Karate 2.1.5, JaCoCo
- **Infrastructure**: Docker, Docker Compose

---

## 📚 API List

The service answers at `http://localhost:9081`. Request and response examples are in [Swagger UI](#swagger-ui) and in the [Postman collection](#postman-collection).

### 👤 Customer

| Method                                             | Endpoint           | Description                        |
|----------------------------------------------------|--------------------|------------------------------------|
| ![POST](https://img.shields.io/badge/POST-green)   | /v1/customers      | Create a customer                  |
| ![GET](https://img.shields.io/badge/GET-blue)      | /v1/customers      | List customers (paged)             |
| ![GET](https://img.shields.io/badge/GET-blue)      | /v1/customers/{id} | Get a customer by ID               |
| ![PUT](https://img.shields.io/badge/PUT-orange)    | /v1/customers/{id} | Update a customer                  |
| ![DELETE](https://img.shields.io/badge/DELETE-red) | /v1/customers/{id} | Delete a customer and all its data |

List filters: `firstName`, `lastName`

### 🏠 Address

| Method                                             | Endpoint                                  | Description            |
|----------------------------------------------------|-------------------------------------------|------------------------|
| ![POST](https://img.shields.io/badge/POST-green)   | /v1/customers/{customerId}/addresses      | Create an address      |
| ![GET](https://img.shields.io/badge/GET-blue)      | /v1/customers/{customerId}/addresses      | List addresses (paged) |
| ![GET](https://img.shields.io/badge/GET-blue)      | /v1/customers/{customerId}/addresses/{id} | Get an address by ID   |
| ![PUT](https://img.shields.io/badge/PUT-orange)    | /v1/customers/{customerId}/addresses/{id} | Update an address      |
| ![DELETE](https://img.shields.io/badge/DELETE-red) | /v1/customers/{customerId}/addresses/{id} | Delete an address      |

List filters: `street`, `city`, `county`, `country`, `eircode`

### 📧 Email

| Method                                             | Endpoint                               | Description         |
|----------------------------------------------------|----------------------------------------|---------------------|
| ![POST](https://img.shields.io/badge/POST-green)   | /v1/customers/{customerId}/emails      | Create an email     |
| ![GET](https://img.shields.io/badge/GET-blue)      | /v1/customers/{customerId}/emails      | List emails (paged) |
| ![GET](https://img.shields.io/badge/GET-blue)      | /v1/customers/{customerId}/emails/{id} | Get an email by ID  |
| ![PUT](https://img.shields.io/badge/PUT-orange)    | /v1/customers/{customerId}/emails/{id} | Update an email     |
| ![DELETE](https://img.shields.io/badge/DELETE-red) | /v1/customers/{customerId}/emails/{id} | Delete an email     |

List filters: `type` (`WORK`, `PERSONAL`), `email`

### 🪪 Document

| Method                                             | Endpoint                                  | Description            |
|----------------------------------------------------|-------------------------------------------|------------------------|
| ![POST](https://img.shields.io/badge/POST-green)   | /v1/customers/{customerId}/documents      | Create a document      |
| ![GET](https://img.shields.io/badge/GET-blue)      | /v1/customers/{customerId}/documents      | List documents (paged) |
| ![GET](https://img.shields.io/badge/GET-blue)      | /v1/customers/{customerId}/documents/{id} | Get a document by ID   |
| ![PUT](https://img.shields.io/badge/PUT-orange)    | /v1/customers/{customerId}/documents/{id} | Update a document      |
| ![DELETE](https://img.shields.io/badge/DELETE-red) | /v1/customers/{customerId}/documents/{id} | Delete a document      |

List filters: `type` (`DRIVER_LICENSE`, `PASSPORT`, `PPS`), `documentNumber`

Every list also accepts `pageNumber` (starts at 0), `pageSize` (default 10), `sortBy` (any field of the resource itself, default `id`) and `sortDirection` (`ASC` or `DESC`, default `ASC`).

### Error responses

All errors have the same JSON body, built by `ControllerExceptionHandler`.

| Status | When                                                                              |
|--------|-----------------------------------------------------------------------------------|
| 400    | The request is invalid; `attributes` lists the fields that failed validation      |
| 404    | The URL or the record does not exist, or it belongs to another customer           |
| 500    | Unexpected error                                                                  |

---

## 📘 Documentation & Testing

### Swagger UI

Once the service is running, access the interactive API documentation at:

- **Swagger UI:** [http://localhost:9081/swagger-ui/index.html](http://localhost:9081/swagger-ui/index.html)
- **OpenAPI contract:** [http://localhost:9081/openapi.yaml](http://localhost:9081/openapi.yaml)

![Alt text](_assets/open-api/open-api-documentation.png?raw=true "Swagger UI")

### Actuator

- **Health:** [http://localhost:9081/actuator/health](http://localhost:9081/actuator/health)
- **Prometheus metrics:** [http://localhost:9081/actuator/prometheus](http://localhost:9081/actuator/prometheus)

### Postman Collection

A Postman collection is provided to test all APIs:

- Location: [`_assets/postman/customer-service.postman_collection.json`](_assets/postman/customer-service.postman_collection.json)
- It needs no environment: the server address is the `baseUrl` collection variable. Each create request stores the new ID for the requests after it, so the whole collection can run in order.

---

## 🧪 Tests

Run every test and the coverage check. Docker must be running: the tests that need a database start the MySQL service of `compose.yaml` by themselves.

```bash
./mvnw verify
```

> :warning: The tests recreate the tables of that MySQL, so stop the application before you run them.

### Unit Tests

| Tests                            | What they check                                                 | Database |
|----------------------------------|-----------------------------------------------------------------|----------|
| `*ServiceTest`                   | Business logic, with mocked repositories                        | No       |
| `*ControllerTest`                | Routes, status codes and JSON, with mocked services             | No       |
| `ControllerExceptionHandlerTest` | The status and body of each error                               | No       |
| `RepositoryTest`                 | The SQL queries and list filters                                | MySQL    |

[JaCoCo](https://www.jacoco.org/jacoco/) fails the build when the tests cover less than 80% of the lines. Generated code is not counted. The report is in `target/site/jacoco/index.html`.

Run a single test class:

```bash
./mvnw test -Dtest=CustomerServiceTest
```

### Karate API Tests

Karate tests start the application on a random port and run end-to-end API scenarios. `*Steps.feature` files hold the reusable steps, and `Saving*Test.feature` files hold the create, update, get, list and delete scenarios of each resource. `Actuator.feature` checks that Actuator is available.

```bash
./mvnw test -Dtest=KarateTestRunner
```

Results are generated in the `target/karate-reports/` folder.

To write a new scenario:

- Put each HTTP call in a `*Steps.feature` file, as a scenario with its own tag and `@ignore`, and check the status there with `Then status`.
- Call it from a `Saving*Test.feature` file and read the result in `response`:

  ```gherkin
  * def emailResponse = call read('EmailSteps.feature@CreateEmail') ({ customerId: customerId, type: 'WORK', email: 'john@tesco.ie' })
  * def emailId = emailResponse.response.id
  ```

- `karate-config.js` provides `customerServiceUrl` and `uri` (`uri.customer`, `uri.address`, `uri.email` and `uri.document`). Use them directly, without a `config.` prefix.
- The `Background` of a steps file also runs when the file is called.
- Use `Given path '/endpoint'` after `* url customerServiceUrl`, or `Given url fullUrl` when the URL is already complete.
- The default request bodies are in `src/test/resources/karate/data`.

![Alt text](_assets/karate/karate-test-report.png?raw=true "Karate Test Report")

![Alt text](_assets/karate/karate-test-result.png?raw=true "Karate Test Result")

---

## 🚀 Build & Run

You need JDK 25 or later and Docker. Maven is downloaded by the wrapper (`mvnw`, or `mvnw.cmd` on Windows).

### Running locally

```bash
./mvnw spring-boot:run
```

Spring Boot's Docker Compose support starts the MySQL service of [compose.yaml](compose.yaml) and connects to it. MySQL is published on port **3307** (database `customers`, user `customeruser`, password `customerpassword`), and the service starts on port **9081**.

### Running everything in Docker

```bash
./mvnw clean package
docker compose --profile app up --build
```

The [Dockerfile](Dockerfile) uses a [Distroless](https://github.com/GoogleContainerTools/distroless) Java 25 image: it holds only the JRE and the application, with no shell or package manager, and runs as a non-root user. To use another database, set `SPRING_DATASOURCE_URL`, `SPRING_DATASOURCE_USERNAME` and `SPRING_DATASOURCE_PASSWORD`.

---

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---
