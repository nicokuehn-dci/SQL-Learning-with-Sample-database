# SQL Learning CLI

An interactive command-line tool for learning and practicing SQL concepts, using the DVD Rental database as an example dataset. This learning system can be extended to work with other databases and SQL concepts.

This repository contains SQL scripts and an interactive CLI-based learning tool that includes a comprehensive collection of SQL examples ranging from basic to advanced concepts, organized into modules with interactive exercises and quizzes.

## Installation and Dependencies

The application automatically manages dependencies and virtual environments. When you run the application for the first time:

1. It checks if a virtual environment exists
2. Creates one if needed
3. Installs all required dependencies
4. Prompts you to activate the virtual environment if necessary

### Cross-Platform Support

The application is designed to work across multiple operating systems:

- **Windows**: Full support with native path handling and PostgreSQL detection
- **macOS**: Enhanced support with Homebrew package detection and macOS-specific optimizations
- **Linux**: Standard support with Unix path conventions

### Database Flexibility

The application supports multiple database systems with automatic fallbacks:

1. **PostgreSQL** (primary): Used if available on the system
2. **SQLite** (fallback): Used if PostgreSQL isn't available
3. **MySQL** (alternative): Used if configured and available

The application will automatically detect which database systems are available and choose the most appropriate one.

### Dependencies

The application requires the following Python packages:

- `psycopg2-binary` or alternatives (`pg8000`, `sqlite3`): For database interaction
- `rich`: For enhanced terminal output
- `colorama`: For colored terminal text
- Platform-specific packages are installed automatically
- `rich`: For enhanced terminal output formatting
- `prompt_toolkit`: For improved command line interface

### Running the Application

#### On Windows

```bash
.\start_learning.bat
```

#### On macOS

```bash
# Make the macOS script executable (only once)
chmod +x start_learning_mac.command

# Then you can double-click start_learning_mac.command file
# OR run it from terminal:
./start_learning_mac.command
```

#### On Linux and other Unix systems

```bash
chmod +x start_learning.sh
./start_learning.sh
```

## Project Structure

The project has been organized in a modular structure to improve maintainability, error handling, and expandability:

```
DVD Rental/
├── app/                          # Main application package
│   ├── controllers/              # Controllers for handling user interactions
│   │   └── cli_controller.py     # Main CLI controller
│   ├── data/                     # Data files
│   │   ├── exercises_data.py     # SQL exercises data
│   │   └── qa_data.py            # Q&A questions data
│   ├── models/                   # Domain models
│   │   └── module.py             # Module model
│   ├── services/                 # Services for business logic
│   │   ├── exercise_service.py   # Exercise and quiz service
│   │   └── module_service.py     # Module management service
│   ├── utils/                    # Utility functions
│   │   ├── database.py           # Database utilities
│   │   ├── dependencies.py       # Dependency management utilities
│   │   └── formatting.py         # Terminal formatting utilities
│   ├── config.py                 # Application configuration
│   └── main.py                   # Main entry point
├── venv/                         # Virtual environment (created automatically)
├── requirements.txt              # Python dependencies
├── 01_Basic_SQL/                 # Basic SQL concept examples
│   └── *.sql                     # SQL example files
├── 02_Intermediate_SQL/          # Intermediate SQL concept examples
│   └── *.sql                     # SQL example files
├── 03_Advanced_SQL/              # Advanced SQL concept examples
│   └── *.sql                     # SQL example files
├── extra/                        # Extra files
│   └── ...                       # Additional files and resources
├── start_sql_learning.bat        # Launcher script for Windows
└── README.md                     # This README file
```

## Features

- **Modular Structure**: Code is organized into separate modules with clear responsibilities
- **MVC Architecture**: Controllers, Models, and Services are separated for better maintainability
- **Improved Error Handling**: Centralized error handling with informative messages
- **Expandable Design**: Easy to add new features or extend existing functionality
- **Interactive Learning**: Exercises, quizzes, and immediate feedback
- **Progress Tracking**: Work through modules with clear progress indicators

## Overview

The DVD Rental learning system is designed to provide a structured approach to learning SQL through:

