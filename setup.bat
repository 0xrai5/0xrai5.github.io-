@echo off
title py setup - by hex
color 0a
cls

echo.
echo  [ py environment setup ]
echo  ------------------------
echo.

:: check python
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo  [!] python not found. get it from python.org
    echo      make sure to tick "add to PATH"
    pause & exit /b
)

for /f "tokens=*" %%i in ('python --version 2^>^&1') do set PY=%%i
echo  [+] found %PY%
echo.

:: folder name
set /p NAME= folder name: 
if "%NAME%"=="" ( echo  [!] no name given & pause & exit /b )

if exist "%NAME%" (
    echo  [!] folder already exists, using it anyway
) else (
    mkdir "%NAME%"
)

cd "%NAME%"

:: venv
echo.
echo  [*] setting up venv...
python -m venv venv
call venv\Scripts\activate.bat

:: upgrade pip quietly
python -m pip install --upgrade pip -q

:: libs
echo  [*] installing libs...
echo.

set LIBS=requests pyTelegramBotAPI Flask psutil Faker numpy pandas matplotlib scipy scikit-learn sqlalchemy python-dotenv colorama tqdm aiohttp httpx

for %%L in (%LIBS%) do (
    echo  installing %%L...
    pip install %%L -q
)

echo.
echo  [+] done. all libs installed
echo  [+] to activate later: cd %NAME% then venv\Scripts\activate
echo.
pause
