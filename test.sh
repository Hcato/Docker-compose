#!/bin/bash
# Script para ejecutar tests de la arquitectura
# Alón Hernández - Docker Compose

echo "🧪 Pruebas de Arquitectura de Microservicios"
echo "=============================================="
echo ""

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

PASSED=0
FAILED=0

# Función de test
test_endpoint() {
    local name=$1
    local url=$2
    local method=${3:-GET}
    local data=$4
    
    echo -n "🔍 Test: $name ... "
    
    if [ -z "$data" ]; then
        response=$(curl -s -X $method "$url")
    else
        response=$(curl -s -X $method "$url" -H "Content-Type: application/json" -d "$data")
    fi
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ PASSOU${NC}"
        echo "   Response: ${response:0:100}..."
        PASSED=$((PASSED+1))
    else
        echo -e "${RED}❌ FALHOU${NC}"
        FAILED=$((FAILED+1))
    fi
    echo ""
}

# Esperar a que servicios estén listos
echo "⏳ Esperando que los servicios estén listos..."
sleep 5
echo ""

# Tests
echo -e "${BLUE}═══ TESTS DE CONECTIVIDAD ═══${NC}"
test_endpoint "Frontend accesible" "http://localhost"
test_endpoint "Backend health check" "http://localhost:5000/health"
test_endpoint "Endpoint especial /hernandez" "http://localhost:5000/hernandez"

echo -e "${BLUE}═══ TESTS CRUD ═══${NC}"
test_endpoint "GET todos los datos" "http://localhost:5000/datos"

echo -n "🔍 Test: POST crear nuevo registro ... "
create_response=$(curl -s -X POST "http://localhost:5000/datos" \
  -H "Content-Type: application/json" \
  -d '{"nombre":"Test User","email":"test@example.com"}')

if echo "$create_response" | grep -q "id"; then
    echo -e "${GREEN}✅ PASSOU${NC}"
    echo "   Response: ${create_response:0:100}..."
    PASSED=$((PASSED+1))
    
    # Extraer ID para pruebas posteriores
    NEW_ID=$(echo "$create_response" | grep -o '"id":[0-9]*' | head -1 | grep -o '[0-9]*')
else
    echo -e "${RED}❌ FALHOU${NC}"
    FAILED=$((FAILED+1))
fi
echo ""

if [ -n "$NEW_ID" ]; then
    test_endpoint "GET registro específico" "http://localhost:5000/dados/$NEW_ID"
    test_endpoint "PUT actualizar registro" "http://localhost:5000/dados/$NEW_ID" "PUT" '{"nombre":"Updated Name","email":"updated@example.com"}'
    test_endpoint "DELETE eliminar registro" "http://localhost:5000/dados/$NEW_ID" "DELETE"
fi

echo -e "${BLUE}═══ TESTS DE PERSISTENCIA ═══${NC}"
test_endpoint "Stats de registros" "http://localhost:5000/stats"

# Resultados
echo ""
echo "=============================================="
echo -e "${BLUE}📊 RESULTADOS FINALES${NC}"
echo "=============================================="
echo -e "✅ Pasados:  ${GREEN}$PASSED${NC}"
echo -e "❌ Falhos:   ${RED}$FAILED${NC}"
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}🎉 ¡TODOS LOS TESTS PASARON!${NC}"
    exit 0
else
    echo -e "${RED}⚠️  Algunos tests fallaron${NC}"
    exit 1
fi
