import os
import psycopg2
from dotenv import load_dotenv

# Load the keys from your .env file
load_dotenv()

def get_db_connection():
    try:
        conn = psycopg2.connect(
            host=os.getenv("DB_HOST"),
            database=os.getenv("DB_NAME"),
            user=os.getenv("DB_USER"),
            password=os.getenv("DB_PASSWORD"),
            port=os.getenv("DB_PORT")
        )
        return conn
    except Exception as e:
        print(f"Database connection failed: {e}")
        return None

# Test the connection when this file runs
if __name__ == "__main__":
    conn = get_db_connection()
    if conn:
        print("Success! Python is connected to your resqmatch PostgreSQL database.")
        conn.close()