1. **Organized SQL Examples**: 28 SQL files covering basic to advanced concepts
2. **Module-Based Learning**: SQL files organized by difficulty (Basic, Intermediate, Advanced)
3. **Interactive CLI**: Python-based learning tool with exercises, quizzes, and Q&A
4. **Progressive Learning**: Start with simple queries and advance to complex analytics

## Directory Structure

```
DVD Rental/
├── 01_Basic_SQL/                 # Basic SQL concepts
│   ├── 0_setup_script.sql        # Initial database setup
│   ├── 1_table_creation.sql      # DDL for table creation
│   ├── 2_data_insertion.sql      # Sample data insertion
│   ├── 3_basic_queries.sql       # Simple SELECT statements
│   ├── 4_filtering_with_subqueries.sql   # WHERE conditions
│   ├── 5_joins.sql               # Table joins
│   ├── 6_sorting_and_ordering.sql        # ORDER BY examples
│   ├── 7_aggregation_and_grouping.sql    # GROUP BY and aggregates
│   ├── 8_dvd_rental_queries.sql  # DVD-specific queries
│   └── 9_advanced_filtering.sql  # LIKE, IN, BETWEEN, etc.
│
├── 02_Intermediate_SQL/          # Intermediate SQL concepts
│   ├── 10_case_statements.sql    # Conditional logic
│   ├── 11_advanced_joins.sql     # Advanced join techniques
│   ├── 12_window_functions.sql   # Window functions (ROW_NUMBER, RANK, etc.)
│   ├── 13_common_table_expressions.sql   # WITH clause for temp results
│   ├── 14_dvd_rental_advanced.sql        # Advanced DVD rental queries
│   ├── 15_indexing_performance.sql       # Query optimization
│   ├── 16_stored_procedures_functions.sql # User-defined functions
│   ├── 17_views.sql              # Views and materialized views
│   ├── 18_transactions.sql       # Transaction management
│   └── 19_data_modification.sql  # INSERT, UPDATE, DELETE
│
├── 03_Advanced_SQL/              # Advanced SQL techniques
│   ├── 20_date_time_functions.sql        # Date/time manipulation
│   ├── 21_json_array_operations.sql      # JSON and array data types
│   ├── 22_recursive_queries.sql  # Hierarchical data queries
│   ├── 23_analytical_queries.sql # Business analytics
│   ├── 24_advanced_sorting_filtering.sql # Advanced data discovery
│   ├── 25_data_visualization_queries.sql # Visualization prep
│   ├── 26_business_intelligence.sql      # Decision support queries
│   ├── 27_mathematical_functions.sql     # Mathematical operations
│   └── 28_string_functions.sql   # Text processing techniques
│
├── sql_learn_updated.py          # Interactive learning CLI
├── start_learning.bat            # Launcher script for Windows
├── SQL_Learning_Guide.md         # Structured learning content with exercises
├── dvdrental.tar                 # PostgreSQL database backup
└── restore.sql                   # Database restore script
```

## Interactive Learning CLI

The repository includes a powerful command-line tool for interactive learning:

- **Interactive Q&A**: Test your knowledge with quizzes tailored to each module
- **Guided Exercises**: Practice SQL with step-by-step exercises and instant feedback
- **Query Execution**: Run SQL directly against your local DVD Rental database
- **Progress Tracking**: Work through modules in sequence with clear progress indicators

### Getting Started with the CLI

1. **Prerequisites**:
   - PostgreSQL installed (the batch file is configured for version 17)
   - Python 3.6 or higher
   - DVD Rental database imported

2. **Import the Database**:
   ```sql
   createdb dvdrental
   pg_restore -U postgres -d dvdrental dvdrental.tar
   ```

3. **Launch the Learning System**:
   - Double-click `start_learning.bat` or run `python sql_learn_updated.py`
   - Follow the on-screen instructions to navigate through modules and exercises

### CLI Commands

- **Navigation Commands**:
  - `list modules` - Show all available learning modules
  - `use module <name>` - Select a module to work with (e.g., `use module 01_Basic_SQL`)
  - `list files` - Show SQL files in the current module
  - `list exercises` - Show exercises in the current module

