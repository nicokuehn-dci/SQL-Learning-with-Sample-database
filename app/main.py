#!/usr/bin/env python3
"""
SQL Learning CLI
---------------
An interactive command-line tool for learning and practicing SQL concepts.
Uses the DVD Rental database as an example dataset.
Features:
- Browse SQL examples organized by difficulty level
- Complete interactive exercises with immediate feedback
- Test your knowledge with Q&A learning format
- Expandable for other databases and learning modules
"""

import sys
import os

# Add the parent directory to the path so we can import 'app' modules
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

# Import dependencies module first to check requirements
try:
    from app.utils.dependencies import setup_dependencies
    from app.utils.formatting import Colors, print_success, print_error, print_warning
except ImportError:
    print("Error: Could not import dependencies module.")
    print("Make sure you have the correct directory structure.")
    sys.exit(1)

# Display welcome message during initialization
print(f"{Colors.BOLD}SQL Learning CLI - Initializing{Colors.END}")
print("Checking and setting up dependencies...")

# Check and setup dependencies before importing other modules
if not setup_dependencies():
    # If setup_dependencies returns False, it means we need to activate the venv
    print_warning("Please activate the virtual environment and try again.")
    sys.exit(1)
    
print_success("All dependencies installed and configured successfully!")

# Now it's safe to import other modules
from app.controllers.cli_controller import CLIController
from app.utils.database import (
    setup_database_connection, 
    initialize_database,
    AVAILABLE_DB_MODULES,
    CURRENT_DB_CONFIG,
    CURRENT_DB_TYPE
)


def main():
    """Main entry point for the application"""
    print(f"{Colors.BOLD}SQL Learning CLI{Colors.END}")
    
    # Initialize database modules first
    initialize_database()
    print(f"Available database modules: {', '.join(AVAILABLE_DB_MODULES.values())}")
    
    # Check and setup database connection
    if not setup_database_connection():
        print_error("Database connection failed. Please check your configuration.")
        print_warning("The application will continue with limited functionality.")
        print_warning("Some features may not work properly without database access.")
    else:
        # Show which database system we're using
        db_type = CURRENT_DB_TYPE.upper()
        if db_type == "POSTGRESQL":
            print_success(f"Using PostgreSQL database: {CURRENT_DB_CONFIG['database']} "
                         f"on {CURRENT_DB_CONFIG['host']}")
        elif db_type == "SQLITE":
            print_success(f"Using SQLite database: {CURRENT_DB_CONFIG['database']}")
        else:
            print_success(f"Using {db_type} database")
    
    try:
        # Start the CLI
        controller = CLIController()
        if not controller.run_cli():
            sys.exit(1)
    except Exception as e:
        print_error(f"Error: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()
