@echo off
REM ============================================================
REM  dev-compile.bat  -  Recompilacion rapida en modo desarrollo
REM  Uso: dev-compile.bat [proyecto]
REM
REM  Proyectos validos:
REM    sipem_auditoria_medica  (alias: auditoria)
REM    trabajo_social_cem      (alias: cem)
REM    trabajo_social_umf      (alias: umf)
REM    seceisset
REM    all                     (todos los proyectos)
REM
REM  Que hace:
REM    - Solo compila Java (mvn compile), NO empaqueta WAR
REM    - Tomcat detecta el cambio en WEB-INF/classes y recarga
REM      el contexto automaticamente en ~10 segundos
REM
REM  Si cambiaste el pom.xml (nuevas dependencias):
REM    ejecuta dev-init.bat en lugar de este script
REM ============================================================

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

REM Resolver alias
set INPUT=%~1
if "%INPUT%"=="auditoria" set INPUT=sipem_auditoria_medica
if "%INPUT%"=="cem"        set INPUT=trabajo_social_cem
if "%INPUT%"=="umf"        set INPUT=trabajo_social_umf

if "%INPUT%"=="" (
    echo Uso: %~nx0 [proyecto]
    echo.
    echo Proyectos: sipem_auditoria_medica ^(auditoria^), trabajo_social_cem ^(cem^),
    echo            trabajo_social_umf ^(umf^), seceisset, all
    exit /b 1
)

if "%INPUT%"=="all" (
    set PROJECTS=sipem_auditoria_medica trabajo_social_cem trabajo_social_umf seceisset
) else (
    set PROJECTS=%INPUT%
)

set FAILED=
for %%P in (%PROJECTS%) do (
    set PROJECT_DIR=%BASE_DIR%\%%P
    if not exist "!PROJECT_DIR!" (
        echo [SKIP] %%P - directorio no encontrado
    ) else (
        echo Compilando %%P...
        cd /d "!PROJECT_DIR!"
        call mvn compile -DskipTests
        if !ERRORLEVEL! neq 0 (
            echo [ERROR] Fallo en %%P
            set FAILED=!FAILED! %%P
        ) else (
            echo [OK] %%P compilado
        )
    )
    echo.
)

if not "!FAILED!"=="" (
    echo === Proyectos con error:!FAILED! ===
    exit /b 1
)

echo Listo. Tomcat recargara el contexto en ~10 segundos.
