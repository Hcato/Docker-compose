# Documento de Comunicación entre Microservicios
## Alón Hernández - Sistemas Operativos

---

## 🔗 Flujo de Comunicación

### 1. Frontend ↔ Backend

#### Request (Cliente → Servidor)

```
Cliente Web (localhost:80)
         ↓
    HTML/JavaScript
         ↓
    Fetch API / XMLHttpRequest
         ↓
    http://alon-backend:5000/datos (en red interna)
         ↓
    Backend Node.js/Express
```

**Ejemplo de código en Frontend:**
```javascript
const API_BASE_URL = 'http://alon-backend:5000';

fetch(`${API_BASE_URL}/datos`, {
    method: 'GET',
    mode: 'cors'  // Permite CORS
})
.then(response => response.json())
.then(data => console.log(data));
```

#### Response (Servidor → Cliente)

```
Backend (puerto 5000)
         ↓
    Express.js procesa request
         ↓
    JSON response
         ↓
    CORS headers
         ↓
    Cliente recibe datos
```

**Ejemplo de respuesta:**
```json
[
  {"id": 1, "nombre": "Alón Hernández", "email": "alon@example.com"},
  {"id": 2, "nombre": "Juan García", "email": "juan@example.com"}
]
```

---

### 2. Backend ↔ Database

#### Connection (Backend → PostgreSQL)

```
Backend Node.js
         ↓
    require('pg')
         ↓
    Pool connection
         ↓
    host: 'alon-postgres'  (DNS interno)
    port: 5432
    database: 'alon_db'
    user: 'alon_user'
         ↓
    PostgreSQL aceptar conexión
         ↓
    SELECT/INSERT/UPDATE/DELETE
         ↓
    Response
```

**Código en Backend:**
```javascript
const pool = new Pool({
    user: 'alon_user',
    password: 'alon_password',
    host: 'alon-postgres',  // Nombre del contenedor en red interna
    port: 5432,
    database: 'alon_db'
});

// Query
const result = await pool.query('SELECT * FROM datos');
```

#### SQL Execution Flow

```
Backend Query
    ↓
PostgreSQL Parser
    ↓
Query Executor
    ↓
Result Set
    ↓
Backend recibe datos
    ↓
JSON conversion
    ↓
Envía al Frontend
```

---

## 🌐 Red Interna (Docker Network)

### Configuración

```yaml
networks:
  alon_network:
    driver: bridge
    ipam:
      config:
        - subnet: 172.25.0.0/16
```

### Asignación de IPs

| Servicio | Contenedor | IP Probable | Puerto Interno |
|----------|-----------|-----------|---|
| Frontend | alon-frontend | 172.25.0.2 | 80 |
| Backend | alon-backend | 172.25.0.3 | 5000 |
| Database | alon-postgres | 172.25.0.4 | 5432 |

### Comunicación por Hostname

Dentro de la red, los contenedores se comunican por nombre:

```
ping alon-backend       # Resuelve a 172.25.0.3
ping alon-postgres      # Resuelve a 172.25.0.4
ping alon-frontend      # Resuelve a 172.25.0.2
```

---

## 🔐 Puertos y Exposición

### Puerto Mapping

```
┌─────────────────────────────────────┐
│         HOST (tu máquina)            │
├─────────────────────────────────────┤
│ localhost:80  ────→  alon-frontend  │
│ localhost:5000 ────→ alon-backend   │
│ localhost:5432 ────→ alon-postgres  │
└─────────────────────────────────────┘
```

### Puertos Públicos

```bash
# Acceso desde el HOST (fuera de Docker)
curl http://localhost:5000/datos
curl http://localhost/
curl postgresql://localhost:5432/alon_db
```

### Puertos Privados

```bash
# Acceso desde adentro de Docker (entre contenedores)
curl http://alon-backend:5000/datos    # Funcionará
curl http://alon-postgres:5432/...     # Puerto no expuesto pero alcanzable
```

---

## 📊 Flujo Completo de una Operación CRUD

### CREATE (POST /datos)

```
1. Usuario en Frontend
   ↓
2. Ingresa nombre y email
   ↓
3. Clic en "Agregar"
   ↓
4. JavaScript ejecuta:
   fetch('http://alon-backend:5000/datos', {
     method: 'POST',
     body: JSON.stringify({nombre, email})
   })
   ↓
5. Backend recibe POST
   ↓
6. Express.js valida datos
   ↓
7. Ejecuta query:
   INSERT INTO datos (nombre, email) 
   VALUES ('Alón', 'alon@example.com')
   ↓
8. PostgreSQL inserta y retorna ID (ejemplo: 4)
   ↓
9. Backend retorna JSON:
   {"id": 4, "nombre": "Alón", "email": "alon@example.com", ...}
   ↓
10. Frontend recibe respuesta
    ↓
11. Actualiza la lista y muestra mensaje de éxito
```

### READ (GET /datos)

```
1. Usuario clic en "Recargar Datos"
   ↓
2. fetch('http://alon-backend:5000/datos')
   ↓
3. Backend ejecuta:
   SELECT * FROM datos ORDER BY id DESC
   ↓
4. PostgreSQL retorna array de registros
   ↓
5. Backend retorna como JSON
   ↓
6. Frontend recibe y renderiza en HTML
```

### UPDATE (PUT /datos/:id)

```
1. Usuario hace clic en "Editar" (próxima versión)
   ↓
2. fetch('http://alon-backend:5000/datos/4', {
     method: 'PUT',
     body: JSON.stringify({nombre: "Alón V2", email: "..."})
   })
   ↓
3. Backend valida ID y datos
   ↓
4. PostgreSQL ejecuta UPDATE
   ↓
5. Retorna registro actualizado
   ↓
6. Frontend actualiza vista
```

