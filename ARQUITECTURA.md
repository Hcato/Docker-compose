# 🏗️ ARQUITECTURA DETALLADA

## Sistema de Microservicios - Alón Hernández

### Diagrama de Componentes

```
┌─────────────────────────────────────────────────────────────┐
│                         HOST MACHINE                        │
│                   (Tu Computadora)                          │
│                                                              │
│  Puerto 80    Puerto 5000    Puerto 5432                    │
│      │            │              │                          │
│      ▼            ▼              ▼                          │
├──────────────────────────────────────────────────────────────┤
│                    DOCKER ENVIRONMENT                        │
│                                                              │
│   ┌──────────────────────────────────────────────────────┐  │
│   │         DOCKER BRIDGE NETWORK: alon_network          │  │
│   │              Subnet: 172.25.0.0/16                   │  │
│   │                                                       │  │
│   │  ┌──────────────────┐  ┌──────────────────┐          │  │
│   │  │  FRONTEND        │  │    BACKEND       │          │  │
│   │  │ ┌──────────────┐ │  │  ┌──────────────┐ │        │  │
│   │  │ │ alon-frontend│ │  │  │ alon-backend │ │        │  │
│   │  │ │              │ │  │  │              │ │        │  │
│   │  │ │ http-server  │ │  │  │ Express.js   │ │        │  │
│   │  │ │ Puerto: 80   │◄─┼──┼─►│ Puerto: 5000 │ │        │  │
│   │  │ │ HTML + JS    │ │  │  │              │ │        │  │
│   │  │ │              │ │  │  │ Node.js 18   │ │        │  │
│   │  │ └──────────────┘ │  │  └──────┬───────┘ │        │  │
│   │  │                  │  │         │         │        │  │
│   │  │   Imagen Base:   │  │         │         │        │  │
│   │  │  node:18-alpine  │  │   Imagen Base:   │        │  │
│   │  │                  │  │  node:18-alpine  │        │  │
│   │  └──────────────────┘  └──────────────────┘        │  │
│   │         ▲                                 ▲          │  │
│   │         │                                 │          │  │
│   │         │ depends_on:health_ok            │          │  │
│   │         │                                 │          │  │
│   │         │                                 ▼          │  │
│   │         │                     ┌──────────────────┐  │  │
│   │         │                     │    DATABASE      │  │  │
│   │         │                     │ ┌──────────────┐ │  │  │
│   │         │                     │ │ alon-postgres│ │  │  │
│   │         │                     │ │              │ │  │  │
│   │         │                     │ │ PostgreSQL   │ │  │  │
│   │         │                     │ │ Puerto: 5432 │ │  │  │
│   │         │                     │ │              │ │  │  │
│   │         │                     │ │ Base: alon_db│ │  │  │
│   │         │                     │ │              │ │  │  │
│   │         │                     │ │ User: alon_u │ │  │  │
│   │         │                     │ │ Pass: alon_p │ │  │  │
│   │         │                     │ └──────────────┘ │  │  │
│   │         │                     │                  │  │  │
│   │         │                     │ Imagen Base:     │  │  │
│   │         │                     │ postgres:15-aln  │  │  │
│   │         │                     └──────────────────┘  │  │
│   │         │                           ▲               │  │
│   │         │ depends_on:health_ok      │               │  │
│   │         └───────────────────────────┘               │  │
│   │                                                       │  │
│   └───────────────────────────────────────────────────────┘  │
│                                                              │
│   ┌──────────────────────────────────────────────────────┐  │
│   │            VOLÚMENES (Persistencia)                  │  │
│   │                                                       │  │
│   │  • alon_db_data  → /var/lib/postgresql/data          │  │
│   │  • alon_backend_logs → /app/logs                     │  │
│   │  • alon_frontend_logs → /var/log/http-server         │  │
│   │                                                       │  │
│   └───────────────────────────────────────────────────────┘  │
│                                                              │
└──────────────────────────────────────────────────────────────┘
```

---

## Flujo de Datos

### Request HTTP Típico

```
1. CLIENTE
   └─ Usuario abre http://localhost

2. FRONTEND (Puerto 80)
   └─ http-server sirve index.html
   └─ JavaScript carga
   └─ intenta conectar a API

3. FETCH API (JavaScript)
   └─ fetch('http://alon-backend:5000/datos')
   └─ Request HTTP

4. BACKEND (Puerto 5000)
   ├─ Express.js recibe GET /datos
   ├─ Valida request
   ├─ Prepara query SQL
   ├─ Conecta a Pool PostgreSQL
   └─ Envía query

5. POSTGRESQL (Puerto 5432)
   ├─ Recibe: SELECT * FROM datos ORDER BY id DESC
   ├─ Ejecuta query en tabla "datos"
   ├─ Obtiene resultados
   └─ Retorna rows al Backend

6. BACKEND (Procesamiento)
   ├─ Recibe array de rows
   ├─ Convierte a JSON
   ├─ Agrega headers CORS
   └─ Retorna response

7. FRONTEND (JavaScript)
   ├─ Recibe JSON
   ├─ Parsea datos
   ├─ Renderiza HTML
   └─ Muestra en pantalla

8. USUARIO
   └─ Ve tabla con datos
```

