@echo off
setlocal enabledelayedexpansion

set "CONFIG_FILE=%~dp0config.ini"

if not exist "%CONFIG_FILE%" (
    echo IP=192.168.31.1> "%CONFIG_FILE%"
    echo PASSWORD=>> "%CONFIG_FILE%"
)

:LOAD_CONFIG
set "ROUTER_IP="
set "ROUTER_PWD="

for /f "usebackq tokens=1,* delims==" %%A in ("%CONFIG_FILE%") do (
    if /i "%%A"=="IP" set "ROUTER_IP=%%B"
    if /i "%%A"=="PASSWORD" set "ROUTER_PWD=%%B"
)

if "%ROUTER_IP%"=="" set "ROUTER_IP=192.168.31.1"

:MAIN_MENU
cls
echo ===================================================
echo              Xiaomi Router Tool
echo ===================================================
echo  Current Configuration:
echo    Router IP : %ROUTER_IP%
if "%ROUTER_PWD%"=="" (
    echo    Password  : [Empty / Manual Prompt]
) else (
    echo    Password  : [Configured: ********]
)
echo ===================================================
echo  [1] Connect SSH Terminal (Default: Press Enter)
echo  [2] Upload File via SCP
echo  [3] Edit Configuration (IP / Password)
echo  [4] Exit
echo ===================================================
set "CHOICE=1"
set /p "CHOICE=Select an option [1-4] (Default 1): "

if "%CHOICE%"=="1" goto CONNECT
if "%CHOICE%"=="2" goto UPLOAD_FILE
if "%CHOICE%"=="3" goto EDIT_CONFIG
if "%CHOICE%"=="4" goto EXIT_APP
goto MAIN_MENU

:EDIT_CONFIG
cls
echo ===================================================
echo                Edit Configuration
echo ===================================================
echo.
set "NEW_IP="
set /p "NEW_IP=Enter Router IP [Press Enter to keep %ROUTER_IP%]: "
if "%NEW_IP%"=="" set "NEW_IP=%ROUTER_IP%"

echo.
echo Note: Press Enter to leave password empty (for no-password routers or manual input)
set "NEW_PWD="
set /p "NEW_PWD=Enter SSH Password: "

(
    echo IP=%NEW_IP%
    echo PASSWORD=%NEW_PWD%
) > "%CONFIG_FILE%"

echo.
echo [OK] Configuration updated successfully.
timeout /t 2 >nul
goto LOAD_CONFIG

:CONNECT
cls
echo ===================================================
echo  Connecting to root@%ROUTER_IP% ...
echo  Legacy algorithms enabled (ssh-rsa, DH, HMAC-SHA1)
echo ===================================================
echo.

set "SSH_OPTS=-o StrictHostKeyChecking=no -o UserKnownHostsFile=NUL -o HostKeyAlgorithms=+ssh-rsa,ssh-dss -o PubkeyAcceptedAlgorithms=+ssh-rsa -o KexAlgorithms=+diffie-hellman-group1-sha1,diffie-hellman-group14-sha1,diffie-hellman-group-exchange-sha1 -o Ciphers=+aes128-cbc,3des-cbc,aes192-cbc,aes256-cbc,aes128-ctr -o MACs=+hmac-sha1,hmac-md5"

if not "%ROUTER_PWD%"=="" (
    set "ASKPASS_BAT=%~dp0askpass.bat"
    echo @echo %ROUTER_PWD%> "!ASKPASS_BAT!"
    set "SSH_ASKPASS=!ASKPASS_BAT!"
    set "SSH_ASKPASS_REQUIRE=force"
) else (
    set "SSH_ASKPASS="
    set "SSH_ASKPASS_REQUIRE="
)

ssh %SSH_OPTS% root@%ROUTER_IP%
set "SSH_EXIT_CODE=%ERRORLEVEL%"

echo.
echo ===================================================
if "%SSH_EXIT_CODE%"=="0" (
    echo [Info] SSH connection closed normally.
) else (
    echo [Notice] SSH session terminated or connection failed. (Code: %SSH_EXIT_CODE%)
)
echo ===================================================
echo.
echo Press any key to return to main menu...
pause >nul
goto LOAD_CONFIG

:UPLOAD_FILE
cls
echo ===================================================
echo               SCP File Upload
echo ===================================================
echo  Target: root@%ROUTER_IP%
echo ===================================================
echo.
set "SRC_FILE="
set /p "SRC_FILE=Enter local file path (or drag & drop file here): "
if "%SRC_FILE%"=="" (
    echo.
    echo [Notice] No file specified. Returning to menu...
    timeout /t 2 >nul
    goto LOAD_CONFIG
)

:: Remove surrounding quotes from drag & drop paths
set "SRC_FILE=%SRC_FILE:"=%"

if not exist "%SRC_FILE%" (
    echo.
    echo [Error] Local file does not exist: "%SRC_FILE%"
    echo.
    echo Press any key to return to main menu...
    pause >nul
    goto LOAD_CONFIG
)

echo.
set "DEST_PATH="
set /p "DEST_PATH=Enter remote destination path [Default: /tmp/]: "
if "%DEST_PATH%"=="" set "DEST_PATH=/tmp/"

echo.
echo Uploading "%SRC_FILE%" to root@%ROUTER_IP%:%DEST_PATH% ...
echo.

set "SSH_OPTS=-o StrictHostKeyChecking=no -o UserKnownHostsFile=NUL -o HostKeyAlgorithms=+ssh-rsa,ssh-dss -o PubkeyAcceptedAlgorithms=+ssh-rsa -o KexAlgorithms=+diffie-hellman-group1-sha1,diffie-hellman-group14-sha1,diffie-hellman-group-exchange-sha1 -o Ciphers=+aes128-cbc,3des-cbc,aes192-cbc,aes256-cbc,aes128-ctr -o MACs=+hmac-sha1,hmac-md5"

if not "%ROUTER_PWD%"=="" (
    set "ASKPASS_BAT=%~dp0askpass.bat"
    echo @echo %ROUTER_PWD%> "!ASKPASS_BAT!"
    set "SSH_ASKPASS=!ASKPASS_BAT!"
    set "SSH_ASKPASS_REQUIRE=force"
) else (
    set "SSH_ASKPASS="
    set "SSH_ASKPASS_REQUIRE="
)

scp -O %SSH_OPTS% "%SRC_FILE%" root@%ROUTER_IP%:%DEST_PATH%
set "SCP_EXIT_CODE=%ERRORLEVEL%"

echo.
echo ===================================================
if "%SCP_EXIT_CODE%"=="0" (
    echo [OK] File uploaded successfully!
) else (
    echo [Error] File upload failed. (Code: %SCP_EXIT_CODE%)
)
echo ===================================================
echo.
echo Press any key to return to main menu...
pause >nul
goto LOAD_CONFIG

:EXIT_APP
echo Exiting...
exit /b 0