### DELETE (DELETE /datos/:id)

```
1. Usuario ingresa ID en campo "Eliminar"
   ↓
2. Clic en "Eliminar"
   ↓
3. fetch('http://alon-backend:5000/datos/4', {
     method: 'DELETE'
   })
   ↓
4. Backend verifica existencia del registro
   ↓
5. PostgreSQL ejecuta:
   DELETE FROM datos WHERE id = 4
   ↓
6. Retorna confirmación
   ↓
7. Frontend actualiza lista
```

---

## 🔄 Ciclo de Vida y Dependencias

### Orden de Inicio

```
1. PostgreSQL inicia
   ├─ Healthcheck: pg_isready -U alon_user -d alon_db
   ├─ Espera 10s y reintenta si falla
   └─ Retorna OK cuando está listo
   
2. Backend inicia (depends_on: postgres health_ok)
   ├─ Espera a que PostgreSQL esté sano
   ├─ Conecta al pool de PostgreSQL
   ├─ Inicializa tabla "datos"
   ├─ Healthcheck: GET /health
   └─ Retorna OK cuando está listo
   
3. Frontend inicia (depends_on: backend health_ok)
   ├─ Espera a que Backend esté sano
   ├─ Levanta servidor http-server
   ├─ Healthcheck: GET /
   └─ Listo para recibir conexiones
```

### depends_on en docker-compose.yml

```yaml
services:
  alon-backend:
    depends_on:
      alon-postgres:
        condition: service_healthy  # Espera healthcheck

  alon-frontend:
    depends_on:
      alon-backend:
        condition: service_healthy  # Espera healthcheck
```

---

## 🧪 Pruebas de Comunicación

### Test 1: Verificar resolución DNS

```bash
# Desde el contenedor backend
docker exec alon-backend-api ping -c 1 alon-postgres
# Output: PING alon-postgres (172.25.0.4) ...

# Desde el contenedor frontend
docker exec alon-frontend-web ping -c 1 alon-backend
# Output: PING alon-backend (172.25.0.3) ...
```

### Test 2: Verificar conectividad de red

```bash
# Backend puede alcanzar PostgreSQL
docker exec alon-backend-api nc -zv alon-postgres 5432
# Output: succeeded

# Frontend puede alcanzar Backend
docker exec alon-frontend-web wget -q -O- http://alon-backend:5000/health
# Output: {"status":"ok",...}
```

### Test 3: Verificar CORS

```bash
# Request desde Frontend (simular)
curl -H "Origin: http://localhost" \
     -H "Access-Control-Request-Method: GET" \
     -X OPTIONS http://localhost:5000

# Debe retornar headers CORS apropiados
```

### Test 4: Latencia de red

```bash
# Medir tiempo de respuesta
time curl http://localhost:5000/datos

# Típicamente < 10ms en red local
```

---

## 🐛 Debugging de Comunicación

### Ver logs de conexión

```bash
# Backend intentando conectar a PostgreSQL
docker compose logs alon-backend | grep -i "postgres\|connection"

# PostgreSQL aceptando conexiones
docker compose logs alon-postgres | grep -i "listening\|connection"
```

### Inspeccionar red Docker

```bash
# Ver red creada
docker network ls | grep alon

# Inspeccionar servicios conectados
docker network inspect alon_network

# Resultado: mostrará todos los contenedores conectados y sus IPs
```

### Probar comandos SQL

```bash
# Conectarse a PostgreSQL desde host
docker exec -it alon-postgres-db psql -U alon_user -d alon_db

# Dentro de psql:
SELECT * FROM datos;
SELECT COUNT(*) FROM datos;
```

---

## 📈 Optimizaciones de Comunicación

### 1. Connection Pooling

El Backend usa connection pooling de PostgreSQL:

```javascript
const pool = new Pool({...});  // Reutiliza conexiones
// En lugar de crear nueva conexión por cada query
```

### 2. CORS Optimizado

```javascript
app.use(cors({
    origin: '*',  // Producción: especificar dominio
    methods: ['GET', 'POST', 'PUT', 'DELETE'],
    credentials: false,
    optionsSuccessStatus: 200
}));
```

### 3. Timeouts y Reintentos

```yaml
healthcheck:
  interval: 10s      # Verificar cada 10 segundos
  timeout: 5s        # Fallar si tarda > 5 segundos
  retries: 3         # Reintentar 3 veces
  start_period: 15s  # Esperar antes de verificar
```

---

## 🔒 Seguridad en la Comunicación

### Encriptación

- **Entre Frontend-Backend**: Agregar SSL/TLS en producción
- **Entre Backend-Database**: SSLMODE=require en producción
- **Variables de entorno**: Las credenciales se pasan por .env

### Validación

```javascript
// Backend valida todas las entradas
if (!nombre || !email) {
    return res.status(400).json({error: 'Datos incompletos'});
}
```

### CORS Restrictions

En producción, especificar origen:

```javascript
app.use(cors({
    origin: 'https://tudominio.com',  // Especificar
    credentials: true
}));
```

---

## 📝 Conclusión

La arquitectura de microservicios con Docker Compose permite:

✅ **Comunicación eficiente** entre servicios  
✅ **Aislamiento** con redes privadas  
✅ **Escalabilidad** horizontal independiente  
✅ **Confiabilidad** con healthchecks  
✅ **Mantenibilidad** con dependencies claras  

---

**Documento de comunicación de microservicios**  
Alón Hernández - Noviembre 2024
