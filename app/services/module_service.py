"""
Module service for managing SQL learning modules
This service provides access to learning modules, exercises, and examples
that can be expanded to cover different databases and SQL concepts.
"""

import os
import textwrap
import shutil
from collections import defaultdict

from app.models.module import Module
from app.data.qa_data import QA_DATABASE
from app.data.exercises_data import SQL_EXERCISES
from app.utils.formatting import (
    print_success, print_error, print_warning, print_info, 
    Colors
)

# Default modules - can be extended for other databases
DEFAULT_MODULES = [
    ("01_Basic_SQL", "Basic SQL Concepts"),
    ("02_Intermediate_SQL", "Intermediate SQL Concepts"),
    ("03_Advanced_SQL", "Advanced SQL Concepts")
]


class ModuleService:
    """Service for managing SQL learning modules"""
    
    def __init__(self):
        """Initialize the module service"""
        self.modules = self._load_modules()
        self.terminal_width = shutil.get_terminal_size().columns
        
    def _load_modules(self):
        """Load all modules and exercises from the directory structure"""
        modules = {}
        
        # Use the default module directories
        # This can be customized for different databases or learning paths
        
        # Load modules and their SQL files
        for dir_name, module_name in DEFAULT_MODULES:
            module_path = os.path.join(".", dir_name)
            
            # Create a new module
            module = Module(dir_name, module_name, module_path)
            
            # Add SQL files to the module
            if os.path.exists(module_path):
                try:
                    for filename in sorted(os.listdir(module_path)):
                        if filename.endswith(".sql"):
                            module.add_file(filename)
                except Exception as e:
                    print_warning(
                        f"Could not load files from {module_path}: {e}"
                    )
            
            # Add exercises from the exercise database
            exercises = SQL_EXERCISES.get(dir_name, [])
            for exercise in exercises:
                module.add_exercise(exercise)
            
            # Add Q&A questions
            questions = QA_DATABASE.get(dir_name, [])
            for question in questions:
                module.add_question(question)
            
            # Add the module to the modules dictionary
            modules[dir_name] = module
            
        return modules
    
    def get_module(self, module_name):
        """Get a module by name"""
        return self.modules.get(module_name)
    
    def get_all_modules(self):
        """Get all modules"""
        return self.modules
    
    def get_module_names(self):
        """Get the names of all modules"""
        return sorted(list(self.modules.keys()))
    
    def list_modules(self, current_module=None):
        """Print a list of all modules"""
        print(f"\n{Colors.BLUE}{Colors.BOLD}Available Learning Modules:"
              f"{Colors.END}")
              
        for name, module in sorted(self.modules.items()):
            if current_module == name:
                print(f"  {Colors.GREEN}▶ {module}{Colors.END}")
            else:
                print(f"  {module}")
        print()
    
    def list_files(self, module):
        """List SQL files in a module"""
        print(
            f"\n{Colors.BLUE}{Colors.BOLD}SQL Files in {module.name}: "
            f"{module.display_name}{Colors.END}"
        )
        
        if not module.files:
            print(
                f"  {Colors.WARNING}No SQL files found in this module."
                f"{Colors.END}"
            )
        else:
            for idx, file_info in enumerate(module.files, 1):
                print(f"  {idx}. {file_info['filename']} - {file_info['name']}")
        print()
    
    def list_exercises(self, module):
        """List exercises in a module"""
        print(
            f"\n{Colors.BLUE}{Colors.BOLD}Exercises in {module.name}: "
            f"{module.display_name}{Colors.END}"
        )
        
        if not module.exercises:
            print(
                f"  {Colors.WARNING}No exercises found in this module."
                f"{Colors.END}"
            )
        else:
            for idx, exercise in enumerate(module.exercises, 1):
                print(
                    f"  {idx}. {exercise['title']} - "
                    f"{exercise['description'][:60]}..."
                )
        print()
    
    def display_sql_file(self, file_path):
        """Display the content of a SQL file"""
        try:
            with open(file_path, "r", encoding="utf-8") as f:
                content = f.read()
            
            file_name = os.path.basename(file_path)
            print(f"\n{Colors.CYAN}{Colors.BOLD}File: {file_name}{Colors.END}")
            print(f"\n{Colors.GREEN}{content}{Colors.END}")
            return True
        except Exception as e:
            print_error(f"Error reading file: {e}")
            return False
