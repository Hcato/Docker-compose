@echo off
REM Script para inicializar Git y subir a GitHub
REM Alón Hernández - Microservicios Docker Compose

setlocal enabledelayedexpansion

echo.
echo ================================
echo GitHUB INITIALIZATION SCRIPT
echo ================================
echo.

REM Colores para Windows (usando > para simular)
echo ===== PASO 1: Verificar Git =====
git --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Git no está instalado
    echo Descarga de: https://git-scm.com/download/win
    pause
    exit /b 1
)
echo OK: Git encontrado
echo.

REM Ir a la carpeta
cd /d "c:\Users\alonh\OneDrive\Desktop\production\Study\7mo\SistemasOperativos\DockerCompose"
echo.
echo Carpeta: %cd%
echo.

echo ===== PASO 2: Inicializar repositorio =====
if not exist ".git" (
    echo Inicializando Git...
    git init
    git config user.name "Alón Hernández"
    git config user.email "alonh@example.com"
    echo OK: Repositorio inicializado
) else (
    echo OK: Repositorio ya existe
)
echo.

echo ===== PASO 3: Agregar archivos =====
echo Añadiendo archivos...
git add .
echo.
git status
echo.

echo ===== PASO 4: Crear primer commit =====
git commit -m "feat: Arquitectura completa de microservicios Docker Compose

- Frontend: HTML/JS con http-server
- Backend: Express.js con API REST
- Database: PostgreSQL con persistencia
- Orquestación: docker-compose.yml
- Documentación completa
- Endpoint especial: /hernandez
- CRUD completo: GET, POST, PUT, DELETE
- Volúmenes nombrados para persistencia
- Red interna para comunicación segura"

if errorlevel 1 (
    echo ERROR: No hay cambios para hacer commit
    goto :END
)
echo OK: Commit creado
echo.

echo ===== INFORMACION IMPORTANTE =====
echo.
echo Para continuar, necesitas:
echo.
echo 1. Crear repositorio en GitHub:
echo    - Ir a https://github.com/new
echo    - Nombre: DockerCompose
echo    - Seleccionar: Public
echo    - Crear repositorio
echo.
echo 2. Agregar remote (reemplaza TU_USUARIO):
echo    git remote add origin https://github.com/TU_USUARIO/DockerCompose.git
echo.
echo 3. Hacer push:
echo    git branch -M main
echo    git push -u origin main
echo.

goto :END

:END
echo.
echo ===== SCRIPT COMPLETADO =====
echo.
pause
