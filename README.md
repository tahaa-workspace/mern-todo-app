# Multi-Stack To-Do App (Monorepo)

A full-stack To-Do application monorepo built primarily with the **MERN stack (MongoDB, Express.js, React, Node.js)**, alongside alternative backend and mobile implementations exploring **FastAPI**, **PostgreSQL**, and **Flutter**.

## Repository Structure

```text
mern-todo-app/
├── backend/               # Primary: Node.js + Express + Mongoose (MongoDB) REST API
├── todo-frontend/         # Primary: React + Vite web client
├── backend-fastapi/       # Alternative: FastAPI + MongoDB API (JWT auth in learning/WIP stage)
├── backend-fastapi-psql/  # Alternative: FastAPI + PostgreSQL API with categories
├── todo-flutter/          # Mobile: Flutter client with Hive offline cache & dark mode
├── .gitignore
└── README.md
```

## Features (MERN App)

- Create, view, toggle completion, and delete tasks.
- Persistent task storage with MongoDB and Mongoose schema validation.
- RESTful Express API with per-route error handling.
- Modular React frontend built with Vite, functional components, `useState`, and `useEffect`.

## Quick Start (MERN Stack)

### 1. Backend (`backend/`)

```bash
cd backend
npm install
cp .env.example .env
# Edit .env with your MongoDB connection string
npm run dev
```

Runs on `http://localhost:5000`.

### 2. Frontend (`todo-frontend/`)

```bash
cd todo-frontend
npm install
npm run dev
```

### Environment Variables

| Project | File | Variables |
| --- | --- | --- |
| Express API | `backend/.env` | `PORT`, `MONGO_URI` |
| FastAPI + MongoDB | `backend-fastapi/.env` | `MONGO_URI`, `SECRET_KEY` |
| FastAPI + PostgreSQL | `backend-fastapi-psql/.env` | `DATABASE_URL` |

Copy each folder's `.env.example` to `.env` and fill in your own credentials.

## API Endpoints (`backend/`)

| Method | Endpoint | Purpose |
| --- | --- | --- |
| `GET` | `/api/todos` | Fetch all tasks |
| `POST` | `/api/todos` | Create a new task |
| `PUT` | `/api/todos/:id` | Update a task's title or completion status |
| `DELETE` | `/api/todos/:id` | Delete a task |

## Other Implementations in This Monorepo

- **`backend-fastapi/`** — FastAPI + PyMongo backend experimenting with user registration/login and JWT auth *(learning stage / work in progress)*.
  ```bash
  cd backend-fastapi
  pip install -r requirements.txt
  cp .env.example .env
  uvicorn main:app --reload
  ```
- **`backend-fastapi-psql/`** — FastAPI + PostgreSQL (`psycopg`) backend adding a `categories` table with foreign-key relationships (`/api/todos`, `/api/categories`).
  ```bash
  cd backend-fastapi-psql
  pip install -r requirements.txt
  cp .env.example .env
  uvicorn main:app --reload
  ```
- **`todo-flutter/`** — Cross-platform Flutter To-Do app with CRUD operations, Hive offline cache, and `SharedPreferences` dark mode.
  ```bash
  cd todo-flutter
  flutter pub get
  flutter run
  ```

## Author

Tahaa Mandsorwala — [GitHub](https://github.com/tahaa-workspace)
