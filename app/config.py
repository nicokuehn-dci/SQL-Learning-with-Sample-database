"""
Configuration settings for the SQL Learning CLI
"""

# Database configuration (defaults to DVD Rental sample database)
DATABASE_CONFIG = {
    "db_name": "dvdrental",      # Example database name (DVD Rental)
    "user": "postgres",           # Default PostgreSQL user
    "password": "",               # Set your password here or leave empty to be prompted
    "host": "localhost",          # Default host
    "port": "5432"                # Default PostgreSQL port
}