---

## Configuración de Red

### Bridge Network

```
Docker Bridge Network "alon_network"
├─ Gateway: 172.25.0.1
├─ Subnet: 172.25.0.0/16
│
├─ alon-frontend: 172.25.0.2
│  ├─ Puerto interno: 80
│  └─ Mapeo: 0.0.0.0:80 → 172.25.0.2:80
│
├─ alon-backend: 172.25.0.3
│  ├─ Puerto interno: 5000
│  └─ Mapeo: 0.0.0.0:5000 → 172.25.0.3:5000
│
└─ alon-postgres: 172.25.0.4
   ├─ Puerto interno: 5432
   └─ Mapeo: 0.0.0.0:5432 → 172.25.0.4:5432
```

### DNS Interno

Dentro de la red Docker, los contenedores pueden resolverse por nombre:

```
Frontend quiere conectar a Backend:
┌────────────────────────────┐
│ fetch('http://alon-backend:5000')
│         │
│         ▼
│ ¿Quién es alon-backend?
│         │
│         ▼
│ Docker DNS: 172.25.0.3
│         │
│         ▼
│ Conectar a 172.25.0.3:5000 ✅
└────────────────────────────┘
```

---

## Ciclo de Vida de los Servicios

### Secuencia de Arranque

```
1. docker compose up -d
   └─ Docker crea red alon_network

2. PostgreSQL inicia
   ├─ Carga imagen postgres:15-alpine
   ├─ Crea volumen alon_db_data
   ├─ Inicia proceso postgres
   ├─ Listening en 0.0.0.0:5432
   ├─ Ejecuta init.sql
   │  └─ CREATE TABLE datos (...)
   │  └─ INSERT datos iniciales
   └─ Healthcheck: ✅ pg_isready

3. Backend inicia (espera PostgreSQL healthcheck OK)
   ├─ Carga imagen node:18-alpine
   ├─ npm install
   ├─ Carga server.js
   ├─ Conecta a Pool PostgreSQL (host: alon-postgres)
   ├─ Inicializa tabla si no existe
   ├─ Listening en 0.0.0.0:5000
   └─ Healthcheck: ✅ GET /health

4. Frontend inicia (espera Backend healthcheck OK)
   ├─ Carga imagen node:18-alpine
   ├─ npm install -g http-server
   ├─ Copia index.html
   ├─ http-server -p 80
   ├─ Listening en 0.0.0.0:80
   └─ Healthcheck: ✅ GET /

5. Sistema listo
   └─ Todos los servicios online
```

### Secuencia de Shutdown

```
1. docker compose down
   └─ Envía SIGTERM a todos los contenedores

2. Frontend
   └─ http-server detiene gracefully

3. Backend
   └─ Express cierra server
   └─ Pool PostgreSQL cierra conexiones

4. PostgreSQL
   └─ Flush buffers
   └─ Cierra archivos
   └─ Volumen alon_db_data persiste

5. Red y volúmenes permanecen
   └─ Datos persisten para próximo arranque
```

---

## Persistencia de Datos

### Volumen alon_db_data

```
HOST FILE SYSTEM                DOCKER CONTAINER
      │                                │
      │  /var/lib/docker/volumes/     │
      │  alon_db_data/_data/          │
      │                                │
      └────────────mount───────────────┤
                                       │
                         /var/lib/postgresql/data
                         ├─ base/
                         ├─ pg_tblspc/
                         ├─ pg_twophase/
                         ├─ postgresql.conf
                         ├─ pg_hba.conf
                         └─ ...
```

### Flujo de Persistencia

```
1. Datos en Memoria
   └─ PostgreSQL buffer cache

2. Datos en WAL (Write-Ahead Log)
   └─ /var/lib/postgresql/data/pg_wal/

3. Datos en Disco (Volume)
   └─ /var/lib/postgresql/data/base/

4. docker compose down
   └─ Volumen persiste

5. docker compose up -d
   └─ PostgreSQL recupera datos del volumen
   └─ Todos los registros intactos ✅
```

---

## Endpoints de API - Diagrama Detallado

