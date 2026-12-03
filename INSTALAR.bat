@echo off
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0"
title Cortes - Instalador

echo ============================================
echo   Cortes - instalacao e inicializacao
echo ============================================
echo.

REM --- Localiza o Python ---
set "PY="
where py >nul 2>nul && set "PY=py -3"
if not defined PY (
  where python >nul 2>nul && set "PY=python"
)
if not defined PY (
  echo [ERRO] Python 3.10+ nao encontrado.
  echo Instale em https://www.python.org/downloads/ e marque "Add Python to PATH".
  echo.
  pause
  exit /b 1
)

%PY% --version
if errorlevel 1 (
  echo [ERRO] Python invalido ou nao funcional.
  pause
  exit /b 1
)

REM --- Ambiente virtual ---
if not exist ".venv\Scripts\python.exe" (
  echo.
  echo [1/3] Criando ambiente virtual em .venv ...
  %PY% -m venv .venv
  if errorlevel 1 (
    echo [ERRO] Falha ao criar o ambiente virtual.
    pause
    exit /b 1
  )
) else (
  echo.
  echo [1/3] Ambiente virtual ja existe, reaproveitando.
)

call ".venv\Scripts\activate.bat"

REM --- Dependencias ---
echo.
echo [2/3] Instalando dependencias (pode demorar na primeira vez)...
python -m pip install --upgrade pip >nul 2>nul
python -m pip install -r requirements.txt
if errorlevel 1 (
  echo.
  echo [ERRO] Falha ao instalar as dependencias.
  echo Verifique sua conexao e tente novamente.
  pause
  exit /b 1
)

REM --- FFmpeg ---
where ffmpeg >nul 2>nul
if errorlevel 1 (
  echo.
  echo [AVISO] FFmpeg nao encontrado no PATH.
  echo O painel abre, mas download, corte, previa e legendas precisam do FFmpeg.
  echo Baixe em https://www.gyan.dev/ffmpeg/builds/ e adicione a pasta bin ao PATH.
  echo.
)

REM --- Painel ---
echo.
echo [3/3] Abrindo o painel em http://127.0.0.1:8765 ...
echo Feche esta janela para encerrar o servidor.
echo.
python app.py

echo.
echo Servidor encerrado.
pause
