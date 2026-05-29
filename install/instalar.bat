@echo off
title Instalador AI-Workspace
cls

:: Check if Python is installed
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [*] Python nao encontrado no sistema.
    echo [*] Executando o instalador nativo em PowerShell...
    echo.
    powershell -NoLogo -ExecutionPolicy Bypass -File "%~dp0..\scripts\instalar-ajuda.ps1"
    exit /b
)

:: If Python is installed, run the python installer
python "%~dp0instalar.py"
