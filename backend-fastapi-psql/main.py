import psycopg
from fastapi import FastAPI, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from database import get_connection
from typing import Optional
from models import TodoCreate, TodoUpdate, CategoryCreate
import firebase_admin
from firebase_admin import credentials, messaging

cred = credentials.Certificate("firebase-service-account.json")
if not firebase_admin._apps:
    firebase_admin.initialize_app(cred)

TEST_FCM_TOKEN = "dPlue3nzTMiAnC3MkzBidW:APA91bG67SQ-s1Rzika1AtXDtxWkWBgF9dOdEGM2RL2y5Zt6IGz_RTnl-nHZKCqgE08XEVWS4QJ6fXCqlnMiSzK7OepsQLaYh-DhDTRjN4SiKP4rGvRzwyo"
def send_task_created_notification(title: str):
    try:
        message = messaging.Message(
            notification=messaging.Notification(
                title="Task Added",
                body=title,
            ),
            token=TEST_FCM_TOKEN,
        )
        messaging.send(message)
    except Exception as e:
        print(f"FCM send failed: {e}")

app = FastAPI(title="FastAPI + PostgreSQL To-Do Backend")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

def format_todo(row: dict) -> dict:
    return {
        "_id": str(row["id"]),
        "title": row["title"],
        "completed": row["completed"],
        "category_id": row.get("category_id"),
        "category_name": row.get("category_name"),
    }
    
def format_category(row: dict)-> dict:
    return {
        'id': row['id'],
        'name': row['name'],
    }

# 1. READ ALL TODOS (MongoDB equivalent: todos_collection.find().sort("createdAt", -1))
@app.get("/api/todos", status_code=status.HTTP_200_OK)
def get_tasks(category_id: Optional[int] = None):
    base_query = """
        SELECT
            todos.id,
            todos.title,
            todos.completed,
            todos.category_id,
            categories.name AS category_name
        FROM todos
        LEFT JOIN categories ON todos.category_id = categories.id
    """

    with get_connection() as conn:
        with conn.cursor() as cur:
            if category_id is not None:
                cur.execute(
                    base_query + " WHERE todos.category_id = %s ORDER BY todos.created_at DESC;",
                    (category_id,),
                )
            else:
                cur.execute(base_query + " ORDER BY todos.created_at DESC;")

            rows = cur.fetchall()
            return [format_todo(row) for row in rows]
        

# 2. CREATE A TODO (MongoDB equivalent: insert_one() + find_one())
@app.post("/api/todos", status_code=status.HTTP_201_CREATED)
def create_task(todo: TodoCreate):
    clean_title = todo.title.strip()
    if not clean_title:
        raise HTTPException(status_code=400, detail="Task title is required")

    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    WITH inserted AS (
                        INSERT INTO todos (title, completed, category_id)
                        VALUES (%s, %s, %s)
                        RETURNING id, title, completed, category_id
                    )
                    SELECT
                        inserted.id,
                        inserted.title,
                        inserted.completed,
                        inserted.category_id,
                        categories.name AS category_name
                    FROM inserted
                    LEFT JOIN categories ON inserted.category_id = categories.id;
                    """,
                    (clean_title, todo.completed, todo.category_id),
                )
                new_row = cur.fetchone()
                send_task_created_notification(clean_title)
                return format_todo(new_row)
    except psycopg.errors.ForeignKeyViolation:
        raise HTTPException(status_code=400, detail="Invalid category_id: category does not exist")


@app.put("/api/todos/{todo_id}", status_code=status.HTTP_200_OK)
def update_task(todo_id: int, updates: TodoUpdate):
    fields = []
    values = []

    if updates.title is not None:
        clean_title = updates.title.strip()
        if not clean_title:
            raise HTTPException(status_code=400, detail="Task title cannot be empty")
        fields.append("title = %s")
        values.append(clean_title)

    if updates.completed is not None:
        fields.append("completed = %s")
        values.append(updates.completed)

    if updates.category_id is not None:
        # Sending 0 clears the category (sets NULL); positive ID links to that category
        fields.append("category_id = %s")
        values.append(None if updates.category_id == 0 else updates.category_id)

    if not fields:
        raise HTTPException(status_code=400, detail="No fields provided to update")

    values.append(todo_id)

    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    f"""
                    WITH updated AS (
                        UPDATE todos
                        SET {', '.join(fields)}
                        WHERE id = %s
                        RETURNING id, title, completed, category_id
                    )
                    SELECT
                        updated.id,
                        updated.title,
                        updated.completed,
                        updated.category_id,
                        categories.name AS category_name
                    FROM updated
                    LEFT JOIN categories ON updated.category_id = categories.id;
                    """,
                    tuple(values),
                )
                updated_row = cur.fetchone()
                if not updated_row:
                    raise HTTPException(status_code=404, detail="Todo not found")
                return format_todo(updated_row)
    except psycopg.errors.ForeignKeyViolation:
        raise HTTPException(status_code=400, detail="Invalid category_id: category does not exist")
            
    
@app.delete('/api/todos/{id}')
def delete_Task(id: str):
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute('delete from todos where id=%s returning id;', (id,))
            deleted_row = cur.fetchone()
            if not deleted_row:
                raise HTTPException(status_code=404, detail="Todo not found")
            return {"message": "Todo deleted successfully"}
        
@app.get('/api/categories')
def get_categories():
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute('select id, name from categories order by name ASC;')
            rows = cur.fetchall()
            return [format_category(c) for c in rows]

@app.post("/api/categories", status_code=status.HTTP_201_CREATED)
def create_category(category: CategoryCreate):
    clean_name = category.name.strip()
    if not clean_name:
        raise HTTPException(status_code=400, detail="Category name is required")

    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    "INSERT INTO categories (name) VALUES (%s) RETURNING id, name;",
                    (clean_name,),
                )
                new_row = cur.fetchone()
                return format_category(new_row)
    except psycopg.errors.UniqueViolation:
        raise HTTPException(status_code=400, detail="Category already exists")

@app.delete('/api/categories/{id}')
def delete_cat(id: int):
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute('delete from categories where id=%s returning id;', (id,),)
            deleted = cur.fetchone()
            if not deleted:
                raise HTTPException(status_code=404, detail="Category not found")
            return {'message': 'Category deleted', 'id': deleted['id']}