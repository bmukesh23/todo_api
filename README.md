# 📝 Todo API

A RESTful Todo API built with Go, Gin, and PostgreSQL.

The API supports user registration and login with JWT authentication. Authenticated users can create, view, update, and delete their own todo items.

## 📦 Technologies

- `Go 1.26`
- `Gin`
- `PostgreSQL`
- `pgx/v5` – PostgreSQL driver and connection pool
- `JWT` – authentication tokens
- `bcrypt` – password hashing
- `golang-migrate` – database migrations

## ✨ Features

- **User Registration:** Create an account using an email address and password.
- **User Login:** Authenticate users and generate a JWT.
- **Password Hashing:** Store passwords as bcrypt hashes instead of plain text.
- **JWT Authentication:** Protect Todo endpoints using Bearer tokens.
- **Create Todo:** Add a todo item for the authenticated user.
- **Get Todos:** Retrieve all todos belonging to the authenticated user.
- **Get Todo by ID:** Retrieve a specific todo belonging to the authenticated user.
- **Update Todo:** Update the title, completion status, or both.
- **Delete Todo:** Delete a todo belonging to the authenticated user.
- **User Data Isolation:** Users can access only their own todo records.
- **Database Migrations:** Create and roll back database schema changes.

## 📁 Project Structure

```text
todo-api/
├── cmd/
│   └── api/
│       └── main.go
├── internal/
│   ├── config/
│   │   └── config.go
│   ├── database/
│   │   └── postgres.go
│   ├── handlers/
│   │   ├── todo_handler.go
│   │   └── user_handler.go
│   ├── middleware/
│   │   └── auth_middleware.go
│   ├── models/
│   │   ├── todos.go
│   │   └── users.go
│   └── repository/
│       ├── todo_repository.go
│       └── user_repository.go
├── migrations/
│   ├── 000001_create_todos_api_table.up.sql
│   ├── 000001_create_todos_api_table.down.sql
│   ├── 000002_create_users_api_table.up.sql
│   ├── 000002_create_users_api_table.down.sql
│   ├── 000003_add_user_id_to_todos_table.up.sql
│   └── 000003_add_user_id_to_todos_table.down.sql
├── scripts/
│   └── migrate.sh
├── .air.toml
├── .env.example
├── .gitignore
├── go.mod
├── go.sum
└── README.md
```

The `.env` file contains local configuration and secrets. Do not commit it or share it publicly. Create your own `.env` using the variables shown below.

## 🚦 Running the Project

### Prerequisites

Before running the project, install:

- Go 1.26 or a compatible version
- PostgreSQL
- Git
- `golang-migrate` CLI
- `bash`

### 1. Clone the repository

```bash
git clone https://github.com/bmukesh23/todo_app.git
cd todo_app
```

### 2. Configure environment variables

Create a `.env` file in the project root:

```env
DATABASE_URL=postgres://USERNAME:PASSWORD@localhost:5432/DATABASE_NAME?sslmode=disable
PORT=8080
JWT_SECRET=replace_with_a_long_random_secret
```

Update the PostgreSQL username, password, and database name according to your local setup.

**Important:** Keep `.env` private. Never commit your real database credentials or JWT secret.

### 3. Create the PostgreSQL database

Create an empty database using PostgreSQL:

```bash
createdb DATABASE_NAME
```

Alternatively, open `psql` and run:

```sql
CREATE DATABASE DATABASE_NAME;
```

### 4. Install the migration tool

Install the `golang-migrate` CLI by following its official installation instructions:

https://github.com/golang-migrate/migrate/tree/master/cmd/migrate

Check that it is available:

```bash
migrate -version
```

### 5. Run database migrations

From the project root, make the migration script executable and run the migrations:

```bash
chmod +x scripts/migrate.sh
./scripts/migrate.sh up
```

This creates the required `users` and `todos` tables and their relationship.

### 6. Download Go dependencies

