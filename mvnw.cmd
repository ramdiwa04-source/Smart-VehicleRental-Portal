@echo off
setlocal
set "WRAPPER_DIR=%~dp0.mvn\wrapper"
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%WRAPPER_DIR%\mvnw.ps1" %*
exit /b %ERRORLEVEL%
