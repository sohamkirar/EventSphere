EventSphere — Online Event Management System
EventSphere is a Java web application for managing an event from submission through registration. An organizer sets the venue, schedule and ticket limits. An administrator reviews the listing before it goes public. Attendees can then find the event, choose a pass and return to their dashboard to check their registration.

Team Campus Coders · GUVI × HCL academic project

Open the live website · View the source code
Try the live demo
1. Open the homepage and browse the featured-event carousel.
2. Select Explore Events to search by title, venue or description, or filter by category.
3. Open an event to inspect its venue and ticket options. Sign in as an attendee to register and view your passes.
What changed in Review 2
Area	Improvement
Event discovery	A redesigned public homepage, interactive featured-event carousel and searchable catalog of approved events.
Role dashboards	Dedicated views for event approvals, ticket allocation and attendee registration history.
Database	The cloud deployment connects to PostgreSQL on Supabase through JDBC.
Deployment	GitHub tracks source changes. Maven builds the WAR, Docker packages it with Tomcat, and Render hosts the public site.


Roles and features
Role	What the user can do
Administrator	Manage users and roles, approve event submissions, review platform statistics, inspect activity logs and change system settings.
Event organizer	Create and edit events, set ticket-tier prices and quotas, track remaining passes and view confirmed attendees.
Attendee	Discover approved events, choose a ticket tier, register, review registration and purchase records, and read notifications.

Architecture
EventSphere uses server-rendered pages and an MVC-style Java backend. For example, when an administrator approves an event, a servlet handles the request, the service layer applies the approval rules, and a data access object updates the event through JDBC. The public catalog can then display the approved listing.
Layer	Technologies and responsibilities
Views	JSP 3.1, JSTL 3.0, HTML5, CSS3, Bootstrap 5.3 and Bootstrap Icons render the catalog, forms and dashboards.
Request handling	Jakarta Servlets 6.0 handle HTTP requests. Filters check sessions and role access for protected pages.
Application logic	Java 25 models and services represent users, events and tickets and coordinate event and registration workflows.
Persistence	Data access objects use JDBC to query and update relational records. PostgreSQL on Supabase serves the cloud deployment.
Build and runtime	Apache Maven packages the project as a WAR. Apache Tomcat 10.1 runs it locally or inside the Docker container.


Where to find the code
Path	Contents
pom.xml	Build configuration, dependencies and WAR packaging
src/main/java/com/eventsphere/	Java models, servlets, filters, services, data access and database connection code
src/main/webapp/	Public entry point, frontend assets and server-rendered views under WEB-INF/views/
Dockerfile	Container build and Tomcat runtime configuration



Future work
- Run the database-dependent tests against a dedicated test database.
- Add an end-to-end test that follows an event from organizer submission through approval to attendee registration.
- Validate payment handling before enabling real transactions.
