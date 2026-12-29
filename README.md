<!-- coderabbit-ai-generated:v1 -->

# Velora | Smart Vehicle Rental Portal

React 19, Vite, Tailwind 4 and Axios frontend; Spring Boot 3.5, Security, JPA, Hibernate, JDBC and Flyway backend; MySQL 8. Bookings use Indian rupees and local station time (Asia/Kolkata). See [architecture and demo](documentation/architecture.md).

## Local installation

Use Java 21, Maven 3.9, Node 24, npm 11 and MySQL 8.4. Example for Ubuntu 26.04 with Node 24 and VS Code installed:

```bash
sudo apt update
sudo apt install openjdk-21-jdk-headless maven mysql-server
sudo systemctl start mysql
cd smart-vehicle-rental-portal
npm --prefix frontend ci
code .
sudo mysql
```

Run these once in MySQL. Save the generated password privately. On systems using password authentication for the database administrator use `mysql -u root -p` instead of sudo mysql.

```sql
CREATE DATABASE velora CHARACTER SET utf8mb4;
CREATE DATABASE velora_test CHARACTER SET utf8mb4;
CREATE USER 'velora'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
GRANT ALL ON velora.* TO 'velora'@'localhost';
GRANT ALL ON velora_test.* TO 'velora'@'localhost';
exit
```

### VS Code terminal 1 (Bash, project directory)

```bash
export DB_URL='jdbc:mysql://localhost:3306/velora'
export DB_USER=velora
read -rsp 'MySQL password: ' DB_PASSWORD
export DB_PASSWORD
mvn -f backend/pom.xml spring-boot:run
```

Flyway automatically applies database/V1 and V2. Do not import them manually. Six vehicles and five categories are included. No login is seeded.

### VS Code terminal 2

```bash
npm --prefix frontend run dev -- --strictPort
```

Visit http://localhost:5173 and select **Sign in → Create account**. Vite proxies /api to port 8080. Keep the same hostname throughout. To promote a registered account, replace the email below and run in the MySQL console. Sign out before promotion and sign back in afterwards.

```sql
USE velora;
UPDATE users SET role_id=(SELECT id FROM roles WHERE name='ADMIN'), version=version+1
WHERE email='your-registered-address@example.org';
```

### External services

Set these environment variables in terminal 1 **before** launching Maven. Use a private environment or read secrets with `read -rsp` and export as above. The backend reads process variables, not .env files.

- Razorpay: RAZORPAY_KEY_ID (rzp_test_ prefix), RAZORPAY_KEY_SECRET. Use test mode and automatic capture. Select ONLINE, reserve, then choose **Pay online** in My bookings. Cash and in-app alerts work without external services.
- Mail: SMTP_HOST, SMTP_PORT (default 587), SMTP_USER (sender address), SMTP_PASSWORD. Use authenticated STARTTLS. Required for recovery, email alerts and replies to public contact requests. Signed-in support replies also appear in the portal.
- APP_ORIGIN defaults to http://localhost:5173. Use your public HTTPS origin without a trailing slash and COOKIE_SECURE=true behind HTTPS. Serve the built frontend with SPA fallback and proxy /api on the same origin.

## Checks and packaging

Use a fresh, empty **test** database for each integration run. The test creates records, changes a synthetic account's role and expects the seeded fleet. Never point TEST_DB_URL at application data. In terminal 1 with DB_USER and DB_PASSWORD exported:

```bash
export TEST_DB_URL='jdbc:mysql://localhost:3306/velora_test'
mvn -f backend/pom.xml clean package
npm --prefix frontend test
npm --prefix frontend run build
```

Outputs: backend/target/velora-1.0.jar and frontend/dist. Run the jar with `java -jar backend/target/velora-1.0.jar` instead of spring-boot:run. To run just fare and payment signature tests without a database use `mvn -f backend/pom.xml -Dtest=RulesTest test`.
