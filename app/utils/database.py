"""
Database utilities for connecting to and interacting with SQL databases
Supports multiple database systems with automatic fallbacks
"""

import os
import sys
import subprocess
import importlib.util
import logging
from pathlib import Path

from app.utils.formatting import print_success, print_error, print_warning

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# Database configuration parameters
CURRENT_DB_CONFIG = {
    "host": "localhost",
    "database": "dvdrental",
    "user": "postgres",
    "password": "",
    "port": 5432
}

# Database type (postgresql, sqlite, mysql)
CURRENT_DB_TYPE = "postgresql"

# Available database modules
AVAILABLE_DB_MODULES = {}


def set_database_config(config):
    """Set the current database configuration
    
    Args:
        config: A dictionary with database configuration parameters
    """
    global CURRENT_DB_CONFIG, CURRENT_DB_TYPE
    CURRENT_DB_CONFIG.update(config)
    if "type" in config:
        CURRENT_DB_TYPE = config["type"]


def check_module_availability(module_name):
    """Check if a Python module is available"""
    return importlib.util.find_spec(module_name) is not None


def get_available_db_modules():
    """Get available database modules on the system"""
    available_modules = {}
    
    # Check for PostgreSQL support
    if check_module_availability("psycopg2"):
        available_modules["postgresql"] = "psycopg2"
    elif check_module_availability("pg8000"):
        available_modules["postgresql"] = "pg8000"
        
    # Check for SQLite support
    if check_module_availability("sqlite3"):
        available_modules["sqlite"] = "sqlite3"
        
    # Check for MySQL support
    if check_module_availability("mysql.connector"):
        available_modules["mysql"] = "mysql.connector"
    elif check_module_availability("pymysql"):
        available_modules["mysql"] = "pymysql"
        
    return available_modules


def check_command_availability(command):
    """Check if a command is available in the system path"""
    try:
        if sys.platform == "win32":
            # On Windows, use where command
            result = subprocess.run(
                ["where", command],
                capture_output=True,
                text=True
            )
        else:
            # On Unix-like systems, use which command
            result = subprocess.run(
                ["which", command],
                capture_output=True,
                text=True
            )
        
        return result.returncode == 0
    except Exception:
        return False


def check_postgresql_installation():
    """Check if PostgreSQL is installed and accessible"""
    try:
        # First try the standard path
        result = subprocess.run(
            ["psql", "--version"],
            capture_output=True,
            text=True
        )
        if result.returncode == 0:
            return True
            
        # If not found, check common macOS locations if we're on macOS
        if sys.platform == 'darwin':
            # Check common Homebrew PostgreSQL paths
            postgres_paths = [
                "/usr/local/opt/postgresql@14/bin",
                "/usr/local/opt/postgresql@15/bin",
                "/usr/local/opt/postgresql/bin",
                "/opt/homebrew/bin"
            ]
            
            for path in postgres_paths:
                psql_path = os.path.join(path, "psql")
                if os.path.exists(psql_path):
                    # Try with this specific path
                    result = subprocess.run(
                        [psql_path, "--version"],
                        capture_output=True,
                        text=True
                    )
                    if result.returncode == 0:
                        # Add this path to environment PATH for future use
                        os.environ["PATH"] = f"{path}{os.pathsep}{os.environ['PATH']}"
                        return True
        
        # If we get here, PostgreSQL wasn't found
        print_error("PostgreSQL is not installed or not in PATH.")
        return False
    except FileNotFoundError:
        print_error("PostgreSQL is not installed or not in PATH.")
        return False


def test_database_connection():
    """Test connection to the database with current configuration"""
    try:
        cmd = [
            "psql",
            "-U", CURRENT_DB_CONFIG["user"],
            "-h", CURRENT_DB_CONFIG["host"],
            "-p", str(CURRENT_DB_CONFIG["port"]),
            "-c", "SELECT 1",
            CURRENT_DB_CONFIG["database"]
        ]
        
        process = subprocess.run(
            cmd,
            capture_output=True,
            text=True,
            env={**os.environ, "PGPASSWORD": CURRENT_DB_CONFIG["password"]}
        )
        
        success = process.returncode == 0
        error = None if success else process.stderr.strip()
        return success, error
    except Exception as e:
        return False, str(e)


