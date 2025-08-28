@echo off
REM SQL Learning CLI Launcher
REM This script launches the SQL learning CLI application

echo =================================================
echo SQL Learning CLI - Interactive Learning Platform
echo =================================================
echo.
echo Starting SQL Learning CLI with DVD Rental example database...
echo.

REM Add PostgreSQL bin directory to PATH if needed
REM Check for different PostgreSQL versions
if exist "C:\Program Files\PostgreSQL\17\bin" (
    set PATH=%PATH%;C:\Program Files\PostgreSQL\17\bin
) else if exist "C:\Program Files\PostgreSQL\16\bin" (
    set PATH=%PATH%;C:\Program Files\PostgreSQL\16\bin
) else if exist "C:\Program Files\PostgreSQL\15\bin" (
    set PATH=%PATH%;C:\Program Files\PostgreSQL\15\bin
) else if exist "C:\Program Files\PostgreSQL\14\bin" (
    set PATH=%PATH%;C:\Program Files\PostgreSQL\14\bin
) else if exist "C:\Program Files\PostgreSQL\13\bin" (
    set PATH=%PATH%;C:\Program Files\PostgreSQL\13\bin
)

REM Check if Python is installed
where python >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo Error: Python not found. Please install Python 3.6 or higher.
    pause
    exit /b 1
)

REM Check if virtual environment exists and activate if needed
set VENV_DIR=%~dp0venv
set ACTIVATE_SCRIPT=%VENV_DIR%\Scripts\activate.bat

if exist "%ACTIVATE_SCRIPT%" (
    echo Found virtual environment, activating...
    call "%ACTIVATE_SCRIPT%"
    echo Virtual environment activated.
) else (
    echo No virtual environment found, will attempt to create one...
)

REM Launch Python script
python app\main.py

echo.
if %ERRORLEVEL% neq 0 (
    echo SQL Learning CLI closed with errors.
    pause
) else (
    echo SQL Learning CLI closed successfully.
)
