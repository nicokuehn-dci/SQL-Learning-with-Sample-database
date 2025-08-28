#!/bin/bash
# SQL Learning CLI Launcher for macOS
# This script provides an optimized macOS experience for the DVD Rental SQL learning application

# ANSI color codes for a more native macOS terminal look
BOLD='\033[1m'
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BOLD}===============================================${NC}"
echo -e "${BOLD}SQL Learning CLI for macOS - DVD Rental${NC}"
echo -e "${BOLD}===============================================${NC}"
echo ""

# Get script location to find the project root
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
cd "$SCRIPT_DIR"

# Check if running on macOS
if [[ "$(uname)" != "Darwin" ]]; then
    echo -e "${YELLOW}This script is optimized for macOS. You may want to use start_learning.sh instead.${NC}"
    echo ""
fi

# Check for Python 3
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}Error: Python 3 not found.${NC}"
    echo -e "${YELLOW}Please install Python 3.6 or higher from:${NC}"
    echo "  - https://www.python.org/downloads/mac-osx/"
    echo "  - or via Homebrew: brew install python3"
    exit 1
fi

# Check for Homebrew (common on macOS)
if ! command -v brew &> /dev/null; then
    echo -e "${YELLOW}Homebrew not detected. It's recommended for managing packages on macOS.${NC}"
    echo "To install Homebrew, visit: https://brew.sh/"
    echo ""
else
    echo -e "${GREEN}✓ Homebrew detected${NC}"
    
    # Check PostgreSQL installation
    if brew list postgresql@14 &> /dev/null || brew list postgresql@15 &> /dev/null || brew list postgresql &> /dev/null; then
        echo -e "${GREEN}✓ PostgreSQL detected via Homebrew${NC}"
        
        # Find PostgreSQL bin directory
        for PG_VERSION in "postgresql@14" "postgresql@15" "postgresql"; do
            PG_PATH="$(brew --prefix)/opt/$PG_VERSION/bin"
            if [ -d "$PG_PATH" ]; then
                export PATH="$PG_PATH:$PATH"
                echo -e "${GREEN}✓ Added PostgreSQL bin to PATH: $PG_PATH${NC}"
                break
            fi
        done
    else
        echo -e "${YELLOW}PostgreSQL not found via Homebrew.${NC}"
        echo "For best experience, consider installing PostgreSQL:"
        echo "  brew install postgresql"
        echo "  brew services start postgresql"
        echo -e "${YELLOW}Application will use SQLite as fallback.${NC}"
    fi
fi

# Create data directory if it doesn't exist (for SQLite fallback)
mkdir -p "$SCRIPT_DIR/data"

# Check for virtual environment
VENV_DIR="$SCRIPT_DIR/venv"
ACTIVATE_SCRIPT="$VENV_DIR/bin/activate"

if [ ! -f "$ACTIVATE_SCRIPT" ]; then
    echo -e "${YELLOW}Creating new Python virtual environment...${NC}"
    python3 -m venv "$VENV_DIR"
    if [ $? -ne 0 ]; then
        echo -e "${RED}Error: Failed to create virtual environment.${NC}"
        echo "Make sure you have the venv module installed:"
        echo "  pip3 install virtualenv"
        exit 1
    fi
    echo -e "${GREEN}✓ Virtual environment created${NC}"
fi

# Activate virtual environment
echo -e "${BLUE}Activating virtual environment...${NC}"
source "$ACTIVATE_SCRIPT"
if [ $? -ne 0 ]; then
    echo -e "${RED}Error: Failed to activate virtual environment.${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Virtual environment activated${NC}"

# Install requirements if needed
echo -e "${BLUE}Checking dependencies...${NC}"
if [ ! -d "$VENV_DIR/lib/python"*"/site-packages/psycopg2" ]; then
    echo -e "${YELLOW}Installing requirements...${NC}"
    if command -v xcode-select &> /dev/null && xcode-select -p &> /dev/null; then
        echo -e "${GREEN}✓ Xcode command line tools detected${NC}"
    else
        echo -e "${YELLOW}Installing Xcode command line tools may be required for some dependencies.${NC}"
        echo "Run the following if you encounter build errors:"
        echo "  xcode-select --install"
    fi
    
    pip install -r "$SCRIPT_DIR/requirements.txt"
    if [ $? -ne 0 ]; then
        echo -e "${YELLOW}Some dependencies might have failed. The app will try to use alternatives.${NC}"
    else
        echo -e "${GREEN}✓ Dependencies installed${NC}"
    fi
fi

# Start the application
echo ""
echo -e "${BLUE}Starting SQL Learning CLI...${NC}"
python -m app.main

# Deactivate virtual environment when done
deactivate