def prompt_for_credentials():
    """Prompt user for database credentials"""
    global CURRENT_DB_CONFIG
    
    print("\nPlease provide your database credentials:")
    CURRENT_DB_CONFIG["user"] = input(
        f"Username (default '{CURRENT_DB_CONFIG['user']}'): "
    ) or CURRENT_DB_CONFIG["user"]
    
    CURRENT_DB_CONFIG["password"] = input("Password: ")
    
    CURRENT_DB_CONFIG["host"] = input(
        f"Host (default '{CURRENT_DB_CONFIG['host']}'): "
    ) or CURRENT_DB_CONFIG["host"]
    
    CURRENT_DB_CONFIG["port"] = input(
        f"Port (default '{CURRENT_DB_CONFIG['port']}'): "
    ) or CURRENT_DB_CONFIG["port"]
    
    CURRENT_DB_CONFIG["database"] = input(
        f"Database name (default '{CURRENT_DB_CONFIG['database']}'): "
    ) or CURRENT_DB_CONFIG["database"]


def initialize_database():
    """Initialize database connection by detecting available modules"""
    global AVAILABLE_DB_MODULES
    AVAILABLE_DB_MODULES = get_available_db_modules()
    
    if not AVAILABLE_DB_MODULES:
        logger.error("No database modules available. Please install at least one "
                    "database connector (psycopg2, sqlite3, or mysql.connector)")
        return False
    
    # Log available database modules
    for db_type, module in AVAILABLE_DB_MODULES.items():
        logger.info(f"Found database module for {db_type}: {module}")
    
    return True


def get_connection():
    """Get a database connection based on the current configuration and available modules
    
    Returns:
        tuple: (connection, cursor, module_type) or (None, None, None) on failure
    """
    db_type = CURRENT_DB_TYPE.lower()
    
    # Check if we have a module for the requested database type
    if db_type not in AVAILABLE_DB_MODULES:
        available_types = list(AVAILABLE_DB_MODULES.keys())
        if not available_types:
            logger.error("No database modules available")
            return None, None, None
            
        # Fall back to first available database type
        db_type = available_types[0]
        logger.warning(f"Requested database type {CURRENT_DB_TYPE} not available. "
                      f"Falling back to {db_type}")
    
    module_name = AVAILABLE_DB_MODULES[db_type]
    
    try:
        if module_name == "psycopg2":
            import psycopg2
            import psycopg2.extras
            conn = psycopg2.connect(**CURRENT_DB_CONFIG)
            cur = conn.cursor(cursor_factory=psycopg2.extras.DictCursor)
            return conn, cur, "psycopg2"
            
        elif module_name == "pg8000":
            import pg8000
            conn = pg8000.connect(
                user=CURRENT_DB_CONFIG["user"],
                password=CURRENT_DB_CONFIG["password"],
                host=CURRENT_DB_CONFIG["host"],
                port=CURRENT_DB_CONFIG["port"],
                database=CURRENT_DB_CONFIG["database"]
            )
            cur = conn.cursor()
            return conn, cur, "pg8000"
            
        elif module_name == "sqlite3":
            import sqlite3
            db_path = CURRENT_DB_CONFIG.get("database", "dvdrental.db")
            conn = sqlite3.connect(db_path)
            conn.row_factory = sqlite3.Row
            cur = conn.cursor()
            return conn, cur, "sqlite3"
            
        elif module_name == "mysql.connector":
            import mysql.connector
            conn = mysql.connector.connect(
                user=CURRENT_DB_CONFIG["user"],
                password=CURRENT_DB_CONFIG["password"],
                host=CURRENT_DB_CONFIG["host"],
                port=CURRENT_DB_CONFIG["port"],
                database=CURRENT_DB_CONFIG["database"]
            )
            cur = conn.cursor(dictionary=True)
            return conn, cur, "mysql.connector"
            
        elif module_name == "pymysql":
            import pymysql
            conn = pymysql.connect(
                user=CURRENT_DB_CONFIG["user"],
                password=CURRENT_DB_CONFIG["password"],
                host=CURRENT_DB_CONFIG["host"],
                port=CURRENT_DB_CONFIG["port"],
                database=CURRENT_DB_CONFIG["database"],
                cursorclass=pymysql.cursors.DictCursor
            )
            cur = conn.cursor()
            return conn, cur, "pymysql"
            
    except Exception as e:
        logger.error(f"Error connecting to database using {module_name}: {e}")
        
    return None, None, None


