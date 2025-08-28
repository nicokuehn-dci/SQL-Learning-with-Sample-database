"""
Module model for SQL learning modules
"""

import os
import re


class Module:
    """Represents a SQL learning module"""
    
    def __init__(self, name, display_name, path=None, files=None, 
                 exercises=None, questions=None):
        """Initialize a new module"""
        self.name = name  # e.g., "01_Basic_SQL"
        self.display_name = display_name  # e.g., "Basic SQL Concepts"
        self.path = path or os.path.join(".", name)
        self.files = files or []
        self.exercises = exercises or []
        self.questions = questions or []
    
    @property
    def file_count(self):
        """Get the number of files in the module"""
        return len(self.files)
    
    @property
    def exercise_count(self):
        """Get the number of exercises in the module"""
        return len(self.exercises)
    
    @property
    def question_count(self):
        """Get the number of questions in the module"""
        return len(self.questions)
    
    def add_file(self, filename, name=None, path=None):
        """Add a file to the module"""
        # Generate a display name from the filename if not provided
        if not name:
            name = re.sub(r'^\d+_', '', filename)
            name = re.sub(r'\.sql$', '', name)
            name = name.replace('_', ' ').title()
        
        # Generate the full path if not provided
        if not path:
            path = os.path.join(self.path, filename)
        
        # Add the file to the module's files
        self.files.append({
            "filename": filename,
            "name": name,
            "path": path
        })
    
    def get_file_by_name(self, name):
        """Get a file by name, index, or filename"""
        # Try as index
        if name.isdigit():
            idx = int(name) - 1
            if 0 <= idx < len(self.files):
                return self.files[idx]
        
        # Try as filename
        for file_info in self.files:
            if (file_info["filename"].lower() == name.lower() or 
                file_info["filename"].lower() == name.lower() + '.sql'):
                return file_info
        
        # Try as display name
        for file_info in self.files:
            if file_info["name"].lower() == name.lower():
                return file_info
                
        return None
    
    def add_exercise(self, exercise):
        """Add an exercise to the module"""
        self.exercises.append(exercise)
    
    def add_question(self, question):
        """Add a question to the module"""
        self.questions.append(question)
    
    def __str__(self):
        """String representation of the module"""
        return (f"{self.name}: {self.display_name} ({self.file_count} files, "
                f"{self.exercise_count} exercises, {self.question_count} "
                f"quiz questions)")
