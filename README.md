# CampusConnect

CampusConnect is a campus lost-and-found web application built with Jakarta JSP/Servlets, MySQL, and Tomcat. Students can report lost or found items, submit claims, approve claims, and complete handovers. Administrators can review returned items and registered users.

## Features

- Student registration and login with BCrypt password hashing
- Lost and found item posting
- Search and category filtering
- Claim requests with owner approval
- Privacy-aware contact sharing after claim approval
- Handover completion and return history
- Student activity tracking
- Administrator views for users and completed returns

## Technology Stack

- Java 21
- Jakarta Servlet 6 / JSP
- Apache Tomcat 10.1
- MySQL
- BCrypt (`jbcrypt-0.4.jar`)
- MySQL Connector/J (`mysql-connector-j-9.6.0.jar`)

## Project Structure

```text
CampusConnect/
├── src/java/com/lostfound/
│   ├── connection/       # Database connection
│   └── servlets/         # Application servlet endpoints
├── web/
│   ├── WEB-INF/lib/      # Runtime dependency JARs
│   ├── css/              # Application styles
│   └── *.jsp             # User interface pages
├── schema.sql            # MySQL database schema
├── Dockerfile            # Tomcat 10.1 container definition
└── build/classes/        # Compiled Java classes
```

## Prerequisites

- JDK 21
- Apache Tomcat 10.1
- MySQL 8 or compatible
- A servlet/JSP-capable IDE such as NetBeans or IntelliJ IDEA

## Database Setup

Create the database and tables:

```bash
mysql -u root -p -e "CREATE DATABASE campusretain;"
mysql -u root -p campusretain < schema.sql
```

The application currently expects the following MySQL connection in `src/java/com/lostfound/connection/DBConnection.java`:

```text
Host: localhost
Port: 3307
Database: campusretain
User: root
```

Update the URL, username, and password in `DBConnection.java` for your local MySQL installation before running the application. Do not commit real database credentials.

## Run Locally with Tomcat

1. Configure MySQL and update `DBConnection.java`.
2. Compile the classes under `src/java` with the Tomcat servlet API, MySQL Connector/J, and BCrypt JARs on the classpath.
3. Place the compiled `com` package directory under `web/WEB-INF/classes`.
4. Deploy the contents of `web` as the Tomcat root application.
5. Start Tomcat and open:

```text
http://localhost:8080/
```

The welcome page is `login.jsp`.

### NetBeans

This project can also be opened as a Java Web application in NetBeans. Configure a Tomcat 10.1 server, add the JARs from `web/WEB-INF/lib` to the project libraries, and run the project.

## Docker

Build and run the image:

```bash
docker build -t campusconnect .
docker run --rm -p 8080:8080 campusconnect
```

The current Dockerfile copies the `web` directory into Tomcat's root application. Before building, compile the servlet classes and place them in `web/WEB-INF/classes` so they are included in the image. The container also needs network access to the configured MySQL server.

## User Roles

- **Student:** register, post items, claim items, approve requests for their own posts, and complete handovers.
- **Admin:** view registered users and return logs. Admins are created directly in the `users` table by setting `role` to `admin`.

## Item Status Flow

```text
AVAILABLE -> PENDING -> CLAIMED -> RETURNED
```

- `AVAILABLE`: the item is open for claims.
- `PENDING`: a student has submitted a claim and the founder must approve it.
- `CLAIMED`: contact details are visible to the founder and claimant.
- `RETURNED`: the handover has been completed and the item is archived in the admin logs.