@echo off
rem Starter Shift tilgang (database/txAdmin IP-liste). Spør om administrator-tilgang.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tilgang.ps1"
