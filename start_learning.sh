#!/bin/bash
# SQL Learning CLI Launcher
# This script launches the SQL learning CLI application

echo "================================================="
echo "SQL Learning CLI - Interactive Learning Platform"
echo "================================================="
echo ""
echo "Starting SQL Learning CLI with DVD Rental example database..."
echo ""

# Check if Python is installed
if ! command -v python3 &> /dev/null; then
    echo "Error: Python 3 not found. Please install Python 3.6 or higher."
    exit 1
fi

# Detect OS type
if [[ "$(uname)" == "Darwin" ]]; then
    echo "macOS detected"
    
    # Check if Homebrew is installed
    if command -v brew &> /dev/null; then
        echo "Homebrew found, checking packages..."
        
        # Check for PostgreSQL via Homebrew
        if brew list postgresql@14 &> /dev/null || brew list postgresql@15 &> /dev/null || \
           brew list postgresql &> /dev/null; then
            echo "PostgreSQL found via Homebrew"
            
            # Try to add PostgreSQL bin to PATH if not already there
            if ! command -v psql &> /dev/null; then
                echo "Adding PostgreSQL to PATH..."
                for PG_VERSION in "postgresql@14" "postgresql@15" "postgresql"; do
                    PG_PATH="$(brew --prefix)/opt/$PG_VERSION/bin"
                    if [ -d "$PG_PATH" ]; then
                        export PATH="$PG_PATH:$PATH"
                        break
                    fi
                done
            fi
        else
            echo "PostgreSQL not found via Homebrew. Some features may not work."
            echo "Consider installing with: brew install postgresql"
        fi
    else
        echo "Homebrew not found. For best experience on macOS, consider installing:"
        echo "  - Homebrew: https://brew.sh/"
        echo "  - PostgreSQL: brew install postgresql"
    fi
else
    # Check for PostgreSQL on Linux
    if command -v pg_config &> /dev/null; then
        echo "PostgreSQL found: $(pg_config --version)"
    else
        echo "Warning: PostgreSQL not found in PATH. Some features may not work."
        echo "If you have PostgreSQL installed, please add it to your PATH."
    fi
fi

# Check if virtual environment exists and activate if needed
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
VENV_DIR="$SCRIPT_DIR/venv"
ACTIVATE_SCRIPT="$VENV_DIR/bin/activate"

if [ -f "$ACTIVATE_SCRIPT" ]; then
    echo "Found virtual environment, activating..."
    source "$ACTIVATE_SCRIPT"
    echo "Virtual environment activated."
else
    echo "No virtual environment found, will attempt to create one..."
fi

# Launch Python script
python3 app/main.py

echo ""
if [ $? -ne 0 ]; then
    echo "SQL Learning CLI closed with errors."
    read -p "Press Enter to continue..."
else
    echo "SQL Learning CLI closed successfully."
fi
