@echo off
REM Script para construir un proyecto individual
REM Uso: build-project.bat [nombre-proyecto]

setlocal enabledelayedexpansion

REM Cargar SIPEM_BASE_DIR desde .env
set SCRIPT_DIR=%~dp0
set ENV_FILE=%SCRIPT_DIR%..\.env
if exist "%ENV_FILE%" (
    for /f "usebackq tokens=1,* delims==" %%A in ("%ENV_FILE%") do (
        set "LINE=%%A"
        if not "!LINE:~0,1!"=="#" (
            if "%%A"=="SIPEM_BASE_DIR" set "SIPEM_BASE_DIR=%%B"
        )
    )
)
if not defined SIPEM_BASE_DIR (
    echo [ERROR] SIPEM_BASE_DIR no definido. Copia .env.example a .env y configura la ruta.
    exit /b 1
)

set BASE_DIR=%SIPEM_BASE_DIR%
set DEPLOY_DIR=%SCRIPT_DIR%..\deployments

REM Mapeo de nombres de proyectos a directorios
if "%1"=="sipem_auditoria_medica" set PROJECT_DIR_NAME=sipem_auditoria_medica
if "%1"=="trabajo_social_cem" set PROJECT_DIR_NAME=trabajo_social_cem
if "%1"=="trabajo_social_umf" set PROJECT_DIR_NAME=trabajo_social_umf
if "%1"=="seceisset" set PROJECT_DIR_NAME=seceisset
if "%1"=="auditoria" set PROJECT_DIR_NAME=sipem_auditoria_medica
if "%1"=="cem" set PROJECT_DIR_NAME=trabajo_social_cem
if "%1"=="umf" set PROJECT_DIR_NAME=trabajo_social_umf

REM Verificar argumentos
if "%~1"=="" (
    echo Error: Debes especificar el nombre del proyecto
    echo Uso: %0 [nombre-proyecto]
    echo.
    echo Proyectos disponibles:
    echo   - sipem_auditoria_medica
    echo   - trabajo_social_cem
    echo   - trabajo_social_umf
    echo   - seceisset
    echo   - auditoria
    echo   - cem
    echo   - umf
    exit /b 1
)

if "!PROJECT_DIR_NAME!"=="" (
    echo Error: Proyecto '%1' no reconocido
    echo Proyectos disponibles: sipem_auditoria_medica, trabajo_social_cem, trabajo_social_umf, seceisset, auditoria, cem, umf
    exit /b 1
)

set PROJECT_DIR=%BASE_DIR%\!PROJECT_DIR_NAME!

if not exist "!PROJECT_DIR!" (
    echo Error: Directorio del proyecto no encontrado: !PROJECT_DIR!
    exit /b 1
)

echo Construyendo proyecto: !PROJECT_DIR_NAME!...

REM Crear directorio de deployments si no existe
if not exist "!DEPLOY_DIR!" mkdir "!DEPLOY_DIR!"

cd /d "!PROJECT_DIR!"

call mvn clean package -DskipTests
if errorlevel 1 (
    echo Error al construir el proyecto
    exit /b 1
)

echo Proyecto construido exitosamente

REM Verificar que el WAR se genero
set WAR_FILE=!DEPLOY_DIR!\!PROJECT_DIR_NAME!.war
if exist "!WAR_FILE!" (
    echo WAR generado: !WAR_FILE!
    exit /b 0
) else (
    echo Advertencia: WAR no encontrado en !WAR_FILE!
    exit /b 1
)
