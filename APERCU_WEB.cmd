@echo off
cd /d "%~dp0assets\web"
where py >nul 2>&1
if errorlevel 1 (
  echo Installe Python 3 ou lance un serveur HTTP local.
  pause
  exit /b 1
)
start "Jouer et Gagner - serveur" py -3 -m http.server 8765 --bind 127.0.0.1
timeout /t 2 /nobreak >nul
start "" http://localhost:8765
