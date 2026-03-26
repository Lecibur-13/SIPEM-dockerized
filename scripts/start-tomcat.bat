@echo off
REM Script para iniciar Tomcat en Docker
REM Uso: start-tomcat.bat

setlocal

set SCRIPT_DIR=%~dp0
set BASE_DIR=%SCRIPT_DIR%\..
set DOCKER_DIR=%BASE_DIR%\docker

echo === Iniciando Tomcat en Docker ===
echo.

REM Verificar si Docker está corriendo
docker info >nul 2>&1
if errorlevel 1 (
    echo Docker no esta corriendo. Por favor inicia Docker Desktop.
    exit /b 1
)

REM Cambiar al directorio de Docker
cd /d "%DOCKER_DIR%"

REM Iniciar contenedor
echo Iniciando contenedor Tomcat...
docker-compose up -d
if errorlevel 1 (
    echo Error al iniciar el contenedor
    exit /b 1
)
echo Contenedor iniciado
echo.

REM Esperar a que Tomcat esté listo
echo Esperando a que Tomcat este listo...
set MAX_ATTEMPTS=30
set ATTEMPT=0

:wait_loop
curl -f http://localhost:8080 >nul 2>&1
if not errorlevel 1 (
    echo Tomcat esta listo y respondiendo
    goto :start_done
)

set /a ATTEMPT+=1
if %ATTEMPT% geq %MAX_ATTEMPTS% (
    echo Tomcat puede estar iniciando aun. Revisa los logs con:
    echo   docker-compose -f %DOCKER_DIR%\docker-compose.yml logs -f
    exit /b 0
)

timeout /t 2 /nobreak >nul
echo|set /p="."
goto :wait_loop

:start_done
echo.
echo === Tomcat iniciado exitosamente ===
echo Tomcat disponible en: http://localhost:8080
echo.
echo Para ver los logs:
echo   docker-compose -f %DOCKER_DIR%\docker-compose.yml logs -f
echo.
echo Para detener Tomcat:
echo   docker-compose -f %DOCKER_DIR%\docker-compose.yml stop

