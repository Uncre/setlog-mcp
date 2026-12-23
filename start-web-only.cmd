@echo off
setlocal
cd /d "%~dp0"
call setup-web.cmd --quiet
if errorlevel 1 goto failed
set "PYTHONPATH=%CD%\src"
set "PATH=%CD%\web-env\.venv\Lib\site-packages\ffmpeg\binaries\bin;%PATH%"
web-env\.venv\Scripts\python.exe -m setlog_web --port 8989 --open
if not errorlevel 1 exit /b 0
:failed
echo Cannot start setlog. Check the messages above and port 8989.
pause
exit /b 1
