EventSphere --- Online Event Management System
An enterprise-style academic web application for managing events,
registrations, ticketing, and administrative workflows.
. Project Overview
EventSphere connects event organizers, attendees, and system
administrators through a centralized event management platform. It
supports event scheduling, ticket tiers, attendee tracking, and activity
logging.
Core Roles
- Administrator: Manage users and roles, review event submissions,
  monitor system activity, and inspect audit logs.
- Event Organizer: Create and manage events, configure venues and
  ticket options, track attendee registrations, and coordinate
  attendee communications.
- Attendee: Discover events, select tickets, register for events,
  review registration details, and view notifications.
. Technology Stack
Technologies Used
- Language: Java 25
- Build Tool: Apache Maven
- Web Container: Apache Tomcat 10.1
- Web Layer: Jakarta Servlets 6.0 and JSP 3.1
- Template Tags: Jakarta Standard Tag Library (JSTL) 3.0
- Database: MySQL 8.0+
- Database Access: JDBC
- Frontend: HTML5, CSS3, Bootstrap 5.3, and Bootstrap Icons
Project Constraints
The project is designed around core Java, Servlets, JSP, and JDBC rather
than frameworks such as Spring Boot, Spring MVC, Hibernate/JPA, React,
Node.js, Express, or MongoDB.
. Architecture
The application follows an MVC-style, layered design that separates
presentation, request handling, business logic, and database access.
JSP / HTML / CSS / Bootstrap
             │
             ▼
     Jakarta Servlets
       (Controllers)
             │
             ▼
       Service Layer
      (Business Logic)
             │
             ▼
          DAO Layer
      (Data Access)
             │
             ▼
           JDBC
             │
             ▼
       MySQL Database
. Project Structure
The main project files and application layers are organized under the
Maven project structure.
event sphere/
├── pom.xml
├── database.sql
├── README.md
└── src/
    └── main/
        ├── java/
        │   └── com/
        │       └── eventsphere/
        │           ├── model/
        │           ├── dao/
        │           ├── service/
        │           ├── servlet/
        │           ├── exception/
        │           ├── util/
        │           └── filter/
        ├── resources/
        │   └── db.properties
        └── webapp/
            ├── WEB-INF/
            │   ├── web.xml
            │   └── views/
            ├── assets/
            │   ├── css/
            │   └── js/
            └── index.jsp
The structure above describes the intended organization. Check the
repository before assuming every listed package or file is present.

🎓 Core Java Concepts
  Concept                             Application in EventSphere
  Object-Oriented Programming         Modeling users, events, and
                                      ticket-related entities
  Encapsulation                       Controlling access to fields
                                      through class methods
  Inheritance and Polymorphism        Supporting role-specific behavior
                                      and access rules
  Interfaces                          Defining contracts between services
                                      and data-access components
  Exception Handling                  Handling validation,
                                      authentication, and database
                                      failures
  Collections and Generics            Managing typed groups of users,
                                      events, and tickets
  Multithreading and Synchronization  Coordinating concurrent operations
                                      where required
  JDBC                                Executing parameterized SQL queries
                                      and managing database transactions
  Servlets and Filters                Handling HTTP requests, sessions,
                                      and access control
  JSP and JSTL                        Rendering server-side pages and
                                  dynamic data
🚀 Setup and Execution
1. Prerequisites
Install and configure:
- Java Development Kit compatible with the project's configured Java
  version
- Apache Maven
- MySQL 8.0 or later
- Apache Tomcat 10.1
2. Configure the Database
1. Start your MySQL server.
2. Create or initialize the database using the supplied database.sql
   script.
3. Check the database connection settings used by the application.
4. Update the connection URL, username, and password in the project's
   actual database configuration file.
Example MySQL command:
mysql -u root -p < database.sql
Example JDBC URL:
db.url=jdbc:mysql://localhost:3306/eventsphere_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
db.username=root
db.password=your_password
Configuration property names and file locations can vary. Match these
examples to the configuration already present in the project, and
never commit real database passwords.

3. Build the Project
From the directory containing pom.xml, run:
mvn clean package
The WAR file is normally generated under target/. For this project,
the expected artifact is:
target/eventsphere.war
4. Deploy to Tomcat
Copy the generated WAR file into the Tomcat webapps directory:
cp target/eventsphere.war <TOMCAT_HOME>/webapps/
Start Tomcat:
macOS / Linux
<TOMCAT_HOME>/bin/startup.sh
Windows
<TOMCAT_HOME>\bin\startup.bat
Then open:
http://localhost:8080/eventsphere/
. Security Considerations
- Use parameterized PreparedStatement queries to help prevent SQL
  injection.
- Protect authenticated pages with appropriate session and role
  checks.
- Configure session-cookie protections such as HttpOnly where
  appropriate.
- Store credentials outside source control and use
  environment-specific configuration.
- Use a modern password-hashing algorithm with a unique salt for
  stored passwords.
- Validate user input on the server, even when client-side validation
  is present.
. Team
Campus Coders
. Project Status
EventSphere is being developed iteratively. Available modules and
workflows should be verified against the current repository and running
application before each release.