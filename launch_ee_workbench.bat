@echo off
cd /d "%~dp0"
start "EE Dashboard Server" /min python ee_dashboard_server.py --port 8765
timeout /t 1 /nobreak >nul
start "" "http://127.0.0.1:8765/dashboard"
