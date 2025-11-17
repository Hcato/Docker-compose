#!/bin/bash
# Script para inicializar Git y preparar para GitHub
# Alón Hernández - Microservicios Docker Compose

echo ""
echo "================================"
echo "🚀 GITHUB INITIALIZATION SCRIPT"
echo "================================"
echo ""

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_section() {
    echo -e "${BLUE}═══ $1 ═══${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ️  $1${NC}"
}

# PASO 1: Verificar Git
print_section "PASO 1: Verificar Git"
if ! command -v git &> /dev/null; then
    print_error "Git no está instalado"
    echo "Descarga de: https://git-scm.com/download/linux"
    exit 1
fi
print_success "Git encontrado: $(git --version)"
echo ""

# PASO 2: Navegar a carpeta
print_section "PASO 2: Navegar a carpeta"
REPO_DIR="./DockerCompose"
if [ ! -d "$REPO_DIR" ]; then
    print_error "Carpeta DockerCompose no encontrada"
    exit 1
fi
cd "$REPO_DIR"
print_success "Ubicación: $(pwd)"
echo ""

# PASO 3: Inicializar Git
print_section "PASO 3: Inicializar repositorio Git"
if [ ! -d ".git" ]; then
    print_info "Inicializando Git..."
    git init
    git config user.name "Alón Hernández"
    git config user.email "alonh@example.com"
    print_success "Repositorio inicializado"
else
    print_info "Repositorio Git ya existe"
fi
echo ""

# PASO 4: Agregar archivos
print_section "PASO 4: Agregar archivos"
print_info "Listando archivos..."
git status
echo ""
print_info "Agregando archivos..."
git add .
print_success "Archivos agregados"
echo ""

# PASO 5: Crear commit
print_section "PASO 5: Crear primer commit"
git commit -m "feat: Arquitectura completa de microservicios Docker Compose

- Frontend: HTML/JS con http-server (puerto 80)
- Backend: Express.js con API REST (puerto 5000)
- Database: PostgreSQL con persistencia (puerto 5432)
- Orquestación: docker-compose.yml con redes y volúmenes
- Documentación: README, QUICKSTART, ARQUITECTURA, COMUNICACION
- Endpoint especial: /hernandez retorna nombre completo
- CRUD completo: GET, POST, PUT, DELETE
- Volúmenes nombrados para persistencia de datos
- Red interna para comunicación segura entre servicios
- Health checks para cada contenedor
- Scripts de prueba y validación"

if [ $? -eq 0 ]; then
    print_success "Commit creado"
else
    print_error "Error al crear commit"
fi
echo ""

# PASO 6: Mostrar instrucciones
print_section "PROXIMOS PASOS"
echo ""
echo -e "${YELLOW}1. Crear repositorio en GitHub:${NC}"
echo "   - Ir a https://github.com/new"
echo "   - Nombre: ${GREEN}DockerCompose${NC}"
echo "   - Descripción: Arquitectura de Microservicios con Docker Compose"
echo "   - Visibilidad: ${GREEN}Public${NC}"
echo "   - Habilitar: Add .gitignore (Python o personalizado)"
echo "   - Crear repositorio"
echo ""

echo -e "${YELLOW}2. Agregar remote (reemplaza TU_USUARIO):${NC}"
echo "   ${GREEN}git remote add origin https://github.com/TU_USUARIO/DockerCompose.git${NC}"
echo ""

echo -e "${YELLOW}3. Hacer push:${NC}"
echo "   ${GREEN}git branch -M main${NC}"
echo "   ${GREEN}git push -u origin main${NC}"
echo ""

echo -e "${YELLOW}4. Verificar en GitHub:${NC}"
echo "   https://github.com/TU_USUARIO/DockerCompose"
echo ""

# PASO 7: Resumen
print_section "RESUMEN"
echo ""
print_success "Git inicializado localmente"
print_success "Archivos agregados y commiteados"
print_info "Pendiente: Agregar remote y hacer push"
echo ""
print_success "El repositorio está listo para subir a GitHub"
echo ""
print_section "COMANDOS RAPIDOS"
echo ""
echo "Ver logs:"
echo "   ${GREEN}git log --oneline${NC}"
echo ""
echo "Ver estado:"
echo "   ${GREEN}git status${NC}"
echo ""
echo "Ver diferencias:"
echo "   ${GREEN}git diff${NC}"
echo ""
echo "Cambiar remote:"
echo "   ${GREEN}git remote set-url origin [nueva-url]${NC}"
echo ""

echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✅ SCRIPT COMPLETADO - LISTO PARA GITHUB${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
echo ""
