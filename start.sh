#!/bin/bash
# Script para iniciar la arquitectura de microservicios
# Alón Hernández - Docker Compose

echo "=================================="
echo "🚀 Iniciando Microservicios"
echo "=================================="
echo ""

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Función para imprimir con color
print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Verificar Docker
print_info "Verificando Docker..."
if ! command -v docker &> /dev/null; then
    print_error "Docker no está instalado"
    exit 1
fi
print_success "Docker encontrado: $(docker --version)"

# Verificar Docker Compose
print_info "Verificando Docker Compose..."
if ! command -v docker compose &> /dev/null; then
    print_error "Docker Compose no está instalado"
    exit 1
fi
print_success "Docker Compose encontrado"

# Detener contenedores previos
print_info "Limpiando ejecuciones previas..."
docker compose down 2>/dev/null
print_success "Limpieza completada"

# Construir imágenes
print_info "Construyendo imágenes..."
docker compose build --no-cache
if [ $? -ne 0 ]; then
    print_error "Error al construir imágenes"
    exit 1
fi
print_success "Imágenes construidas correctamente"

# Iniciar servicios
print_info "Iniciando servicios..."
docker compose up -d

if [ $? -ne 0 ]; then
    print_error "Error al iniciar servicios"
    exit 1
fi

print_success "Servicios iniciados"

# Esperar a que estén listos
print_info "Esperando a que los servicios estén listos..."
sleep 10

# Verificar estado
print_info "Verificando estado de servicios..."
docker compose ps

# Esperar a healthchecks
print_info "Esperando healthchecks..."
sleep 5

# Verificar conectividad
print_info "Verificando conectividad..."

# Probar Frontend
if curl -s http://localhost > /dev/null; then
    print_success "Frontend accesible en http://localhost"
else
    print_warning "Frontend no responde aún"
fi

# Probar Backend
if curl -s http://localhost:5000/health > /dev/null; then
    print_success "Backend accesible en http://localhost:5000"
else
    print_warning "Backend no responde aún"
fi

# Probar Base de Datos
if docker exec alon-postgres-db pg_isready -U alon_user > /dev/null 2>&1; then
    print_success "Base de datos PostgreSQL lista"
else
    print_warning "Base de datos aún no está lista"
fi

echo ""
print_info "═══════════════════════════════════════════"
print_info "🎉 Microservicios de Alón Hernández"
print_info "═══════════════════════════════════════════"
print_info ""
print_info "📱 Frontend:  http://localhost"
print_info "🔌 Backend:   http://localhost:5000"
print_info "🗄️  Database: localhost:5432"
print_info ""
print_info "📝 Logs:"
print_info "   docker compose logs -f"
print_info ""
print_info "🛑 Detener servicios:"
print_info "   docker compose down"
print_info ""
print_info "═══════════════════════════════════════════"
print_info ""
