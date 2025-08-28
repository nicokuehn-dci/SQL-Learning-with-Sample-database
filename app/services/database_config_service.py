"""
Database configuration service for managing different database examples
"""

from app.config import DATABASE_CONFIG


class DatabaseConfigService:
    """Service for managing database configurations"""
    
    def __init__(self):
        """Initialize the database configuration service"""
        self.current_config = DATABASE_CONFIG.copy()
        self.available_databases = self._init_available_databases()
    
    def _init_available_databases(self):
        """Initialize the list of available database configurations"""
        return {
            "dvdrental": {
                "name": "DVD Rental",
                "description": "Sample DVD rental store database with films, customers, and rentals",
                "config": DATABASE_CONFIG.copy(),
                "setup_sql": "data/dvdrental/restore.sql",
                "modules": [
                    "01_Basic_SQL",
                    "02_Intermediate_SQL",
                    "03_Advanced_SQL"
                ]
            },
            # Additional databases can be added here
        }
    
    def get_database_list(self):
        """Get a list of available databases"""
        return self.available_databases
    
    def get_database_config(self, db_key):
        """Get configuration for a specific database"""
        return self.available_databases.get(db_key)
    
    def set_current_database(self, db_key):
        """Set the current database configuration"""
        db_config = self.available_databases.get(db_key)
        if db_config:
            self.current_config = db_config["config"].copy()
            return True
        return False
    
    def get_current_config(self):
        """Get the current database configuration"""
        return self.current_config
