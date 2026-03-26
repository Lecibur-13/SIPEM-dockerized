@echo off
REM Script para verificar si Maven está instalado y configurado

echo Verificando instalacion de Maven...
echo.

REM Verificar si mvn está en el PATH
where mvn >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Maven no encontrado en PATH
    echo.
    echo Por favor instala Maven siguiendo las instrucciones en INSTALL_MAVEN.md
    echo.
    echo O verifica que:
    echo   1. Maven este instalado
    echo   2. MAVEN_HOME este configurado como variable de entorno
    echo   3. %%MAVEN_HOME%%\bin este en PATH
    echo   4. Hayas abierto una nueva ventana de terminal despues de configurar
    exit /b 1
)

echo [OK] Maven encontrado
echo.
call mvn --version
echo.
echo Maven esta listo para usar!
echo.
echo Puedes construir proyectos con:
echo   .\scripts\build-project.bat [nombre-proyecto]
echo   .\scripts\build-all.bat

