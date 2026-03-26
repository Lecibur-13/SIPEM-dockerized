@echo off
REM Script para construir y desplegar todos los proyectos
REM Uso: deploy.bat

setlocal enabledelayedexpansion

set SCRIPT_DIR=%~dp0
set BASE_DIR=%SCRIPT_DIR%\..

echo === Despliegue completo ===
echo.

REM Paso 1: Construir todos los proyectos
echo Paso 1: Construyendo proyectos...
call "%SCRIPT_DIR%build-all.bat"
set BUILD_RESULT=%ERRORLEVEL%
if %BUILD_RESULT% neq 0 (
    echo.
    echo ========================================
    echo ERROR: Fallo al construir proyectos
    echo ========================================
    echo.
    echo Revisa los errores anteriores.
    echo Presiona cualquier tecla para continuar o Ctrl+C para cancelar...
    pause >nul
    exit /b 1
)
echo Todos los proyectos construidos exitosamente
echo.

REM Paso 2: Verificar si Docker está corriendo
echo Paso 2: Verificando Docker...
docker info >nul 2>&1
if errorlevel 1 (
    echo Docker no esta corriendo. Por favor inicia Docker Desktop.
    exit /b 1
)
echo Docker esta corriendo
echo.

REM Paso 3: Verificar si el contenedor existe y está corriendo
set CONTAINER_NAME=sipem-tomcat
echo Paso 3: Verificando contenedor Tomcat...

docker ps -a --format "{{.Names}}" | findstr /C:"%CONTAINER_NAME%" >nul
if errorlevel 1 (
    echo Contenedor no existe. Creando e iniciando...
    cd /d "%BASE_DIR%\docker"
    docker-compose up -d
) else (
    docker ps --format "{{.Names}}" | findstr /C:"%CONTAINER_NAME%" >nul
    if errorlevel 1 (
        echo Contenedor existe pero no esta corriendo. Iniciando...
        cd /d "%BASE_DIR%\docker"
        docker-compose up -d
    ) else (
        echo Contenedor ya esta corriendo. Reiniciando...
        cd /d "%BASE_DIR%\docker"
        docker-compose restart
    )
)

REM Paso 4: Esperar a que Tomcat esté listo
echo.
echo Paso 4: Esperando a que Tomcat este listo...
set MAX_ATTEMPTS=30
set ATTEMPT=0

:wait_loop
curl -f http://localhost:8080 >nul 2>&1
if not errorlevel 1 (
    echo Tomcat esta listo y respondiendo
    goto :deploy_done
)

set /a ATTEMPT+=1
if %ATTEMPT% geq %MAX_ATTEMPTS% (
    echo Tomcat no respondio despues de %MAX_ATTEMPTS% intentos
    echo Revisa los logs con: docker-compose -f %BASE_DIR%\docker\docker-compose.yml logs
    exit /b 1
)

timeout /t 2 /nobreak >nul
echo|set /p="."
goto :wait_loop

:deploy_done
echo.
echo === Despliegue completado exitosamente ===
echo Aplicaciones disponibles en:
echo   - http://localhost:8080/sipem_auditoria_medica
echo   - http://localhost:8080/trabajo_social_cem
echo   - http://localhost:8080/trabajo_social_umf
echo   - http://localhost:8080/seceisset

