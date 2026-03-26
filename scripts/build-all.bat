@echo off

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

REM Proyectos a construir
set PROJECTS[0]=sipem_auditoria_medica
set PROJECTS[1]=trabajo_social_cem
set PROJECTS[2]=trabajo_social_umf
set PROJECTS[3]=seceisset

echo === Construyendo todos los proyectos JSP ===
echo.

REM Crear directorio de deployments si no existe
if not exist "%DEPLOY_DIR%" mkdir "%DEPLOY_DIR%"

set SUCCESS_COUNT=0
set FAIL_COUNT=0
set FAILED_PROJECTS=

REM Iterar sobre cada proyecto
for /L %%i in (0,1,3) do (
    set PROJECT=!PROJECTS[%%i]!
    set PROJECT_DIR=%BASE_DIR%\!PROJECT!

    if not exist "!PROJECT_DIR!" (
        echo Proyecto no encontrado: !PROJECT_DIR!
        set /a FAIL_COUNT+=1
        set FAILED_PROJECTS=!FAILED_PROJECTS! !PROJECT!
    ) else (
        echo Construyendo: !PROJECT!...
        cd /d "!PROJECT_DIR!"

        call mvn clean package -DskipTests > "%TEMP%\maven-build-!PROJECT!.log" 2>&1
        if !ERRORLEVEL! neq 0 (
            echo Error al construir !PROJECT!
            echo.
            echo ========================================
            echo Ultimas lineas del log de Maven:
            echo ========================================
            powershell -Command "Get-Content '%TEMP%\maven-build-!PROJECT!.log' -Tail 50"
            echo.
            echo Log completo guardado en: %TEMP%\maven-build-!PROJECT!.log
            echo.
            set /a FAIL_COUNT+=1
            set FAILED_PROJECTS=!FAILED_PROJECTS! !PROJECT!
        ) else (
            echo !PROJECT! construido exitosamente
            set /a SUCCESS_COUNT+=1

            REM Verificar que el WAR se genero
            if exist "%DEPLOY_DIR%\!PROJECT!.war" (
                echo   WAR generado: %DEPLOY_DIR%\!PROJECT!.war
            ) else (
                echo   Advertencia: WAR no encontrado en %DEPLOY_DIR%\!PROJECT!.war
            )
        )
    )

    echo.
)

REM Resumen
echo === Resumen ===
echo Exitosos: %SUCCESS_COUNT%
if %FAIL_COUNT% gtr 0 (
    echo Fallidos: %FAIL_COUNT%
    echo Proyectos fallidos:%FAILED_PROJECTS%
    echo.
    echo Revisa los logs en: %TEMP%\maven-build-*.log
    echo Presiona cualquier tecla para continuar...
    pause >nul
    exit /b 1
) else (
    echo Todos los proyectos se construyeron exitosamente
    exit /b 0
)
