# Student Management System — Enterprise Java Lab (Experiments 1–9)

A RESTful **Student Management API** built step by step across the Enterprise Java lab using
**Spring Boot 4, Spring Data JPA, MySQL, Bean Validation and Spring Security**.
Every experiment builds on the previous one, so this repository holds the **final, complete project**
for Experiments 1–9; each section below explains what that experiment added and where it lives in the code.

| | |
|---|---|
| **Student** | _Your Name_ |
| **Roll No.** | _Your Roll Number_ |
| **Course** | Enterprise Java (Lab) |
| **Institute** | _Your Institute_ |

> Experiments 10 and 11 (deployment with Docker) are not part of this submission, as instructed.

---

## Table of contents

1. [Tech stack](#tech-stack)
2. [Project structure](#project-structure)
3. [How to run](#how-to-run)
4. [API reference](#api-reference)
5. [Experiment-wise implementation](#experiment-wise-implementation)
6. [Testing](#testing)
7. [Key concepts](#key-concepts)
8. [Learning outcomes](#learning-outcomes)

---

## Tech stack

| Layer | Technology |
|---|---|
| Language | Java 17+ |
| Framework | Spring Boot 4.0 (Spring Framework 7) |
| Web | Spring Web MVC (`spring-boot-starter-webmvc`), embedded Tomcat on port **8081** |
| Persistence | Spring Data JPA + Hibernate |
| Database | MySQL 8 (`studentdb`); H2 in-memory for automated tests |
| Validation | Jakarta Bean Validation (`spring-boot-starter-validation`) |
| Security | Spring Security — HTTP Basic authentication |
| Testing | JUnit 5 + MockMvc, cURL |
| Build / IDE | Maven, IntelliJ IDEA |

---

## Project structure

```
student-management/
├── pom.xml                                   # Maven dependencies (Exp 1, 4, 7, 8, 9)
├── README.md
├── api-tests/
│   ├── curl-tests.bat                        # cURL test script for Windows CMD
│   └── curl-tests.sh                         # cURL test script for macOS / Linux
├── docs/sql/
│   └── exp8-auto-increment-fix.sql           # one-time DB fix from Experiment 8
└── src/
    ├── main/
    │   ├── java/com/example/ucs067/studentmanagement/
    │   │   ├── StudentManagementApplication.java   # Exp 1: entry point
    │   │   ├── Student.java                        # Exp 2,3,4,6,7,8: entity + validation
    │   │   ├── Course.java                         # Exp 6: entity (@ManyToOne)
    │   │   ├── controller/
    │   │   │   └── HelloController.java            # Exp 2–6: REST endpoints
    │   │   ├── repository/
    │   │   │   ├── StudentRepository.java          # Exp 4–5: JPA repository + derived queries
    │   │   │   └── CourseRepository.java           # Exp 6
    │   │   ├── exception/
    │   │   │   └── GlobalExceptionHandler.java     # Exp 7: centralized error handling
    │   │   └── config/
    │   │       └── SecurityConfig.java             # Exp 9: HTTP Basic security
    │   └── resources/
    │       └── application.properties              # port, MySQL, security user
    └── test/
        ├── java/com/example/ucs067/studentmanagement/
        │   └── StudentManagementApplicationTests.java  # Exp 8: automated tests
        └── resources/
            └── application.properties              # H2 config used only by tests
```

### Architecture

```
 Client (Browser / cURL / MockMvc)
          │  HTTP + JSON  (HTTP Basic credentials)
          ▼
 Spring Security filter chain        ← SecurityConfig        (Exp 9)
          ▼
 HelloController  (@RestController)  ← @Valid validation     (Exp 7)
          │                          ← GlobalExceptionHandler (Exp 7)
          ▼
 StudentRepository / CourseRepository (Spring Data JPA)      (Exp 4–6)
          ▼
 Hibernate (JPA)  →  MySQL: studentdb.students, studentdb.course
```

### Database schema

```
students                          course
+----+-------+---------------+    +----+-----------------+---------+------------+
| id | name  | email         |    | id | course_name     | credits | student_id |
+----+-------+---------------+    +----+-----------------+---------+------------+
| 1  | Rahul | rahul@...     |◄───| 1  | Enterprise Java |    4    |     1      |
+----+-------+---------------+    | 2  | DBMS            |    3    |     1      |
  PK id (AUTO_INCREMENT)          +----+-----------------+---------+------------+
                                    FK student_id → students.id
```

---

## How to run

### Prerequisites

* JDK 17 or newer
* MySQL 8.x running on `localhost:3306`
* IntelliJ IDEA (or Maven 3.9+)

### 1. Clone

```bash
git clone https://github.com/Piratekkusan/enterprise-java-lab.git
cd enterprise-java-lab
```

### 2. Create the database (optional)

The datasource URL uses `createDatabaseIfNotExist=true`, so the database is created automatically.
To create it manually:

```sql
mysql -u root -p
CREATE DATABASE studentdb;
```

### 3. Configure the MySQL password

The password is read from the `DB_PASSWORD` environment variable so it is never committed to GitHub:

```properties
spring.datasource.username=${DB_USERNAME:root}
spring.datasource.password=${DB_PASSWORD:YOUR_MYSQL_PASSWORD}
```

* **IntelliJ:** Run → Edit Configurations → `StudentManagementApplication` → Environment variables → `DB_PASSWORD=your_password`
* **Terminal (macOS/Linux):** `export DB_PASSWORD=your_password`
* **Windows CMD:** `set DB_PASSWORD=your_password`

### 4. Run the application

* **IntelliJ:** open the project and click ▶ Run on `StudentManagementApplication`.
* **Maven:** `mvn spring-boot:run` (or `./mvnw spring-boot:run` / `mvnw.cmd spring-boot:run`)

The app starts on **http://localhost:8081**. Hibernate creates/updates the `students` and `course` tables automatically (`ddl-auto=update`).

### 5. Log in

| Username | Password |
|---|---|
| `admin` | `admin123` |

`GET /hello` is public; every other endpoint requires HTTP Basic authentication:

```bash
curl -i http://localhost:8081/hello                         # 200, public
curl -i -u admin:admin123 http://localhost:8081/students    # 200, authenticated
```

### 6. Run the tests

```bash
mvn test
```

Tests use an in-memory **H2** database, so MySQL does not need to be running.

---

## API reference

All endpoints except `GET /hello` need `-u admin:admin123`.

| Method | Endpoint | Description | Exp |
|---|---|---|---|
| GET | `/hello` | Greeting — **public** | 2, 9 |
| GET | `/student` | Sample student object | 2 |
| GET | `/students` | List all students | 3, 4 |
| GET | `/students/{id}` | Get one student (with courses); `404` if missing | 3, 4, 6 |
| POST | `/students` | Create a student (ID generated by DB) | 3, 4, 8 |
| PUT | `/students/{id}` | Update name and email | 3, 4 |
| DELETE | `/students/{id}` | Delete student (and their courses) | 3, 4 |
| GET | `/students/search/name/{name}` | Exact name match | 5 |
| GET | `/students/search/name/contains/{keyword}` | Name contains keyword | 5 |
| GET | `/students/search/email/{email}` | Exact email match | 5 |
| GET | `/students/page?page=0&size=2` | Paginated list (also `&sort=name,desc`) | 5 |
| GET | `/students/sort/name` | All students sorted A→Z | 5 |
| GET | `/courses` | List all courses | 6 |
| POST | `/students/{studentId}/courses` | Add a course to a student | 6 |

### Example requests

```bash
# Create
curl -i -u admin:admin123 -X POST http://localhost:8081/students \
     -H "Content-Type: application/json" \
     -d "{\"name\":\"Karan Verma\",\"email\":\"karan@example.com\"}"

# Update
curl -i -u admin:admin123 -X PUT http://localhost:8081/students/1 \
     -H "Content-Type: application/json" \
     -d "{\"name\":\"Karan Sharma\",\"email\":\"karan.sharma@example.com\"}"

# Add a course
curl -i -u admin:admin123 -X POST http://localhost:8081/students/1/courses \
     -H "Content-Type: application/json" \
     -d "{\"courseName\":\"Enterprise Java\",\"credits\":4}"

# Delete
curl -i -u admin:admin123 -X DELETE http://localhost:8081/students/1
```

### Example responses

`GET /students/1`
```json
{
  "id": 1,
  "name": "Rahul",
  "email": "rahul@example.com",
  "courses": [
    { "id": 1, "courseName": "Enterprise Java", "credits": 4 },
    { "id": 2, "courseName": "Database Management Systems", "credits": 3 }
  ]
}
```

`POST /students` with invalid data → **400 Bad Request**
```json
{
  "name": "Student name is required",
  "email": "Please provide a valid email address"
}
```

`GET /students` without credentials → **401 Unauthorized**

---

## Experiment-wise implementation

### Experiment 1 — Environment setup and project creation

**Aim:** Install the tools and create a Spring Boot project.

**Steps**
1. Installed JDK, IntelliJ IDEA and Maven.
2. Generated the project with Spring Initializr: Maven, Java, group `com.example.ucs067`, artifact `student-management`, dependency **Spring Web**.
3. Opened it in IntelliJ, set `server.port=8081` in `application.properties` and ran `StudentManagementApplication`.

**Code:** `StudentManagementApplication.java` — `@SpringBootApplication` + `SpringApplication.run(...)`.

---

### Experiment 2 — First REST controller

**Aim:** Expose simple REST endpoints that return text and JSON.

**Steps**
1. Created the `controller` package and `HelloController` annotated with `@RestController`.
2. Added `GET /hello` → `"Hello, Spring Boot!"`.
3. Created the `Student` model (id, name, email) and `GET /student`, which Spring converts to JSON automatically (Jackson).

**Concepts:** `@RestController`, `@GetMapping`, object → JSON serialization.

---

### Experiment 3 — CRUD operations (in-memory)

**Aim:** Implement Create, Read, Update, Delete using HTTP methods.

**Steps**
1. Added a default constructor and setters to `Student` so Spring can build it from request JSON.
2. Stored students in an `ArrayList` inside the controller.
3. Implemented `GET /students`, `POST /students` (`@RequestBody`), `GET /students/{id}` (`@PathVariable`), `PUT /students/{id}`, `DELETE /students/{id}`.
4. Returned `ResponseEntity.notFound()` (HTTP 404) when the ID does not exist.

**Concepts:** `@PostMapping`, `@PutMapping`, `@DeleteMapping`, `@RequestBody`, `@PathVariable`, `ResponseEntity`, HTTP status codes.

> The in-memory list was replaced by the MySQL repository in Experiment 4; the same endpoints now persist data.

---

### Experiment 4 — Database connection with JPA and MySQL

**Aim:** Persist students in MySQL using Spring Data JPA.

**Steps**
1. Installed MySQL and created the `studentdb` database.
2. Added `spring-boot-starter-data-jpa` and `mysql-connector-j` to `pom.xml`.
3. Configured the datasource and `spring.jpa.hibernate.ddl-auto=update` in `application.properties`.
4. Made `Student` a JPA entity: `@Entity`, `@Table(name = "students")`, `@Id`.
5. Created `StudentRepository extends JpaRepository<Student, Integer>`.
6. Rewrote the controller to use `findAll()`, `findById()`, `save()`, `existsById()`, `deleteById()` (constructor injection).
7. Verified persistence by restarting the app and running `SELECT * FROM students;` in MySQL.

| Operation | Repository method |
|---|---|
| GET all | `findAll()` |
| POST | `save(student)` |
| GET by ID | `findById(id)` |
| PUT | `findById()` + `save()` |
| DELETE | `existsById()` + `deleteById()` |

---

### Experiment 5 — Derived queries, pagination and sorting

**Aim:** Query data without writing SQL; page and sort results.

**Steps**
1. Added derived query methods to `StudentRepository`: `findByName`, `findByNameContaining`, `findByEmail`.
2. Exposed them via `/students/search/...` endpoints.
3. Added `GET /students/page` taking a `Pageable` → `findAll(pageable)` (`?page=0&size=2`).
4. Added `GET /students/sort/name` → `findAll(Sort.by("name"))`.

| Derived query | Equivalent SQL |
|---|---|
| `findByName("Rahul")` | `SELECT * FROM students WHERE name = 'Rahul'` |
| `findByNameContaining("Rah")` | `SELECT * FROM students WHERE name LIKE '%Rah%'` |
| `findByEmail("x@y.com")` | `SELECT * FROM students WHERE email = 'x@y.com'` |

---

### Experiment 6 — One-to-Many relationship (Student → Course)

**Aim:** Model "one student has many courses".

**Steps**
1. Created the `Course` entity (`id` auto-generated, `courseName`, `credits`).
2. In `Student`: `@OneToMany(mappedBy = "student", cascade = CascadeType.ALL, orphanRemoval = true) List<Course> courses`.
3. In `Course`: `@ManyToOne Student student` — the **owning side**, which stores the `student_id` foreign key.
4. Added `@JsonManagedReference` / `@JsonBackReference` to stop infinite JSON recursion (Student → Course → Student → …).
5. Created `CourseRepository`, `GET /courses` and `POST /students/{studentId}/courses`.
6. Verified that `GET /students/1` returns Rahul with both courses, and that the data survives a restart.

---

### Experiment 7 — Validation and centralized exception handling

**Aim:** Reject invalid input and return clean error messages.

**Steps**
1. Added `spring-boot-starter-validation`.
2. Annotated `Student` fields: `@NotBlank` on name and email, `@Email` on email (with custom messages).
3. Added `@Valid` to the request bodies of `POST /students` and `PUT /students/{id}`.
4. Created `exception/GlobalExceptionHandler` with `@RestControllerAdvice` and
   `@ExceptionHandler(MethodArgumentNotValidException.class)` returning **400** and a field → message map.
   A second handler returns 400 for malformed JSON.
5. Verified that an invalid PUT returns 400 **and leaves the stored record unchanged**.

---

### Experiment 8 — API testing with cURL and automated testing

**Aim:** Test the API manually with cURL and automatically with JUnit + MockMvc.

**Steps**
1. **Auto-generated IDs:** changed `Student.id` to `Integer` with `@GeneratedValue(strategy = GenerationType.IDENTITY)`, replaced the 3-argument constructor with `Student(String name, String email)`, and ran the one-time SQL fix in [`docs/sql/exp8-auto-increment-fix.sql`](docs/sql/exp8-auto-increment-fix.sql) to make `students.id` `AUTO_INCREMENT` (only needed for a database created in Exp 4).
2. Ran the complete cURL flow: GET all → GET by ID → POST → GET → PUT → GET → DELETE → GET (expect 404). Scripts: [`api-tests/curl-tests.bat`](api-tests/curl-tests.bat) and [`api-tests/curl-tests.sh`](api-tests/curl-tests.sh).
3. Wrote `StudentManagementApplicationTests` with `@SpringBootTest` + `@AutoConfigureMockMvc`.

| Status code | Meaning | Where it appears |
|---|---|---|
| 200 OK | Success | GET / POST / PUT / DELETE |
| 400 Bad Request | Validation failure / bad JSON | invalid POST / PUT |
| 401 Unauthorized | Missing or wrong credentials | any protected endpoint (Exp 9) |
| 404 Not Found | Resource does not exist | unknown student ID |

---

### Experiment 9 — Basic authentication with Spring Security

**Aim:** Protect the API so only authenticated users can access it.

**Steps**
1. Added `spring-boot-starter-security`; observed that all endpoints became protected and Spring generated a temporary password for user `user`.
2. Set fixed credentials in `application.properties`: `spring.security.user.name=admin`, `spring.security.user.password=admin123`.
3. Created `config/SecurityConfig` with a `SecurityFilterChain` bean:
   * `GET /hello` → `permitAll()`
   * everything else → `authenticated()`
   * `.httpBasic(withDefaults())` for cURL/REST clients
   * CSRF disabled (stateless REST API using HTTP Basic, no browser session cookies)
4. Verified:

| Test | Command | Result |
|---|---|---|
| Public endpoint | `curl -i http://localhost:8081/hello` | 200 |
| No credentials | `curl -i http://localhost:8081/students` | 401 |
| Correct credentials | `curl -i -u admin:admin123 http://localhost:8081/students` | 200 |
| Wrong credentials | `curl -i -u admin:wrong123 http://localhost:8081/students` | 401 |

---

## Testing

### Automated (JUnit 5 + MockMvc)

`mvn test` runs `StudentManagementApplicationTests` against an in-memory H2 database:

| Test | Verifies |
|---|---|
| `contextLoads` | Application context starts |
| `helloEndpointReturnsMessage` | `GET /hello` is public and returns the greeting |
| `studentsWithoutCredentialsReturnsUnauthorized` | 401 without credentials |
| `studentsWithWrongPasswordReturnsUnauthorized` | 401 with wrong password |
| `studentsWithCorrectCredentialsReturnsOk` | 200 with `admin/admin123` |
| `invalidStudentDataReturnsBadRequest` | 400 + validation messages |
| `invalidUpdateDoesNotChangeExistingStudent` | Failed PUT leaves data unchanged |
| `crudFlowCreateReadUpdateDelete` | Full create → read → update → delete → 404 flow |
| `unknownStudentReturnsNotFound` | 404 for missing IDs |
| `derivedQueryPaginationAndSorting` | Derived queries, page size, A→Z sort |
| `addCoursesToStudent` | One-to-many relationship and 404 for unknown student |

### Manual (cURL)

Start the app, then run `api-tests\curl-tests.bat` (Windows) or `bash api-tests/curl-tests.sh` (macOS/Linux).

---

## Key concepts

* **Spring Boot auto-configuration** — starters plus `@SpringBootApplication` configure Tomcat, Jackson, JPA and Security with minimal code.
* **REST & HTTP semantics** — resources (`/students`), HTTP verbs map to CRUD, status codes communicate results.
* **Dependency injection** — repositories are injected through the controller's constructor.
* **ORM / JPA** — Java classes (`@Entity`) map to tables; Hibernate generates SQL and the schema.
* **Repository pattern** — `JpaRepository` provides CRUD, paging and sorting; derived query methods turn method names into queries.
* **Entity relationships** — `@OneToMany` (inverse side, `mappedBy`) and `@ManyToOne` (owning side, foreign key); cascade and orphan removal.
* **JSON serialization** — Jackson converts objects ↔ JSON; `@JsonManagedReference`/`@JsonBackReference` break cycles.
* **Bean Validation** — declarative constraints (`@NotBlank`, `@Email`) triggered by `@Valid`.
* **Centralized exception handling** — `@RestControllerAdvice` + `@ExceptionHandler` give consistent error responses.
* **Testing** — `@SpringBootTest` + MockMvc for automated API tests; cURL for manual testing.
* **Security** — authentication vs. authorization, `SecurityFilterChain`, HTTP Basic, public vs. protected endpoints, CSRF.

## Learning outcomes

After completing Experiments 1–9 I am able to:

1. Set up a Spring Boot project with Maven and IntelliJ IDEA and run it on a custom port.
2. Build RESTful endpoints with `@RestController` and the HTTP method mappings.
3. Implement full CRUD and return correct HTTP status codes with `ResponseEntity`.
4. Connect a Spring Boot application to MySQL with Spring Data JPA and map entities to tables.
5. Write derived query methods and add pagination and sorting without writing SQL.
6. Model a one-to-many relationship and handle bidirectional JSON serialization.
7. Validate request data and handle errors centrally with meaningful messages.
8. Test REST APIs manually with cURL and automatically with JUnit 5 and MockMvc.
9. Secure an API with Spring Security and HTTP Basic authentication, keeping selected endpoints public.

---

## Notes

* `admin/admin123` and the default DB settings are for **local lab use only**.
* `POST /students` ignores any `id` sent in the body; the database always generates it (Experiment 8 behaviour), so a POST can never overwrite an existing student.
