"""
CLI controller for the SQL Learning CLI application
"""

import os
import sys
import textwrap
import shutil

from app.services.module_service import ModuleService
from app.services.exercise_service import ExerciseService
from app.utils.database import setup_database_connection
from app.utils.formatting import (
    Colors, print_success, print_error, print_warning, print_info, print_header,
    print_bold
)


class CLIController:
    """Controller for the SQL Learning CLI"""
    
    def __init__(self):
        """Initialize the CLI controller"""
        self.module_service = ModuleService()
        self.exercise_service = ExerciseService()
        self.current_module = None
        self.mode = "browse"  # browse, exercise, quiz
        self.terminal_width = shutil.get_terminal_size().columns
    
    def display_welcome(self):
        """Display welcome message and instructions"""
        # Calculate sizes based on terminal width
        term_width = self.terminal_width
        box_width = min(term_width - 4, 80)  # Leave some margin
        
        # Draw fancy box with title
        print("\n")
        print(f"{Colors.CYAN}╔{'═' * (box_width - 2)}╗{Colors.END}")
        print(f"{Colors.CYAN}║{Colors.END}{Colors.BLUE}{Colors.BOLD}{'SQL LEARNING CLI':^{box_width - 2}}{Colors.END}{Colors.CYAN}║{Colors.END}")
        print(f"{Colors.CYAN}╚{'═' * (box_width - 2)}╝{Colors.END}")
        
        # Welcome message with nicer formatting
        print(f"\n{Colors.BLUE}{Colors.BOLD}✨ Welcome to the Interactive SQL Learning System! ✨{Colors.END}\n")
              
        # Description with better formatting
        desc = ("This tool will guide you through learning SQL concepts with "
               "practical examples and exercises. You'll explore various SQL "
               "techniques from basic to advanced, using the DVD Rental sample "
               "database as a learning platform, with interactive exercises, Q&A "
               "sessions, and immediate feedback.")
        
        for line in textwrap.wrap(desc, width=box_width):
            print(f"  {line}")
        
        # Commands section with modern box styling
        print(f"\n{Colors.CYAN}┌{'─' * (box_width - 2)}┐{Colors.END}")
        print(f"{Colors.CYAN}│{Colors.BOLD}{' Available Commands':^{box_width - 2}}{Colors.END}{Colors.CYAN}│{Colors.END}")
        print(f"{Colors.CYAN}├{'─' * (box_width - 2)}┤{Colors.END}")
        
        # Command list with colorful formatting and icons
        commands = [
            ("📋", "list modules", "Show all available learning modules"),
            ("📁", "use module <n>", "Select a module to work with"),
            ("📑", "list files", "Show SQL files in the current module"),
            ("📄", "show file <n>", "Display the content of a SQL file"),
            ("🏋️", "list exercises", "Show exercises in the current module"),
            ("🚀", "start exercise <num>", "Begin the specified exercise"),
            ("❓", "start quiz", "Begin a quiz with the current module's questions"),
            ("⚡", "run <sql>", "Execute SQL query against the database"),
            ("📚", "help", "Show this help message"),
            ("🚪", "exit", "Exit the learning system")
        ]
        
        # Calculate column widths for proper alignment
        icon_col_width = 3  # Fixed width for emoji + space
        cmd_col_width = max(len(cmd[1]) for cmd in commands) + 2
        desc_col_width = box_width - cmd_col_width - icon_col_width - 5
        
        for icon, cmd, desc in commands:
            # Create each section of the line separately
            icon_part = f"{icon} "
            cmd_part = f"{Colors.GREEN}{cmd:<{cmd_col_width}}{Colors.END}"
            
            # Ensure description fits and is properly aligned
            if len(desc) > desc_col_width:
                desc = desc[:desc_col_width-3] + "..."
            desc_part = desc.ljust(desc_col_width)
            
            # Print the full line with proper spacing
            print(f"{Colors.CYAN}│{Colors.END} {icon_part}{cmd_part}{desc_part} {Colors.CYAN}│{Colors.END}")
        
        print(f"{Colors.CYAN}└{'─' * (box_width - 2)}┘{Colors.END}")
        
        # Getting started section
        print(f"\n{Colors.GREEN}{Colors.BOLD}🔍 Getting Started:{Colors.END}")
        print(f"  {Colors.CYAN}→{Colors.END} Type '{Colors.BOLD}list modules{Colors.END}' to see available learning modules.")
        print(f"  {Colors.CYAN}→{Colors.END} Use '{Colors.BOLD}help{Colors.END}' anytime to see this menu again.\n")
    
    def list_modules(self):
        """List all available modules"""
        current_module_name = self.current_module.name if self.current_module else None
        self.module_service.list_modules(current_module_name)
    
    def use_module(self, module_name):
        """Select a module to work with"""
        module = self.module_service.get_module(module_name)
        if module:
            self.current_module = module
            print_success(f"Selected Module: {module.name} - {module.display_name}")
            self.mode = "browse"
            self.list_files()
            return True
        else:
            print_error(f"Module '{module_name}' not found.")
            self.list_modules()
            return False
    
    def list_files(self):
        """List SQL files in the current module"""
        if not self.current_module:
            print_warning("Please select a module first using 'use module <n>'.")
            return False
            
        self.module_service.list_files(self.current_module)
        return True
    
    def show_file(self, file_id):
        """Show the content of a SQL file"""
        if not self.current_module:
            print_warning("Please select a module first using 'use module <n>'.")
            return False
            
        file_info = self.current_module.get_file_by_name(file_id)
        if file_info:
            return self.module_service.display_sql_file(file_info["path"])
        else:
            print_error(f"File '{file_id}' not found in the current module.")
            return False
    
    def list_exercises(self):
        """List exercises in the current module"""
        if not self.current_module:
            print_warning("Please select a module first using 'use module <n>'.")
            return False
            
        self.module_service.list_exercises(self.current_module)
        return True
    
    def start_exercise(self, exercise_num):
        """Begin a specific exercise"""
        if not self.current_module:
            print_warning("Please select a module first using 'use module <n>'.")
            return False
            
        try:
            exercise_idx = int(exercise_num) - 1
            success = self.exercise_service.start_exercise(
                self.current_module, exercise_idx
            )
            if success:
                self.mode = "exercise"
            return success
        except ValueError:
            print_error("Please provide a valid exercise number.")
            return False
    
    def show_exercise_hint(self):
        """Show a hint for the current exercise"""
        if self.mode != "exercise":
            print_warning("No active exercise. Start an exercise first with "
                         "'start exercise <num>'.")
            return False
            
        return self.exercise_service.show_exercise_hint()
    
    def show_exercise_solution(self):
        """Show the solution for the current exercise"""
        if self.mode != "exercise":
            print_warning("No active exercise. Start an exercise first with "
                         "'start exercise <num>'.")
            return False
            
        return self.exercise_service.show_exercise_solution()
    
    def start_quiz(self):
        """Start a quiz with questions from the current module"""
        if not self.current_module:
            print_warning("Please select a module first using 'use module <n>'.")
            return False
            
        success = self.exercise_service.start_quiz(self.current_module)
        if success:
            self.mode = "quiz"
        return success
    
    def check_quiz_answer(self, answer):
        """Check the user's answer to the current quiz question"""
        if self.mode != "quiz":
            print_warning("No active quiz. Start a quiz first with 'start quiz'.")
            return False
            
        result = self.exercise_service.check_quiz_answer(answer)
        if not result:
            # Quiz is over
            self.mode = "browse"
        return True
    
    def run_query(self, query):
        """Execute a SQL query against the database"""
        return self.exercise_service.run_query(query)
    
    def display_help(self):
        """Display the help message with available commands"""
        # Box dimensions
        box_width = 70
        
        print(f"\n{Colors.CYAN}┌{'─' * (box_width - 2)}┐{Colors.END}")
        header = ' Available Commands'
        center_header = header.center(box_width - 2)
        print(f"{Colors.CYAN}│{Colors.BOLD}{center_header}{Colors.END}{Colors.CYAN}│{Colors.END}")
        print(f"{Colors.CYAN}├{'─' * (box_width - 2)}┤{Colors.END}")
        
        # Command list with colorful formatting and icons
        commands = [
            ("📋", "list modules", "Show all available learning modules"),
            ("📁", "use module <n>", "Select a module to work with"),
            ("📑", "list files", "Show SQL files in the current module"),
            ("📄", "show file <n>", "Display the content of a SQL file"),
            ("🏋️", "list exercises", "Show exercises in the current module"),
            ("🚀", "start exercise <num>", "Begin the specified exercise"),
            ("❓", "start quiz", "Begin a quiz on current module"),
            ("⚡", "run <sql>", "Execute SQL query against the database"),
            ("📚", "help", "Show this help message"),
            ("🚪", "exit", "Exit the learning system")
        ]
        
        # Add mode-specific commands
        if self.mode == "exercise":
            commands.insert(6, ("💡", "hint", "Get a hint for the current exercise"))
            commands.insert(7, 
                          ("✅", "solution", "Show the solution for current exercise"))
        
        # Calculate column widths for proper alignment
        icon_col_width = 3  # Fixed width for emoji + space
        cmd_col_width = max(len(cmd[1]) for cmd in commands) + 2
        desc_col_width = box_width - cmd_col_width - icon_col_width - 5
        
        for icon, cmd, desc in commands:
            # Create each section of the line separately
            icon_part = f"{icon} "
            cmd_part = f"{Colors.GREEN}{cmd:<{cmd_col_width}}{Colors.END}"
            
            # Ensure description fits and is properly aligned
            if len(desc) > desc_col_width:
                desc = desc[:desc_col_width-3] + "..."
            desc_part = desc.ljust(desc_col_width)
            
            # Print the full line with proper spacing
            line = f"{Colors.CYAN}│{Colors.END} {icon_part}"
            line += f"{cmd_part}{desc_part} {Colors.CYAN}│{Colors.END}"
            print(line)
        
        print(f"{Colors.CYAN}└{'─' * (box_width - 2)}┘{Colors.END}\n")
            
    def process_command(self, cmd):
        """Process a user command"""
        # Handle empty commands
        if not cmd.strip():
            return True
            
        # Process commands based on current mode
        if self.mode == "quiz" and cmd.lower() not in ["exit", "quit", "help"]:
            return self.check_quiz_answer(cmd)
            
        # Standard commands
        if cmd.lower() == "exit" or cmd.lower() == "quit":
            print_success("Goodbye! Happy SQL learning!")
            return False
            
        elif cmd.lower() == "help":
            self.display_help()
            
        elif cmd.lower() == "list modules":
            self.list_modules()
            
        elif cmd.lower().startswith("use module "):
            module_name = cmd[11:].strip()
            self.use_module(module_name)
            
        elif cmd.lower() == "list files":
            self.list_files()
            
        elif cmd.lower().startswith("show file "):
            file_id = cmd[10:].strip()
            self.show_file(file_id)
            
        elif cmd.lower() == "list exercises":
            self.list_exercises()
            
        elif cmd.lower().startswith("start exercise "):
            ex_num = cmd[15:].strip()
            self.start_exercise(ex_num)
            
        elif cmd.lower() == "start quiz":
            self.start_quiz()
            
        elif cmd.lower() == "hint" and self.mode == "exercise":
            self.show_exercise_hint()
            
        elif cmd.lower() == "solution" and self.mode == "exercise":
            self.show_exercise_solution()
            
        elif cmd.lower().startswith("run "):
            query = cmd[4:].strip()
            self.run_query(query)
            
        else:
            print_warning("Unknown command. Type 'help' for available commands.")
            
        return True
    
    def run_cli(self):
        """Run the interactive CLI loop"""
        try:
            # Display welcome message
            self.display_welcome()
            
            # Main CLI loop
            running = True
            while running:
                try:
                    # Different prompt based on mode with modern styling
                    prefix = f"{Colors.CYAN}❯ {Colors.BLUE}{Colors.BOLD}"
                    suffix = f"{Colors.END} {Colors.GREEN}➜{Colors.END} "
                    
                    prompt = f"{prefix}sql-learn{suffix}"  # Default prompt
                    if self.mode == "browse":
                        prompt = f"{prefix}sql-learn{suffix}"
                    elif self.mode == "exercise":
                        prompt = f"{prefix}exercise{suffix}"
                    elif self.mode == "quiz":
                        prompt = f"{prefix}quiz{suffix}"
                        
                    # Get user input
                    cmd = input(prompt).strip()
                    
                    # Process the command
                    running = self.process_command(cmd)
                    
                except KeyboardInterrupt:
                    print("\n\nUse 'exit' to quit.")
                except (ValueError, TypeError) as e:
                    print_error(f"Input error: {e}")
                except ImportError as e:
                    print_error(f"Module error: {e}")
                except IOError as e:
                    print_error(f"I/O error: {e}")
                except Exception as e:
                    print_error(f"Error: {e}")
                    print_error("Please report this issue.")
        except (ValueError, TypeError) as e:
            print_error(f"Fatal input error: {e}")
            return False
        except IOError as e:
            print_error(f"Fatal I/O error: {e}")
            return False
        except Exception as e:
            print_error(f"Fatal error: {e}")
            print_error("Please report this issue.")
            return False
            
        return True