```
GET /
└─ Retorna info general de la API

GET /health
└─ Retorna {"status":"ok"}

GET /hernandez
└─ Retorna nombre completo: "Alón Hernández"

GET /datos
├─ Query: SELECT * FROM datos ORDER BY id DESC
├─ Database query
└─ Retorna array de registros

POST /datos
├─ Body: {nombre, email}
├─ Query: INSERT INTO datos (nombre, email) VALUES (...)
├─ Database insert
└─ Retorna registro creado con ID

PUT /datos/:id
├─ Body: {nombre, email}
├─ Query: UPDATE datos SET ... WHERE id = :id
├─ Database update
└─ Retorna registro actualizado

DELETE /datos/:id
├─ Query: DELETE FROM datos WHERE id = :id
├─ Database delete
└─ Retorna confirmación

GET /stats
├─ Query: SELECT COUNT(*) FROM datos
└─ Retorna estadísticas
```

---

## Dependencias y Condiciones

```
docker-compose.yml:

alon-postgres
├─ Healthcheck: pg_isready
├─ Esperado: ✅ (puede aceptar conexiones)
└─ Tiempo: 10s inicial, después cada 10s

alon-backend
├─ depends_on:
│  └─ alon-postgres: condition: service_healthy
├─ Espera hasta que PostgreSQL esté ✅
├─ Luego inicia
├─ Healthcheck: GET /health
└─ Status: ✅ (API respondiendo)

alon-frontend
├─ depends_on:
│  └─ alon-backend: condition: service_healthy
├─ Espera hasta que Backend esté ✅
├─ Luego inicia
├─ Healthcheck: GET /
└─ Status: ✅ (Página cargando)
```

---

## Escenarios de Comunicación

### Escenario 1: Frontend → Backend

```
HTML en el navegador
    │
    ├─ <script> carga index.html
    │
    ├─ fetch('http://alon-backend:5000/datos')
    │
    ├─ Browser resuelve 'alon-backend' usando Docker DNS
    │   └─ ¿IP de alon-backend? → 172.25.0.3
    │
    ├─ TCP connection a 172.25.0.3:5000
    │
    ├─ HTTP GET /datos
    │
    ├─ Backend recibe en Express
    │
    ├─ Backend responde con JSON
    │
    ├─ Browser recibe respuesta
    │
    └─ JavaScript renderiza tabla
```

### Escenario 2: Backend → Database

```
Express.js en Backend
    │
    ├─ const pool = new Pool({host: 'alon-postgres'})
    │
    ├─ pool.query('SELECT * FROM datos')
    │
    ├─ Node.js resuelve 'alon-postgres'
    │   └─ ¿IP de alon-postgres? → 172.25.0.4
    │
    ├─ TCP connection a 172.25.0.4:5432
    │
    ├─ PostgreSQL protocol (binary)
    │
    ├─ Envía query: SELECT * FROM datos
    │
    ├─ PostgreSQL ejecuta
    │
    ├─ Retorna rows
    │
    ├─ Backend convierte a JSON
    │
    └─ Retorna al cliente
```

### Escenario 3: Frontend no puede acceder a Database

```
Frontend NO puede hacer:
fetch('http://alon-postgres:5432/...')
    └─ ❌ PostgreSQL no es un servicio HTTP
    └─ ❌ Frontend no conoce SQL
    └─ ❌ No hay CORS configurado en PostgreSQL

Debe ir a través del Backend:
fetch('http://alon-backend:5000/datos')
    └─ ✅ Express maneja HTTP
    └─ ✅ CORS configurado
    └─ ✅ Backend conecta a PostgreSQL
```

---

## Recursos Utilizados

### CPU

```
alon-frontend
└─ Mínimo cuando idle
└─ Máximo durante transferencias

alon-backend
└─ Bajo generalmente
└─ Picos al procesar queries

alon-postgres
└─ Bajo en idle
└─ Proporcional a queries
```

### Memoria

```
alon-frontend
└─ ~50-100 MB

alon-backend
└─ ~150-250 MB (con Pool de conexiones)

alon-postgres
└─ ~100-300 MB (según datos)
```

### Almacenamiento

```
alon_db_data volume
└─ Inicial: ~30 MB
└─ Crece con cada INSERT
└─ ~1 KB por registro aproximadamente
```

---

## Seguridad en la Arquitectura

### Isolamiento

```
✅ Contenedores aislados (no pueden acceder mutuamente sin red)
✅ Red interna bridge (tráfico no visible desde HOST)
✅ Puertos solo expuestos explícitamente
```

### Credenciales

```
❌ Hardcoded en código
✅ Variables de entorno (.env)
❌ Credenciales en GitHub
✅ .gitignore excluye .env
```

### CORS

```
✅ Habilitado para permitir Frontend → Backend
⚠️  En producción: especificar origin exacto
✅ No permite acceso DIRECTO a Database
```

---

**Arquitectura completa documentada**  
Alón Hernández - Noviembre 2024