def execute_query(query, fetch_one=False):
    """Execute a SQL query against the current database connection
    
    Args:
        query (str): The SQL query to execute
        fetch_one (bool, optional): If True, fetches only one result. 
                                   Defaults to False.
    
    Returns:
        list: The query results
    """
    conn, cur, db_type = get_connection()
    
    if not conn or not cur:
        logger.error("Could not establish database connection")
        return None
    
    try:
        cur.execute(query)
        
        # Handle result fetching based on database type
        if db_type in ["psycopg2", "pg8000"]:
            if cur.description:
                if fetch_one:
                    result = cur.fetchone()
                else:
                    result = cur.fetchall()
            else:
                result = []
                
        elif db_type == "sqlite3":
            if fetch_one:
                result = cur.fetchone()
            else:
                result = cur.fetchall()
                
        elif db_type in ["mysql.connector", "pymysql"]:
            if fetch_one:
                result = cur.fetchone()
            else:
                result = cur.fetchall()
        else:
            result = []
            
        conn.commit()
        cur.close()
        conn.close()
        return result
        
    except Exception as e:
        logger.error(f"Error executing query: {e}")
        if conn:
            conn.close()
        return None


def execute_sql_command(query):
    """Execute a SQL command via command line (for complex operations)
    
    This is used for operations like database restoration that are more
    easily handled through command-line tools than Python connectors.
    
    Args:
        query (str): The SQL query to execute
        
    Returns:
        tuple: (success, output_or_error)
    """
    cmd = [
        "psql",
        "-U", CURRENT_DB_CONFIG["user"],
        "-d", CURRENT_DB_CONFIG["database"],
        "-h", CURRENT_DB_CONFIG["host"],
        "-p", str(CURRENT_DB_CONFIG["port"]),
        "-c", query
    ]
    
    try:
        process = subprocess.run(
            cmd,
            capture_output=True,
            text=True,
            env={**os.environ, "PGPASSWORD": CURRENT_DB_CONFIG["password"]}
        )
        
        success = process.returncode == 0
        output = process.stdout if success else process.stderr
        return success, output
    except Exception as e:
        return False, str(e)


def setup_sqlite_fallback():
    """Set up SQLite as a fallback database if PostgreSQL is not available"""
    global CURRENT_DB_TYPE, CURRENT_DB_CONFIG, AVAILABLE_DB_MODULES
    
    if "sqlite" not in AVAILABLE_DB_MODULES:
        logger.warning("SQLite module not available for fallback")
        return False
    
    logger.info("Setting up SQLite as fallback database")
    
    # Create base directory for SQLite database if it doesn't exist
    base_dir = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    data_dir = os.path.join(base_dir, "data")
    os.makedirs(data_dir, exist_ok=True)
    
    # Set up SQLite configuration
    CURRENT_DB_TYPE = "sqlite"
    CURRENT_DB_CONFIG = {
        "database": os.path.join(data_dir, "dvdrental.db")
    }
    
    # Check if the database file exists
    if not os.path.exists(CURRENT_DB_CONFIG["database"]):
        logger.warning(f"SQLite database does not exist at {CURRENT_DB_CONFIG['database']}")
        print_warning("SQLite database file not found. A new empty database will be created.")
        print_warning("You may need to import data to use the application fully.")
        
        # Create empty database
        import sqlite3
        try:
            conn = sqlite3.connect(CURRENT_DB_CONFIG["database"])
            conn.close()
            logger.info("Created empty SQLite database")
        except Exception as e:
            logger.error(f"Failed to create SQLite database: {e}")
            return False
    
    return True


def setup_database_connection():
    """Check and setup database connection, prompting for credentials if needed"""
    # First initialize and detect available database modules
    if not initialize_database():
        logger.error("Failed to initialize database system")
        return False
    
    # Try PostgreSQL first if available
    postgres_available = False
    if check_postgresql_installation() and CURRENT_DB_TYPE == "postgresql":
        success, error = test_database_connection()
        if not success:
            print_warning("Warning: Could not connect to PostgreSQL database.")
            print(f"Error: {error}")
            print(f"Database settings: {CURRENT_DB_CONFIG['database']} on "
                  f"{CURRENT_DB_CONFIG['host']}")
            
            # Prompt for credentials
            prompt_for_credentials()
            success, error = test_database_connection()
            if success:
                postgres_available = True
            else:
                print_warning(f"Still could not connect to PostgreSQL: {error}")
                print_warning("Will try alternative database systems...")
        else:
            postgres_available = True
    
    # If PostgreSQL failed and we're on macOS, try SQLite fallback
    if not postgres_available and (sys.platform == 'darwin' or sys.platform == 'linux'):
        print_warning("PostgreSQL connection failed. Trying SQLite fallback...")
        if not setup_sqlite_fallback():
            print_error("Failed to set up SQLite fallback.")
            return False
    
    # Test connection with Python driver
    conn, cur, db_type = get_connection()
    if not conn:
        print_error("Could not connect to database with any available driver")
        return False
        
    conn.close()
    print_success(f"Successfully connected to database using {db_type}")
    return True