```bash
go mod download
```

### 7. Start the API

```bash
go run ./cmd/api
```

The server uses the port configured in `.env`.

If `PORT=8080`, the API will be available at:

```text
http://localhost:8080
```

The root endpoint can be used to check whether the API and database connection are running.

## 🔗 API Endpoints

Base URL:

```text
http://localhost:8080
```

| Method | Endpoint | Authentication | Description |
|---|---|---|---|
| GET | `/` | No | API and database status |
| POST | `/auth/register` | No | Register a user |
| POST | `/auth/login` | No | Log in and receive a JWT |
| POST | `/todos` | Yes | Create a todo |
| GET | `/todos` | Yes | Get all of the logged-in user's todos |
| GET | `/todos/:id` | Yes | Get a todo by ID |
| PUT | `/todos/:id` | Yes | Update a todo |
| DELETE | `/todos/:id` | Yes | Delete a todo |

## 🧪 API Request Examples

### 1. Check API status

```http
GET /
```

### 2. Register a user

```http
POST /auth/register
Content-Type: application/json
```

Request body:

```json
{
  "email": "mukesh@example.com",
  "password": "password123"
}
```

### 3. Log in

```http
POST /auth/login
Content-Type: application/json
```

Request body:

```json
{
  "email": "mukesh@example.com",
  "password": "password123"
}
```

The response contains a JWT:

```json
{
  "token": "YOUR_JWT_TOKEN"
}
```

Copy the token and include it in the `Authorization` header when calling protected Todo endpoints.

### 4. Create a todo

```http
POST /todos
Authorization: Bearer YOUR_JWT_TOKEN
Content-Type: application/json
```

Request body:

```json
{
  "title": "Learn Go and Gin",
  "completed": false
}
```

### 5. Get all todos

```http
GET /todos
Authorization: Bearer YOUR_JWT_TOKEN
```

### 6. Get a todo by ID

```http
GET /todos/1
Authorization: Bearer YOUR_JWT_TOKEN
```

### 7. Update a todo

```http
PUT /todos/1
Authorization: Bearer YOUR_JWT_TOKEN
Content-Type: application/json
```

Request body (update both fields):

```json
{
  "title": "Complete the Go project",
  "completed": true
}
```

You can also provide only one field:

```json
{
  "completed": true
}
```

### 8. Delete a todo

```http
DELETE /todos/1
Authorization: Bearer YOUR_JWT_TOKEN
```

## 🔐 Authentication

- User passwords are hashed using bcrypt before being stored in PostgreSQL.
- Login generates a JWT signed using the configured `JWT_SECRET`.
- The token expires after 24 hours.
- Protected endpoints require the following header:

```text
Authorization: Bearer YOUR_JWT_TOKEN
```

- Todo database queries are scoped to the authenticated user's ID.

## 🗄️ Database Migrations

The project includes migration scripts for creating the Todo table, creating the Users table, and linking todos to users.

Run migrations:

```bash
./scripts/migrate.sh up
```

Roll back the most recent migration:

```bash
./scripts/migrate.sh down
```

Create a new migration:

```bash
./scripts/migrate.sh create migration_name
```

Force a migration version (use carefully):

```bash
./scripts/migrate.sh force VERSION
```

## 🧰 Testing with Postman

You can test the API using Postman:

1. Register a user using `/auth/register`.
2. Log in using `/auth/login`.
3. Copy the JWT from the response.
4. For Todo requests, select **Authorization → Bearer Token**.
5. Paste the JWT and send the request.

## ℹ️ Important Notes

- Run the migrations before starting to use the Todo endpoints.
- Use a strong, random `JWT_SECRET`.
- Do not commit `.env`, database passwords, or JWT secrets.
- The API listens on the port configured by the `PORT` environment variable.
- Todo records are associated with users, and the API scopes Todo operations to the authenticated user.
- The project currently exposes a REST API; no frontend is included in this repository.
