@echo off
cd /d "%~dp0"
where py >nul 2>&1
if errorlevel 1 (
 echo Python 3 is required.
 pause
 exit /b 1
)
start "" http://127.0.0.1:8080/
py -3 -m http.server 8080 --bind 127.0.0.1
pause
