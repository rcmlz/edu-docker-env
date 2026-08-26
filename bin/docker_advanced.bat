@echo off
setlocal enabledelayedexpansion

if not defined DOCKER_COMPOSE_FILE_NAME (
    echo ERROR: DOCKER_COMPOSE_FILE_NAME is not defined.
    exit /b 1
)

if not defined URL (
    echo ERROR: URL is not defined.
    exit /b 1
)

REM Check if Docker is running
docker info >nul 2>&1
if %errorlevel%==1 (
    echo ERROR: Docker not running.
    exit /b 1
)

set DOCKER_COMPOSE_FILE=%userprofile%\Downloads\%DOCKER_COMPOSE_FILE_NAME%
set DOCKER_COMPOSE_FILE_URL=https://raw.githubusercontent.com/rcmlz/edu-docker-env/refs/heads/main/compose/%DOCKER_COMPOSE_FILE_NAME%
set HOME=%USERPROFILE%

echo.
echo Mapping local folder %USERPROFILE%\jupyter to the folder named work in the container.
mkdir "%HOME%\jupyter" 2>nul
echo.

REM download docker-compose file when online, otherwise keep existing file or file from repo
set TMP_FILE=%DOCKER_COMPOSE_FILE%.tmp
curl --connect-timeout 5 --max-time 30 -f -o "%TMP_FILE%" "%DOCKER_COMPOSE_FILE_URL%"
if not errorlevel 1 (
    del "%DOCKER_COMPOSE_FILE%" 2>nul
    move /Y "%TMP_FILE%" "%DOCKER_COMPOSE_FILE%" >nul
) else (
    if exist "%DOCKER_COMPOSE_FILE%" (
        echo Download failed, keeping existing file.
        del "%TMP_FILE%" 2>nul
    ) else (
        echo Download failed, no old download found, using repo file.
        set DOCKER_COMPOSE_FILE=%userprofile%\edu-docker-env\compose\%DOCKER_COMPOSE_FILE_NAME%
    )
)

echo echo docker compose -f "%DOCKER_COMPOSE_FILE%" up --remove-orphans
docker compose -f "%DOCKER_COMPOSE_FILE%" up --remove-orphans &

REM Wait until container is "Up"
:wait_container
docker compose -f "%DOCKER_COMPOSE_FILE%" ps | findstr /C:"Up" >nul
if errorlevel 1 (
    timeout /t 1 >nul
    echo "waiting for Container to start..."
    goto wait_container
)

echo.
echo Open %URL% in your browser to access Jupyter.
echo.

REM Wait until service is reachable
:wait_http
curl -fsS "%URL%" >nul 2>&1
if errorlevel 1 (
    timeout /t 1 >nul
    echo "waiting for container to start..."
    goto wait_http
)

REM Open browser
start "" "%URL%"

endlocal
