@echo off
title GitHub CLI in Action - Local Server

:: Change to the script's directory
cd /d "%~dp0"

echo ========================================
echo   GitHub CLI in Action - Local Server
echo ========================================
echo.
echo Current directory: %cd%
echo.
echo Starting local documentation server...
echo.

:: Check if Python is available
where python >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    echo Using Python HTTP server...
    echo.
    echo Open http://localhost:9999 in your browser
    echo Press Ctrl+C to stop the server
    echo.
    python -m http.server 9999
    if %ERRORLEVEL% NEQ 0 (
        echo.
        echo Error running Python server!
        pause
    )
    goto :end
)

:: Check if npx/docsify-cli is available
where npx >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    echo Using docsify-cli...
    echo.
    echo Open http://localhost:9999 in your browser
    echo Press Ctrl+C to stop the server
    echo.
    npx docsify-cli serve . --port 9999
    if %ERRORLEVEL% NEQ 0 (
        echo.
        echo Error running docsify server!
        pause
    )
    goto :end
)

echo.
echo ==========================================
echo   ERROR: No server available!
echo ==========================================
echo.
echo Neither Python nor Node.js/npx was found.
echo.
echo Please install one of the following:
echo   1. Python: https://www.python.org/downloads/
echo   2. Node.js: https://nodejs.org/
echo.
echo Or open index.html directly in your browser.
echo.

:end
echo.
echo Press any key to exit...
pause >nul
