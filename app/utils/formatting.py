"""
Utility functions and classes for the SQL Learning CLI
"""


# Define colors for terminal output
class Colors:
    HEADER = '\033[95m'
    BLUE = '\033[94m'
    CYAN = '\033[96m'
    GREEN = '\033[92m'
    YELLOW = '\033[93m'  # More descriptive name for yellow
    WARNING = '\033[93m'
    RED = '\033[91m'     # More descriptive name for red
    FAIL = '\033[91m'
    END = '\033[0m'
    BOLD = '\033[1m'
    UNDERLINE = '\033[4m'


def print_success(message):
    """Print a success message with appropriate styling"""
    print(f"{Colors.GREEN}{message}{Colors.END}")


def print_error(message):
    """Print an error message with appropriate styling"""
    print(f"{Colors.FAIL}{message}{Colors.END}")


def print_warning(message):
    """Print a warning message with appropriate styling"""
    print(f"{Colors.WARNING}{message}{Colors.END}")


def print_info(message):
    """Print an informational message with appropriate styling"""
    print(f"{Colors.CYAN}{message}{Colors.END}")


def print_header(message):
    """Print a header message with appropriate styling"""
    print(f"{Colors.HEADER}{Colors.BOLD}{message}{Colors.END}")


def print_bold(message):
    """Print a bold message"""
    print(f"{Colors.BOLD}{message}{Colors.END}")


def format_success(message):
    """Format a success message with appropriate styling"""
    return f"{Colors.GREEN}{message}{Colors.END}"


def format_error(message):
    """Format an error message with appropriate styling"""
    return f"{Colors.FAIL}{message}{Colors.END}"


def format_warning(message):
    """Format a warning message with appropriate styling"""
    return f"{Colors.WARNING}{message}{Colors.END}"


def format_info(message):
    """Format an informational message with appropriate styling"""
    return f"{Colors.CYAN}{message}{Colors.END}"


def format_header(message):
    """Format a header message with appropriate styling"""
    return f"{Colors.HEADER}{Colors.BOLD}{message}{Colors.END}"


def format_bold(message):
    """Format a bold message"""
    return f"{Colors.BOLD}{message}{Colors.END}"
