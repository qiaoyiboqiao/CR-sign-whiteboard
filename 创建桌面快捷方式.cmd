@echo off & setlocal EnableDelayedExpansion & powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0create-shortcut.ps1" & set "RESULT=!ERRORLEVEL!" & pause & exit /b !RESULT!
