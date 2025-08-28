"""
Dependencies management for the SQL Learning application
Handles detection, installation, and validation of required packages
with cross-platform support and fallbacks
"""

import os
import sys
import subprocess
import importlib
import importlib.util
import venv
import logging
from pathlib import Path

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# Core requirements for the application
CORE_REQUIREMENTS = [
    "psycopg2-binary",  # PostgreSQL adapter
    "rich",             # Rich text formatting
    "colorama",         # Colored terminal output
]

# Platform-specific requirements
PLATFORM_REQUIREMENTS = {
    "win32": [
        "pywin32",      # Windows API access
        "windows-curses",  # Curses support for Windows
    ],
    "linux": [
        "python-apt",   # APT package manager integration for Linux
    ],
    "darwin": [
        "pyobjc-core",  # Objective-C bridge for macOS
        "pyobjc-framework-Cocoa",  # macOS Cocoa framework bindings
    ],
}


def check_dependency(package_name):
    """Check if a Python package is installed"""
    try:
        spec = importlib.util.find_spec(package_name)
        return spec is not None
    except ImportError:
        return False


def install_dependency(package_name):
    """Install a Python package using pip"""
    try:
        subprocess.check_call([sys.executable, "-m", "pip", "install", package_name])
        return True
    except subprocess.CalledProcessError:
        # Try to find alternative package
        alternative = get_alternative_package(package_name)
        if alternative:
            print(f"  - Failed to install {package_name}, trying {alternative} instead")
            try:
                subprocess.check_call([sys.executable, "-m", "pip", "install", alternative])
                return True
            except subprocess.CalledProcessError:
                return False
        return False


def get_alternative_package(package_name):
    """Get alternative package when primary one fails to install"""
    # Dictionary of alternatives for various packages
    alternatives = {
        # Database packages
        'psycopg2-binary': 'psycopg2',
        'psycopg2': 'pg8000',
        'pg8000': 'sqlite3',
        'mysql.connector': 'pymysql',
        'pymysql': 'sqlite3',
        'sqlite3': 'psycopg2-binary',
        
        # Terminal UI packages
        'rich': 'colorama',
        'prompt_toolkit': 'blessed',
        'blessed': 'termcolor',
        'colorama': 'termcolor',
        'termcolor': None,
        
        # Cross-platform alternatives - Windows
        'pywin32': None,  # No direct alternative needed on non-Windows
        'pyreadline': 'readline',
        'readline': 'pyreadline',
        'windows-curses': None,
        
        # Cross-platform alternatives - macOS
        'pyobjc-core': None,  # No direct alternative on non-macOS
        'pyobjc-framework-Cocoa': None,
        
        # Cross-platform alternatives - Linux
        'python-apt': None,  # No direct alternative on non-Linux
        'windows-curses': None,
    }
    
    return alternatives.get(package_name)


def get_dependencies():
    """Get a list of dependencies from requirements.txt"""
    # Need to go up two levels: app/utils -> app -> root
    base_dir = os.path.dirname(os.path.dirname(os.path.dirname(
        os.path.abspath(__file__))))
    requirements_path = os.path.join(base_dir, "requirements.txt")
    if not os.path.exists(requirements_path):
        return []

    dependencies = []
    with open(requirements_path, 'r', encoding='utf-8') as file:
        for line in file:
            # Skip comments and empty lines
            line = line.strip()
            if not line or line.startswith('#'):
                continue
                
            # Handle platform-specific packages
            if '; sys_platform ==' in line:
                platform_spec = line.split('; sys_platform ==')[1].strip()
                if 'win32' in platform_spec and sys.platform == 'win32':
                    line = line.split(';')[0].strip()
                elif 'win32' not in platform_spec and sys.platform != 'win32':
                    line = line.split(';')[0].strip()
                else:
                    # Skip packages not for this platform
                    continue
            elif '; sys_platform !=' in line:
                platform_spec = line.split('; sys_platform !=')[1].strip()
                if 'win32' in platform_spec and sys.platform != 'win32':
                    line = line.split(';')[0].strip()
                elif 'win32' not in platform_spec and sys.platform == 'win32':
                    line = line.split(';')[0].strip()
                else:
                    # Skip packages not for this platform
                    continue

            # Handle requirements with version specs
            package_parts = line.split('>=')[0].split('==')[0].split('>')[0]
            package = package_parts.split('<')[0].strip()
            if package:
                dependencies.append(package)

    return dependencies


def create_venv(venv_path):
    """Create a virtual environment if it doesn't exist"""
    if not os.path.exists(venv_path):
        print(f"Creating virtual environment at {venv_path}...")
        try:
            venv.create(venv_path, with_pip=True)
            return True
        except Exception as e:
            print(f"Error creating virtual environment: {e}")
            return False
    return True


