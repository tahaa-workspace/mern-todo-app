import os
import psycopg
from psycopg.rows import dict_row
from dotenv import load_dotenv

load_dotenv()

DATABASE_URL = os.getenv("DATABASE_URL")

def get_connection():
    # row_factory=dict_row makes SQL rows behave like Python dicts (e.g. row["title"])
    # instead of plain tuples (row[1]), just like PyMongo documents!
    return psycopg.connect(DATABASE_URL, row_factory=dict_row)