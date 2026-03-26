@echo off
REM ============================================================
REM  dev-init.bat  -  Configuracion INICIAL del modo desarrollo
REM  Ejecutar UNA VEZ (o cuando cambies un pom.xml).
REM
REM  Que hace:
REM    1. Compila cada proyecto y copia sus dependencias a
REM       target\dependency\ (montado como WEB-INF/lib en Docker)
REM    2. Levanta Tomcat en modo dev (docker-compose.dev.yml)
REM    3. Muestra los logs en pantalla
REM
REM  Despues de esto usa dev-compile.bat para recompilar rapido.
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
set PROJECTS=sipem_auditoria_medica trabajo_social_cem trabajo_social_umf seceisset
set FAILED=

echo === Preparando proyectos para modo desarrollo ===
echo.

for %%P in (%PROJECTS%) do (
    set PROJECT_DIR=%BASE_DIR%\%%P
    if not exist "!PROJECT_DIR!" (
        echo [SKIP] %%P - directorio no encontrado: !PROJECT_DIR!
    ) else (
        echo [%%P] Compilando y copiando dependencias...
        cd /d "!PROJECT_DIR!"
        call mvn compile dependency:copy-dependencies -DoutputDirectory=target/dependency -DincludeScope=runtime -DincludeSystemScope=true -DskipTests -q
        if !ERRORLEVEL! neq 0 (
            echo [ERROR] Fallo en %%P
            set FAILED=!FAILED! %%P
        ) else (
            REM Copiar JARs locales de WebContent/WEB-INF/lib (drivers Oracle, SQL Server, etc.)
            if exist "WebContent\WEB-INF\lib" (
                xcopy /Y /Q "WebContent\WEB-INF\lib\*.jar" "target\dependency\" >nul 2>&1
                echo [%%P] JARs locales copiados desde WebContent\WEB-INF\lib
            )
            echo [%%P] OK
        )
    )
    echo.
)

if not "!FAILED!"=="" (
    echo === Proyectos con error:!FAILED! ===
    echo Revisa los errores antes de continuar.
    pause
    exit /b 1
)

echo === Iniciando Tomcat en modo desarrollo ===
cd /d "%SCRIPT_DIR%..\"
docker-compose -f docker/docker-compose.dev.yml up -d --build

echo.
echo Tomcat arrancando... Siguiendo logs (Ctrl+C para salir, Tomcat sigue corriendo)
echo.
docker-compose -f docker/docker-compose.dev.yml logs -f
