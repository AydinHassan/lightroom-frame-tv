@echo off
cd /d "%~dp0"
python -m venv venv || exit /b 1
venv\Scripts\pip install -r requirements.txt
pause
