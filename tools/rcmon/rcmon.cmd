@echo off
rem rcmon: compiles the Kira source, then runs it. Usage: tools\rcmon\rcmon.cmd watch or measure, then an optional PORT
cd /d "%~dp0"
call ..\..\vendor\kira\build\install\kira\bin\kira.bat --target py >nul 2>&1
if errorlevel 1 (echo rcmon: the Kira compile failed & exit /b 1)
..\..\.venv\Scripts\python.exe -u src\rcmon_kira.py %*