- **Learning Commands**:
  - `start exercise <num>` - Begin a specific exercise
  - `start quiz` - Begin a quiz with the current module's questions
  - `run <sql>` - Execute SQL query against the database
  - `show file <name>` - Display the content of a SQL file
  - `hint` - Get a hint for the current exercise
  - `solution` - View the solution for the current exercise

- **General Commands**:
  - `help` - Display help information
  - `exit` - Quit the learning system

## Learning Modules

### Module 1: SQL Basics (01_Basic_SQL)
Files 0-9: Basic SQL concepts for beginners

- **Key Concepts**:
  - SELECT, FROM, WHERE clauses
  - Basic filtering and conditions
  - Table joins (INNER, LEFT, RIGHT)
  - Sorting and ordering results
  - Aggregation functions and grouping

### Module 2: Intermediate SQL (02_Intermediate_SQL)
Files 10-19: More advanced SQL concepts for intermediate users

- **Key Concepts**:
  - CASE statements for conditional logic
  - Advanced join techniques
  - Window functions for analytics
  - Common Table Expressions (CTEs)
  - Database optimization
  - Transactions and concurrency

### Module 3: Advanced SQL (03_Advanced_SQL)
Files 20-28: Advanced SQL techniques for experienced users

- **Key Concepts**:
  - Date/time functions
  - JSON and array operations
  - Recursive queries for hierarchical data
  - Business intelligence queries
  - Mathematical and string functions
  - Advanced analytics

## Database Schema

The DVD Rental database contains 15 tables that model a DVD rental store business, with approximately:

- 600+ movies
- 200+ actors
- 600+ customers
- 16,000+ rental records
- 14,000+ payment records

**Key tables include**:

- **customer**: Customer information
- **film**: Movie details
- **actor**: Actor information
- **inventory**: Film copies in inventory
- **rental**: Rental records
- **payment**: Payment transactions
- **store**: Store locations
- **staff**: Employee information
- **category**: Film categories

## Example CLI Session

```
sql-learn> list modules
Available Learning Modules:
  01_Basic_SQL: Basic SQL Concepts (10 files, 5 exercises, 5 quiz questions)
  02_Intermediate_SQL: Intermediate SQL Concepts (10 files, 5 exercises, 5 quiz questions)
  03_Advanced_SQL: Advanced SQL Concepts (9 files, 5 exercises, 5 quiz questions)

sql-learn> use module 01_Basic_SQL
Selected Module: 01_Basic_SQL - Basic SQL Concepts

sql-learn> list files
SQL Files in 01_Basic_SQL: Basic SQL Concepts
  1. 0_setup_script.sql - Setup Script
  2. 1_table_creation.sql - Table Creation
  3. 2_data_insertion.sql - Data Insertion
  ...

sql-learn> start exercise 1
Exercise: Basic SELECT Query

Task:
Write a query to retrieve the first and last names of all customers.

Type your SQL query and run it with the 'run' command.
Need a hint? Type 'hint'.
When you're ready to see the solution, type 'solution'.

exercise> run SELECT first_name, last_name FROM customer;

Query executed successfully:

 first_name | last_name  
------------+------------
 MARY       | SMITH
 PATRICIA   | JOHNSON
 LINDA      | WILLIAMS
 ...

Great job! Your solution is very close to the expected one.

exercise> start quiz

Starting Quiz for 01_Basic_SQL: Basic SQL Concepts
This quiz contains 5 questions.
Type your answer after each question and press Enter.
Type 'skip' to move to the next question.

Question: What SQL command is used to retrieve data from a database?
(Type your answer below)
quiz> SELECT

Correct! 
The SELECT statement is used to query and retrieve data from a database. It's the most commonly used SQL command.
```

## Customization

- Edit the `sql_learn_updated.py` file to configure database connection settings
- Add new exercises and quiz questions by modifying the `SQL_EXERCISES` and `QA_DATABASE` dictionaries
- Create your own SQL example files following the naming convention

## About the PostgreSQL DVD Rental Database

This is a sample database commonly used for learning SQL. It represents a DVD rental store with films, actors, customers and rental information.

The DVD Rental database is a great resource for learning SQL because:
1. It has a realistic business context
2. It includes multiple connected tables with various relationships
3. It contains enough data to write meaningful queries
4. It allows practicing both simple and complex SQL techniques