def get_venv_pip_path(venv_path):
    """Get the path to pip in the virtual environment"""
    if os.name == 'nt':  # Windows
        return os.path.join(venv_path, 'Scripts', 'pip.exe')
    else:  # Unix/Linux/Mac
        return os.path.join(venv_path, 'bin', 'pip')


def install_dependencies_in_venv(venv_path):
    """Install dependencies in the virtual environment"""
    # Need to go up two levels: app/utils -> app -> root
    base_dir = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    requirements_path = os.path.join(base_dir, "requirements.txt")
    pip_path = get_venv_pip_path(venv_path)
    
    if not os.path.exists(pip_path):
        print("Error: pip not found in virtual environment")
        return False
        
    try:
        subprocess.check_call([pip_path, "install", "-r", requirements_path])
        return True
    except subprocess.CalledProcessError as e:
        print(f"Error installing dependencies: {e}")
        return False


def is_venv_activated():
    """Check if running in a virtual environment"""
    return hasattr(sys, 'real_prefix') or (hasattr(sys, 'base_prefix') and sys.base_prefix != sys.prefix)


def check_database_modules():
    """Check for available database modules and install if missing"""
    database_modules = [
        "psycopg2", 
        "pg8000", 
        "sqlite3", 
        "mysql.connector", 
        "pymysql"
    ]
    
    available = []
    for module in database_modules:
        if check_dependency(module):
            available.append(module)
            logger.info(f"Database module available: {module}")
    
    if not available:
        logger.warning("No database modules available, attempting to install...")
        # Try to install psycopg2-binary first (most common)
        if install_dependency("psycopg2-binary"):
            logger.info("Installed psycopg2-binary successfully")
            available.append("psycopg2")
        else:
            # Try alternatives
            for module in ["pg8000", "sqlite3", "pymysql"]:
                if install_dependency(module):
                    logger.info(f"Installed {module} successfully")
                    available.append(module)
                    break
    
    return available


def setup_dependencies():
    """Setup all dependencies needed for the application"""
    # Need to go up two levels: app/utils -> app -> root
    base_dir = os.path.dirname(os.path.dirname(
        os.path.dirname(os.path.abspath(__file__))))
    venv_dir = os.path.join(base_dir, "venv")
    
    # Check if running in a venv
    if not is_venv_activated():
        logger.info("No virtual environment activated.")
        
        # Create venv if it doesn't exist
        if create_venv(venv_dir):
            logger.info("Virtual environment created successfully.")
            
            # Install dependencies in the venv
            if install_dependencies_in_venv(venv_dir):
                logger.info(
                    "Dependencies installed in virtual environment successfully."
                )
                
                # Suggest activating the venv and rerunning
                if os.name == 'nt':  # Windows
                    activate_script = os.path.join(
                        venv_dir, "Scripts", "activate.bat"
                    )
                    print("\nPlease activate the virtual environment with:")
                    print(f"    {activate_script}")
                    print("And then run the application again.")
                else:  # Unix/Linux/Mac
                    activate_script = os.path.join(venv_dir, "bin", "activate")
                    print("\nPlease activate the virtual environment with:")
                    print(f"    source {activate_script}")
                    print("And then run the application again.")
                    
                return False
            else:
                logger.error("Failed to install dependencies in virtual environment.")
    else:
        # We're in a venv, check and install missing dependencies
        dependencies = get_dependencies()
        missing_deps = []
        
        logger.info("Checking dependencies...")
        for dep in dependencies:
            # Extract base package name without version specifiers
            base_pkg = dep.split('==')[0].split('>=')[0].split('>')[0].split('<')[0]
            if not check_dependency(base_pkg):
                missing_deps.append(dep)
                
        if missing_deps:
            logger.info(f"Installing missing dependencies: {', '.join(missing_deps)}")
            for dep in missing_deps:
                if install_dependency(dep):
                    logger.info(f"  - {dep} installed successfully")
                else:
                    logger.error(f"  - Failed to install {dep}")
                    
                    # Try to find and install an alternative
                    base_pkg = dep.split('==')[0].split('>=')[0].split('>')[0].split('<')[0]
                    alt = get_alternative_package(base_pkg)
                    if alt and install_dependency(alt):
                        logger.info(f"  - Installed alternative {alt} instead")
                    else:
                        logger.error(f"  - No working alternative for {dep}")
        else:
            logger.info("All dependencies are installed.")
    
    # Check database modules regardless of venv status
    available_db_modules = check_database_modules()
    if available_db_modules:
        logger.info(f"Available database modules: {', '.join(available_db_modules)}")
        return True
    else:
        logger.error("No database modules available after installation attempts")
        print("\nWarning: No database modules available. The application may not work properly.")
        print("Try manually installing one of: psycopg2-binary, pg8000, sqlite3, pymysql")
        return False
