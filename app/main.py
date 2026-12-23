import os
import mysql.connector
from fastapi import FastAPI, HTTPException

app = FastAPI()

def get_db_connection():
    return mysql.connector.connect(
        host=os.environ["DB_HOST"],
        database=os.environ["DB_NAME"],
        user=os.environ["DB_USER"],
        password=os.environ["DB_PASSWORD"],
        port=int(os.environ.get("DB_PORT", "3306")),
    )

@app.get("/health")
def health_check():
    return {"status": "healthy"}

@app.get("/tasks")
def get_tasks():
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute("CREATE TABLE IF NOT EXISTS tasks (id INT AUTO_INCREMENT PRIMARY KEY, title VARCHAR(255));")
        cur.execute("SELECT id, title FROM tasks;")
        rows = cur.fetchall()
        cur.close()
        conn.close()
        return {"tasks": [{"id": r[0], "title": r[1]} for r in rows]}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/tasks")
def create_task(title: str):
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute("CREATE TABLE IF NOT EXISTS tasks (id INT AUTO_INCREMENT PRIMARY KEY, title VARCHAR(255));")
        cur.execute("INSERT INTO tasks (title) VALUES (%s);", (title,))
        task_id = cur.lastrowid
        conn.commit()
        cur.close()
        conn.close()
        return {"id": task_id, "title": title}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
