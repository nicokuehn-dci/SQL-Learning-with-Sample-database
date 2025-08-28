"""
Exercise service for managing SQL exercises and quizzes
"""

import random
import textwrap
import shutil

from app.utils.formatting import (
    Colors, print_success, print_error, print_warning, print_info, print_bold,
    format_bold, format_success, format_error, format_warning, format_info
)
from app.utils.database import execute_query


class ExerciseService:
    """Service for managing SQL exercises and quizzes"""
    
    def __init__(self):
        """Initialize the exercise service"""
        self.current_exercise = None
        self.terminal_width = shutil.get_terminal_size().columns
        self.quiz_questions = []
        self.current_question = None
        self.quiz_score = 0
        self.quiz_total = 0
    
    def start_exercise(self, module, exercise_idx):
        """Begin a specific exercise"""
        try:
            if 0 <= exercise_idx < len(module.exercises):
                exercise = module.exercises[exercise_idx]
                self.current_exercise = {
                    "module": module.name,
                    "index": exercise_idx,
                    "exercise": exercise
                }
                
                # Calculate terminal width for box drawing
                term_width = min(100, self.terminal_width)
                
                # Draw exercise box
                print(f"\n{Colors.CYAN}┌{'─' * (term_width - 2)}┐{Colors.END}")
                header = f" Exercise: {exercise['title']} "
                center_header = header.center(term_width - 2)
                box_line = f"{Colors.CYAN}│{Colors.BOLD}{center_header}"
                box_line += f"{Colors.END}{Colors.CYAN}│{Colors.END}"
                print(box_line)
                print(f"{Colors.CYAN}└{'─' * (term_width - 2)}┘{Colors.END}")
                
                # Task description with nice formatting
                print(f"\n{Colors.BOLD}🎯 Task:{Colors.END}")
                task_desc = textwrap.fill(
                    exercise["description"], width=self.terminal_width)
                print(f"{Colors.YELLOW}{task_desc}{Colors.END}")
                
                # Instructions with icons
                print(f"\n{Colors.GREEN}┌{'─' * (term_width - 2)}┐{Colors.END}")
                header = " Instructions "
                center_header = header.center(term_width - 2)
                box_line = f"{Colors.GREEN}│{Colors.BOLD}{center_header}"
                box_line += f"{Colors.END}{Colors.GREEN}│{Colors.END}"
                print(box_line)
                print(f"{Colors.GREEN}├{'─' * (term_width - 2)}┤{Colors.END}")
                print(f"{Colors.GREEN}│{Colors.END} ⚡ Type SQL query and run with 'run'")
                print(f"{Colors.GREEN}│{Colors.END} 💡 Need help? Type 'hint'")
                print(f"{Colors.GREEN}│{Colors.END} ✅ Type 'solution' to see answer")
                print(f"{Colors.GREEN}└{'─' * (term_width - 2)}┘{Colors.END}")
                      
                return True
            else:
                print_error(f"Exercise {exercise_idx + 1} not found in this module.")
                return False
        except Exception as e:
            print_error(f"Error starting exercise: {e}")
            return False
    
    def show_exercise_hint(self):
        """Show a hint for the current exercise"""
        if not self.current_exercise:
            print_warning("No active exercise. Start an exercise first with "
                         "'start exercise <num>'.")
            return False
            
        exercise = self.current_exercise["exercise"]
        
        print(f"\n{Colors.CYAN}{Colors.BOLD}Hint for: "
              f"{exercise['title']}{Colors.END}")
        print(textwrap.fill(exercise["hint"], width=self.terminal_width))
        return True
    
    def show_exercise_solution(self):
        """Show the solution for the current exercise"""
        if not self.current_exercise:
            print_warning("No active exercise. Start an exercise first with "
                         "'start exercise <num>'.")
            return False
            
        exercise = self.current_exercise["exercise"]
        
        print(f"\n{Colors.CYAN}{Colors.BOLD}Solution for: "
              f"{exercise['title']}{Colors.END}")
              
        print(f"\n{Colors.BOLD}Task:{Colors.END}")
        print(textwrap.fill(exercise["description"], width=self.terminal_width))
        
        print(f"\n{Colors.BOLD}Solution:{Colors.END}")
        print(f"{Colors.GREEN}{exercise['solution']}{Colors.END}")
        return True
    
    def check_solution(self, user_query, solution_query):
        """Check if user's query is similar to the solution"""
        # Normalize queries for comparison 
        # (remove extra whitespace, convert to lowercase)
        import re
        
        def normalize(q):
            return re.sub(r'\s+', ' ', q.lower()).strip()
        
        user_normalized = normalize(user_query)
        solution_normalized = normalize(solution_query)
        
        # Simple check for key components of the solution
        solution_keywords = set(re.findall(r'\b\w+\b', solution_normalized))
        user_keywords = set(re.findall(r'\b\w+\b', user_normalized))
        
        # Calculate similarity score
        common_keywords = solution_keywords.intersection(user_keywords)
        similarity = (len(common_keywords) / len(solution_keywords) 
                     if solution_keywords else 0)
        
        if similarity >= 0.8:
            print_success(
                "Great job! Your solution is very close to the expected one."
            )
        elif similarity >= 0.6:
            print_info(
                "Good attempt! Your solution has many similarities with the "
                "expected one."
            )
        elif similarity >= 0.4:
            print_warning(
                "Your solution has some similarities with the expected one, "
                "but might be missing key elements."
            )
        else:
            print_warning(
                "Your solution differs significantly from the expected one. "
                "Type 'solution' to compare."
            )
        
        return similarity
    
    def start_quiz(self, module):
        """Start a quiz with questions from the current module"""
        if not module.questions:
            print_warning("No quiz questions available for this module.")
            return False
            
        # Shuffle questions and select up to 5
        self.quiz_questions = module.questions.copy()
        random.shuffle(self.quiz_questions)
        self.quiz_questions = self.quiz_questions[:min(5, len(self.quiz_questions))]
        self.quiz_score = 0
        self.quiz_total = len(self.quiz_questions)
        
        # Calculate terminal width for box drawing
        term_width = min(100, self.terminal_width)
        
        # Draw quiz header box
        print(f"\n{Colors.CYAN}┌{'─' * (term_width - 2)}┐{Colors.END}")
        header = f" Quiz: {module.name} - {module.display_name} "
        center_header = header.center(term_width - 2)
        box_line = f"{Colors.CYAN}│{Colors.BOLD}{center_header}"
        box_line += f"{Colors.END}{Colors.CYAN}│{Colors.END}"
        print(box_line)
        print(f"{Colors.CYAN}└{'─' * (term_width - 2)}┘{Colors.END}")
        
        # Quiz instructions with icons
        print(f"\n{Colors.YELLOW}┌{'─' * (term_width - 2)}┐{Colors.END}")
        header = " Instructions "
        center_header = header.center(term_width - 2)
        box_line = f"{Colors.YELLOW}│{Colors.BOLD}{center_header}"
        box_line += f"{Colors.END}{Colors.YELLOW}│{Colors.END}"
        print(box_line)
        print(f"{Colors.YELLOW}├{'─' * (term_width - 2)}┤{Colors.END}")
        print(f"{Colors.YELLOW}│{Colors.END} 📝 This quiz contains " 
             f"{len(self.quiz_questions)} questions")
        print(f"{Colors.YELLOW}│{Colors.END} ⌨️  Type answer after each question")
        print(f"{Colors.YELLOW}│{Colors.END} ⏭️  Type 'skip' to move to next question")
        print(f"{Colors.YELLOW}└{'─' * (term_width - 2)}┘{Colors.END}\n")
        
        # Show the first question
        self._show_next_quiz_question()
        return True
    
    def _show_next_quiz_question(self):
        """Show the next quiz question"""
        if not self.quiz_questions:
            # Calculate terminal width for box drawing
            term_width = min(100, self.terminal_width)
            
            # Quiz completed box
            print(f"\n{Colors.GREEN}┌{'─' * (term_width - 2)}┐{Colors.END}")
            header = " Quiz Completed! "
            center_header = header.center(term_width - 2)
            box_line = f"{Colors.GREEN}│{Colors.BOLD}{center_header}"
            box_line += f"{Colors.END}{Colors.GREEN}│{Colors.END}"
            print(box_line)
            
            # Calculate score percentage
            score_pct = int(self.quiz_score/self.quiz_total*100)
            score_text = f"Your score: {self.quiz_score}/{self.quiz_total} ({score_pct}%)"
            center_score = score_text.center(term_width - 2)
            print(f"{Colors.GREEN}│{Colors.END} {center_score} {Colors.GREEN}│{Colors.END}")
            print(f"{Colors.GREEN}└{'─' * (term_width - 2)}┘{Colors.END}\n")
            
            # Reset quiz state
            self.current_question = None
            return False
            
        # Calculate terminal width for box drawing
        term_width = min(100, self.terminal_width)
        
        # Show question in a nice box
        self.current_question = self.quiz_questions.pop(0)
        
        # Question box
        print(f"{Colors.BLUE}┌{'─' * (term_width - 2)}┐{Colors.END}")
        header = " Question "
        center_header = header.center(term_width - 2)
        box_line = f"{Colors.BLUE}│{Colors.BOLD}{center_header}"
        box_line += f"{Colors.END}{Colors.BLUE}│{Colors.END}"
        print(box_line)
        print(f"{Colors.BLUE}├{'─' * (term_width - 2)}┤{Colors.END}")
        
        # Question text - wrap if needed
        question_text = textwrap.fill(
            self.current_question['question'], 
            width=term_width-6
        )
        for line in question_text.split('\n'):
            print(f"{Colors.BLUE}│{Colors.END}  {line}{' ' * (term_width - 4 - len(line))}{Colors.BLUE}│{Colors.END}")
        
        print(f"{Colors.BLUE}├{'─' * (term_width - 2)}┤{Colors.END}")
        print(f"{Colors.BLUE}│{Colors.END} {Colors.CYAN}⌨️  Type your answer below:{Colors.END}{' ' * (term_width - 28)}{Colors.BLUE}│{Colors.END}")
        print(f"{Colors.BLUE}└{'─' * (term_width - 2)}┘{Colors.END}")
        return True
    
    def check_quiz_answer(self, answer):
        """Check the user's answer to the current quiz question"""
        if not self.current_question:
            return False
            
        correct_answer = self.current_question["answer"].lower()
        user_answer = answer.lower()
        
        # Calculate terminal width for box drawing
        term_width = min(100, self.terminal_width)
        
        if user_answer == "skip":
            # Skipped question box
            print(f"\n{Colors.YELLOW}┌{'─' * (term_width - 2)}┐{Colors.END}")
            header = " Question Skipped "
            center_header = header.center(term_width - 2)
            box_line = f"{Colors.YELLOW}│{Colors.BOLD}{center_header}"
            box_line += f"{Colors.END}{Colors.YELLOW}│{Colors.END}"
            print(box_line)
            print(f"{Colors.YELLOW}├{'─' * (term_width - 2)}┤{Colors.END}")
            print(f"{Colors.YELLOW}│{Colors.END} ✓ Correct answer: " + 
                  f"{self.current_question['answer']}")
            print(f"{Colors.YELLOW}└{'─' * (term_width - 2)}┘{Colors.END}")
            
            # Explanation in a sub-box
            print(f"{Colors.CYAN}┌{'─' * (term_width - 2)}┐{Colors.END}")
            header = " Explanation "
            center_header = header.center(term_width - 2)
            box_line = f"{Colors.CYAN}│{Colors.BOLD}{center_header}"
            box_line += f"{Colors.END}{Colors.CYAN}│{Colors.END}"
            print(box_line)
            print(f"{Colors.CYAN}├{'─' * (term_width - 2)}┤{Colors.END}")
            
            # Wrap explanation text
            explanation_text = textwrap.fill(
                self.current_question['explanation'],
                width=term_width-6
            )
            for line in explanation_text.split('\n'):
                print(f"{Colors.CYAN}│{Colors.END}  {line}")
                
            print(f"{Colors.CYAN}└{'─' * (term_width - 2)}┘{Colors.END}\n")
            
        elif user_answer in correct_answer or correct_answer in user_answer:
            # Correct answer box
            print(f"\n{Colors.GREEN}┌{'─' * (term_width - 2)}┐{Colors.END}")
            header = " Correct! "
            center_header = header.center(term_width - 2)
            box_line = f"{Colors.GREEN}│{Colors.BOLD}{center_header}"
            box_line += f"{Colors.END}{Colors.GREEN}│{Colors.END}"
            print(box_line)
            print(f"{Colors.GREEN}└{'─' * (term_width - 2)}┘{Colors.END}")
            
            # Explanation in a sub-box
            print(f"{Colors.CYAN}┌{'─' * (term_width - 2)}┐{Colors.END}")
            header = " Explanation "
            center_header = header.center(term_width - 2)
            box_line = f"{Colors.CYAN}│{Colors.BOLD}{center_header}"
            box_line += f"{Colors.END}{Colors.CYAN}│{Colors.END}"
            print(box_line)
            print(f"{Colors.CYAN}├{'─' * (term_width - 2)}┤{Colors.END}")
            
            # Wrap explanation text
            explanation_text = textwrap.fill(
                self.current_question['explanation'],
                width=term_width-6
            )
            for line in explanation_text.split('\n'):
                print(f"{Colors.CYAN}│{Colors.END}  {line}")
                
            print(f"{Colors.CYAN}└{'─' * (term_width - 2)}┘{Colors.END}\n")
            self.quiz_score += 1
            
        else:
            # Incorrect answer box
            print(f"\n{Colors.RED}┌{'─' * (term_width - 2)}┐{Colors.END}")
            header = " Incorrect "
            center_header = header.center(term_width - 2)
            box_line = f"{Colors.RED}│{Colors.BOLD}{center_header}"
            box_line += f"{Colors.END}{Colors.RED}│{Colors.END}"
            print(box_line)
            print(f"{Colors.RED}├{'─' * (term_width - 2)}┤{Colors.END}")
            print(f"{Colors.RED}│{Colors.END} ✓ Correct answer: " + 
                  f"{self.current_question['answer']}")
            print(f"{Colors.RED}└{'─' * (term_width - 2)}┘{Colors.END}")
            
            # Explanation in a sub-box
            print(f"{Colors.CYAN}┌{'─' * (term_width - 2)}┐{Colors.END}")
            header = " Explanation "
            center_header = header.center(term_width - 2)
            box_line = f"{Colors.CYAN}│{Colors.BOLD}{center_header}"
            box_line += f"{Colors.END}{Colors.CYAN}│{Colors.END}"
            print(box_line)
            print(f"{Colors.CYAN}├{'─' * (term_width - 2)}┤{Colors.END}")
            
            # Wrap explanation text
            explanation_text = textwrap.fill(
                self.current_question['explanation'],
                width=term_width-6
            )
            for line in explanation_text.split('\n'):
                print(f"{Colors.CYAN}│{Colors.END}  {line}")
                
            print(f"{Colors.CYAN}└{'─' * (term_width - 2)}┘{Colors.END}\n")
        
        return self._show_next_quiz_question()
    
    def run_query(self, query):
        """Execute a SQL query against the database"""
        success, result = execute_query(query)
        
        # Calculate terminal width for box drawing
        term_width = min(100, self.terminal_width)
        
        if success:
            # Draw success box
            print(f"\n{Colors.GREEN}┌{'─' * (term_width - 2)}┐{Colors.END}")
            header = " Query Results "
            center_header = header.center(term_width - 2)
            box_line = f"{Colors.GREEN}│{Colors.BOLD}{center_header}"
            box_line += f"{Colors.END}{Colors.GREEN}│{Colors.END}"
            print(box_line)
            print(f"{Colors.GREEN}└{'─' * (term_width - 2)}┘{Colors.END}")
            
            # Format and print query results
            print(f"\n{Colors.CYAN}{result}{Colors.END}")
            
            # If in exercise mode, check the solution
            if self.current_exercise:
                # Draw solution check box
                print(f"\n{Colors.BLUE}┌{'─' * (term_width - 2)}┐{Colors.END}")
                header = " Solution Check "
                center_header = header.center(term_width - 2)
                box_line = f"{Colors.BLUE}│{Colors.BOLD}{center_header}"
                box_line += f"{Colors.END}{Colors.BLUE}│{Colors.END}"
                print(box_line)
                print(f"{Colors.BLUE}└{'─' * (term_width - 2)}┘{Colors.END}\n")
                
                solution = self.current_exercise["exercise"]["solution"]
                self.check_solution(query, solution)
            
            return True
        else:
            # Draw error box
            print(f"\n{Colors.RED}┌{'─' * (term_width - 2)}┐{Colors.END}")
            header = " Error "
            center_header = header.center(term_width - 2)
            box_line = f"{Colors.RED}│{Colors.BOLD}{center_header}"
            box_line += f"{Colors.END}{Colors.RED}│{Colors.END}"
            print(box_line)
            print(f"{Colors.RED}└{'─' * (term_width - 2)}┘{Colors.END}")
            
            # Format and print error message
            print(f"\n{Colors.RED}{result}{Colors.END}")
            return False
