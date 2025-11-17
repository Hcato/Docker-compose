#!/bin/bash
# Script para test de persistencia
# Alón Hernández - Docker Compose

echo "💾 Test de Persistencia de Datos"
echo "=================================="
echo ""

print_info() {
    echo "ℹ️  $1"
}

print_success() {
    echo "✅ $1"
}

print_error() {
    echo "❌ $1"
}

# Paso 1: Obtener cantidad inicial
print_info "Paso 1: Contando registros iniciales..."
initial_count=$(curl -s http://localhost:5000/stats | grep -o '"total_registros":[0-9]*' | grep -o '[0-9]*')
echo "   Registros iniciales: $initial_count"
echo ""

# Paso 2: Agregar nuevo registro
print_info "Paso 2: Agregando nuevo registro..."
create_response=$(curl -s -X POST http://localhost:5000/datos \
  -H "Content-Type: application/json" \
  -d '{"nombre":"Test Persistencia","email":"persist@test.com"}')

if echo "$create_response" | grep -q "id"; then
    print_success "Registro agregado"
    NEW_ID=$(echo "$create_response" | grep -o '"id":[0-9]*' | head -1 | grep -o '[0-9]*')
    echo "   ID del nuevo registro: $NEW_ID"
else
    print_error "No se pudo agregar registro"
    exit 1
fi
echo ""

# Paso 3: Verificar que existe
print_info "Paso 3: Verificando que el registro existe..."
get_response=$(curl -s http://localhost:5000/datos/$NEW_ID)
if echo "$get_response" | grep -q "persist@test.com"; then
    print_success "Registro verificado en base de datos"
else
    print_error "No se puede encontrar el registro"
    exit 1
fi
echo ""

# Paso 4: Detener contenedores
print_info "Paso 4: Deteniendo contenedores..."
docker compose stop
print_success "Contenedores detenidos"
echo ""

# Paso 5: Esperar
print_info "Paso 5: Esperando 10 segundos..."
sleep 10
echo ""

# Paso 6: Reiniciar contenedores
print_info "Paso 6: Reiniciando contenedores..."
docker compose up -d
print_success "Contenedores reiniciados"
echo ""

# Paso 7: Esperar a que se levanten
print_info "Paso 7: Esperando a que servicios estén listos..."
sleep 15
echo ""

# Paso 8: Verificar que el registro persiste
print_info "Paso 8: Verificando que el registro persiste..."
recovered_response=$(curl -s http://localhost:5000/datos/$NEW_ID)
if echo "$recovered_response" | grep -q "persist@test.com"; then
    print_success "✨ DATOS PERSISTIERON CORRECTAMENTE"
    echo ""
    echo "Registro recuperado:"
    echo "$recovered_response"
else
    print_error "Los datos NO persistieron"
    exit 1
fi
echo ""

# Paso 9: Contar registros finales
print_info "Paso 9: Contando registros finales..."
final_count=$(curl -s http://localhost:5000/stats | grep -o '"total_registros":[0-9]*' | grep -o '[0-9]*')
echo "   Registros finales: $final_count"
echo ""

print_success "✅ TEST DE PERSISTENCIA COMPLETADO CON ÉXITO"
echo ""
