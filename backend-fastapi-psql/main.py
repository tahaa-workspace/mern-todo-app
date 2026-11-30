from fastapi import FastAPI, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from database import get_connection
from models import TodoCreate, TodoUpdate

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
    }

# 1. READ ALL TODOS (MongoDB equivalent: todos_collection.find().sort("createdAt", -1))
@app.get("/api/todos", status_code=status.HTTP_200_OK)
def get_tasks():
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT id, title, completed FROM todos ORDER BY created_at DESC;")
            rows = cur.fetchall()
            return [format_todo(row) for row in rows]

# 2. CREATE A TODO (MongoDB equivalent: insert_one() + find_one())
@app.post("/api/todos", status_code=status.HTTP_201_CREATED)
def create_task(todo: TodoCreate):
    clean_title = todo.title.strip()
    if not clean_title:
        raise HTTPException(status_code=400, detail="Task title is required")

    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                INSERT INTO todos (title, completed)
                VALUES (%s, %s)
                RETURNING id, title, completed;
                """,
                (clean_title, todo.completed),
            )
            new_row = cur.fetchone()
            return format_todo(new_row)


@app.put('/api/todos/{id}')
def update_task(id: str, updates: TodoUpdate):
    fields = []
    values = []
    
    clean_title = updates.title.strip()
    
    if updates.title is not None:
        fields.append('title = %s')
        values.append(clean_title)
    if updates.completed is not None:
        fields.append('completed = %s')
        values.append(updates.completed)
    
    values.append(id)
    query = f'update todos set {', '.join(fields)} where id = %s returning id, title, completed;'
    
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(query, tuple(values))
            updated_row = cur.fetchone()
            if not updated_row:
                raise HTTPException(status_code=404, detail='Todo not found')
            return format_todo(updated_row)
            
    
@app.delete('/api/tasks/{id}')
def delete_Task(id: str):
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute('delete from todos where id=%s returning id;', (id,))
            deleted_row = cur.fetchone()
            if not deleted_row:
                raise HTTPException(status_code=404, detail="Todo not found")
            return {"message": "Todo deleted successfully"}