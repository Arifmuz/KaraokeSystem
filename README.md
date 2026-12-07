# P10 Family Karaoke System

A Java web-based karaoke suite reservation and management system built with Java Servlets, JSP, Bootstrap 5, and Oracle Database.

## Tech Stack
* **Backend:** Java 17+, Java Servlets, JSP
* **Frontend:** HTML5, CSS3, Bootstrap 5, Bootstrap Icons
* **Database:** Oracle Database (`FREEPDB1` / `KARAOKE_DB`)
* **Build & Server:** Apache Maven, Jetty Plugin (`port 8081`)

---

## Prerequisites
1. **Java JDK 17** or newer installed.
2. **Apache Maven** installed (`mvn -v`).
3. **Oracle Database** (e.g., Oracle Database Free running locally or via Docker on port `1521`).

---

## Database Setup
1. Start your Oracle Database instance (if using Docker):
   ```bash
   docker start oracle-free
