import mysql.connector
from mysql.connector import Error
import os
from dotenv import load_dotenv

# Load environment variables from env file (.env or env)
load_dotenv()
load_dotenv("env")

def _get(key, default=None):
    v = os.getenv(key, default)
    return v.strip() if v else v

def create_db_connection():
    connection = None
    try:
        host = _get("DB_HOST")
        if host in (".", "localhost"):
            host = "127.0.0.1"  # force TCP on Windows (avoids named-pipe error)
        # Connect to the database using environment variables
        connection = mysql.connector.connect(
            host=host,
            user=_get("DB_USER"),
            passwd=_get("DB_PASSWORD"),
            database=_get("DB_NAME"),
            port=int(_get("DB_PORT") or 3306)
        )
        print("MySQL Database connection successful")
    except Error as err:
        print(f"Error: '{err}'")

    return connection

if __name__ == "__main__":
    connection = create_db_connection() 