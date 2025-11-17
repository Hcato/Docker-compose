#  Arquitectura de Microservicios con Docker Compose

##  Héctor Alonso Molina Jiménez

**Proyecto**: Sistemas Operativos - Actividad Individual  
**Institución**: Universidad Politecnica de Chiapas 
**Semestre**: 7mo C 
**Tema**: Docker Compose - Microservicios

---

## 📋 Índice

1. [Objetivo General](#objetivo-general)
2. [Requisitos del Sistema](#requisitos-del-sistema)
3. [Arquitectura](#arquitectura)
4. [Estructura de Carpetas](#estructura-de-carpetas)
5. [Servicios](#servicios)
6. [Instalación y Ejecución](#instalación-y-ejecución)
7. [Pruebas](#pruebas)
8. [Persistencia de Datos](#persistencia-de-datos)
9. [Endpoints de la API](#endpoints-de-la-api)
10. [Comunicación entre Servicios](#comunicación-entre-servicios)
11. [Troubleshooting](#troubleshooting)
12. [Conclusiones](#conclusiones)
13. [Repositorio GitHub](#repositorio-github)
14. [Repositorio GitHub](#GOD-Despliegue-en-AWS-EC2)
---

## Objetivo General

Diseñar e implementar una arquitectura de microservicios utilizando Docker Compose que integre:

- **Frontend Web**: Interfaz HTML/JS que consume datos de una API REST
- **Backend API**: API REST en Node.js/Express con operaciones CRUD
- **Base de Datos**: PostgreSQL con persistencia de datos mediante volúmenes
- **Redes Internas**: Comunicación segura entre contenedores
- **Orquestación**: Gestión de dependencias y ciclo de vida con Docker Compose

---

## Requisitos del Sistema

### Software Necesario

- **Docker**: v20.10 o superior
- **Docker Compose**: v1.29 o superior
- **Git**: Para clonar el repositorio

### Verificar Instalación

```bash
docker --version
docker compose version
```

### Requisitos de Hardware

- **RAM**: Mínimo 2 GB disponibles
- **Espacio en Disco**: Mínimo 5 GB
- **CPU**: 2 núcleos

---

## Arquitectura

### Diagrama General

```
┌─────────────────────────────────────────────────────────────┐
│                     DOCKER NETWORK                          │
│                  (hector_network 172.25.0.0/16)              │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────┐  │
│  │   FRONTEND       │  │    BACKEND       │  │ DATABASE │  │
│  │ (hector-frontend)  │──│  (hector-backend)  │──│ (hector-   │  │
│  │                  │  │                  │  │ postgres)│  │
│  │ Port: 80         │  │ Port: 5000       │  │ Port:    │  │
│  │                  │  │                  │  │ 5432     │  │
│  │ HTML + JS +      │  │ Express.js       │  │          │  │
│  │ http-server      │  │ Node.js 18       │  │ Postgres │  │
│  │                  │  │                  │  │ 15       │  │
│  └──────────────────┘  └──────────────────┘  └──────────┘  │
│         │                      │                    │        │
│         └──────────────────────┼────────────────────┘        │
│                                │                             │
│                          CORS habilitado                      │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

### Flujo de Datos

```
Cliente Web (http://localhost)
    │
    ├─→ Frontend [Puerto 80]
    │    └─→ Solicita datos
    │
    └─→ Backend API [Puerto 5000]
         └─→ Procesa CRUD
              └─→ PostgreSQL [Puerto 5432]
                  └─→ Almacena/Recupera datos
```

---

## Estructura de Carpetas

```
DockerCompose/
├── frontend/
│   ├── Dockerfile              # Imagen personalizada del frontend
│   └── index.html              # Aplicación web
├── backend/
│   ├── Dockerfile              # Imagen personalizada del backend
│   ├── package.json            # Dependencias Node.js
│   ├── server.js               # Aplicación Express
│   └── .env                    # Variables de entorno
├── database/
│   └── init.sql                # Script de inicialización
├── docker-compose.yml          # Orquestación de servicios
└── README.md                   # Este archivo
```

---

## Servicios

### 1. Frontend (hector-frontend)

**Imagen Base**: node:18-alpine  
**Puerto**: 80  
**Tecnología**: HTML5, JavaScript, http-server  

**Características**:
- Interfaz web responsiva
- Consumo de API REST con CORS
- Operaciones CRUD integradas
- Indicador de estado de conexión
- Sistema de pestañas para navegación

**Variables de Entorno**: Ninguna requerida

### 2. Backend (hector-backend)

**Imagen Base**: node:18-alpine  
**Puerto**: 5000  
**Tecnología**: Express.js, Node.js 18  

**Características**:
- API REST completa CRUD
- Endpoint especial `/molina` retorna nombre completo
- Conexión a base de datos PostgreSQL
- CORS habilitado
- Healthcheck automático
- Logging de operaciones

**Variables de Entorno**:
```
DB_HOST=hector-postgres
DB_PORT=5432
DB_NAME=hector_db
DB_USER=hector_user
DB_PASSWORD=hector_password
PORT=5000
```

### 3. Base de Datos (hector-postgres)

**Imagen Base**: postgres:15-alpine  
**Puerto**: 5432  
**Tecnología**: PostgreSQL 15  

**Características**:
 
 - Base de datos nombre: `hector_db`
 - Usuario: `hector_user`
 - Contraseña: `hector_password`
 - Tabla `datos` con campos: id, nombre, email, created_at
 - Script de inicialización automática
 - Volumen persistente: `hector_db_data`

---

## Instalación y Ejecución

### Paso 1: Clonar o Descargar Repositorio

```bash
# Si tienes el repositorio en GitHub
git clone https://github.com/Hcato/Docker-compose.git
cd Docker-compose

# O si es local, simplemente navega a la carpeta
cd DockerCompose
```

### Paso 2: Construir las Imágenes

```bash
# Construir todas las imágenes (frontend y backend)
docker compose build

# O con verbose para ver detalles
docker compose build --verbose
```

### Paso 3: Levantar los Servicios

```bash
# Levantar todos los servicios en modo background
docker compose up -d

# O sin modo background para ver logs en tiempo real
docker compose up

# O con logs
docker compose up -d && docker compose logs -f
```

### Paso 4: Verificar Estado

```bash
# Ver estado de los contenedores
docker compose ps

# Ver logs de un servicio específico
docker compose logs hector-frontend
docker compose logs hector-backend
docker compose logs hector-postgres

# Ver logs de todos los servicios
docker compose logs -f
```

### Paso 5: Acceder a la Aplicación

Abre tu navegador web y ve a:

```
http://localhost
```

---

## Pruebas

### Prueba 1: Verificar Conectividad de Servicios

```bash
# Verificar que todos los contenedores están ejecutándose
docker compose ps

# Debe mostrar 3 servicios con estado "Up"
```

### Prueba 2: Probar Endpoint de Información

```bash
# Obtener nombre completo
curl http://localhost:5000/molina

# Resultado esperado:
# {"nombre_completo":"Héctor Alonso Molina Jiménez","apellido":"Molina Jiménez",...}
```

### Prueba 3: Health Check

```bash
# Verificar salud de la API
curl http://localhost:5000/health

# Resultado esperado:
# {"status":"ok","message":"API de Cato funcionando correctamente"}
```

### Prueba 4: Operaciones CRUD

```bash
# Crear un nuevo registro
curl -X POST http://localhost:5000/datos \
  -H "Content-Type: application/json" \
  -d '{"nombre":"Test User","email":"test@example.com"}'

# Obtener todos los registros
curl http://localhost:5000/datos

# Obtener un registro específico (ID 1)
curl http://localhost:5000/datos/1

# Actualizar un registro
curl -X PUT http://localhost:5000/datos/1 \
  -H "Content-Type: application/json" \
  -d '{"nombre":"Updated Name","email":"updated@example.com"}'

# Eliminar un registro
curl -X DELETE http://localhost:5000/datos/1
```

### Prueba 5: Desde el Frontend

1. Abre http://localhost en el navegador
2. Ve a la pestaña "ℹ️ Información"
3. Haz clic en "🔍 Consultar /molina"
4. Ve a la pestaña "📊 Datos"
5. Agrega un nuevo registro
6. Verifica que aparece en la lista
7. Carga nuevamente para confirmar persistencia

### Prueba 6: Persistencia de Datos

```bash
# 1. Agregar datos desde la API o Frontend

# 2. Detener los contenedores
docker compose stop

# 3. Esperar 5 segundos
sleep 5

# 4. Reiniciar los contenedores
docker compose up -d

# 5. Verificar que los datos persisten
curl http://localhost:5000/datos

# Los datos deben estar presente aún
```

---

## Persistencia de Datos

### Volúmenes Utilizados

| Nombre | Servicio | Ruta Interna | Tipo | Persistencia |
|--------|----------|---|------|---|
| `hector_db_data` | PostgreSQL | `/var/lib/postgresql/data` | Named | Persistente |
| `hector_backend_logs` | Backend | `/app/logs` | Named | Persistente |
| `hector_frontend_logs` | Frontend | `/var/log/http-server` | Named | Persistente |

### Gestión de Volúmenes

```bash
# Listar todos los volúmenes
docker volume ls

# Inspeccionar un volumen específico
docker volume inspect hector_db_data

# Limpiar volúmenes no utilizados
docker volume prune

# Eliminar un volumen específico (CUIDADO: Borra datos)
docker volume rm hector_db_data
```

### Backup y Restauración

```bash
# Hacer backup de la base de datos
docker exec hector-postgres-db pg_dump -U hector_user -d hector_db > backup.sql

# Restaurar desde un backup
cat backup.sql | docker exec -i hector-postgres-db psql -U hector_user -d hector_db
```

---

## Endpoints de la API

### Base URL

```
http://localhost:5000
```

### Endpoints Disponibles

| Método | Endpoint | Descripción | Código de Éxito |
|--------|----------|-------------|---|
| GET | `/` | Información de la API | 200 |
| GET | `/health` | Verificar estado | 200 |
| GET | `/molina` | Obtener nombre completo | 200 |
| GET | `/datos` | Obtener todos los registros | 200 |
| GET | `/datos/:id` | Obtener registro por ID | 200 |
| POST | `/datos` | Crear nuevo registro | 201 |
| PUT | `/datos/:id` | Actualizar registro | 200 |
| DELETE | `/datos/:id` | Eliminar registro | 200 |
| GET | `/stats` | Obtener estadísticas | 200 |

### Ejemplos de Uso

#### GET /molina

```bash
curl http://localhost:5000/molina
```

**Respuesta:**
```json
{
  "nombre_completo": "Héctor Alonso Molina Jiménez",
  "apellido": "Molina Jiménez",
  "base_de_datos": "hector_db",
  "api_version": "1.0.0"
}
```

#### POST /datos

```bash
curl -X POST http://localhost:5000/datos \
  -H "Content-Type: application/json" \
  -d '{
    "nombre": "Carlos López",
    "email": "carlos@example.com"
  }'
```

**Respuesta:**
```json
{
  "id": 4,
  "nombre": "Carlos López",
  "email": "carlos@example.com",
  "created_at": "2024-11-16T10:30:00.000Z"
}
```

#### GET /datos

```bash
curl http://localhost:5000/datos
```

**Respuesta:**
```json
[
  {
    "id": 1,
    "nombre": "Héctor Alonso Molina Jiménez",
    "email": "hector.molina@example.com",
    "created_at": "2024-11-16T10:00:00.000Z"
  },
  {
    "id": 2,
    "nombre": "Juan García",
    "email": "juan.garcia@example.com",
    "created_at": "2024-11-16T10:05:00.000Z"
  }
]
```

---

## Comunicación entre Servicios

### Red Interna

- **Nombre de Red**: `hector_network`
- **Driver**: bridge
- **Subnet**: 172.25.0.0/16

### Nombres de Contenedores en Red

```
Frontend  → hector-frontend     (http://hector-frontend)
Backend   → hector-backend      (http://hector-backend:5000)
Database  → hector-postgres     (postgresql://hector-postgres:5432)
```

### Resolución DNS

Los contenedores se comunican por nombre dentro de la red interna:

```javascript
// Desde el Frontend (en JavaScript)
const API_URL = 'http://hector-backend:5000';

// Desde el Backend (en Node.js)
const DB_HOST = process.env.DB_HOST; // = 'hector-postgres'
```

### CORS Configuration

El backend tiene CORS habilitado para permitir peticiones desde el frontend:

```javascript
app.use(cors({
    origin: '*',
    methods: ['GET', 'POST', 'PUT', 'DELETE'],
    allowedHeaders: ['Content-Type']
}));
```

---

## Troubleshooting

### Problema: Los contenedores no se inician

**Síntoma**: `docker compose up` falla

**Solución**:
```bash
# 1. Ver logs detallados
docker compose logs

# 2. Reconstruir las imágenes
docker compose build --no-cache

# 3. Limpiar y reiniciar
docker compose down -v
docker compose up -d
```

### Problema: No puedo acceder al frontend

**Síntoma**: http://localhost devuelve error

**Solución**:
```bash
# 1. Verificar que el contenedor está corriendo
docker compose ps

# 2. Verificar logs
docker compose logs hector-frontend

# 3. Probar conexión
curl http://localhost

# 4. Verificar puerto
docker port hector-frontend-web
```

### Problema: API no responde

**Síntoma**: Errores al conectar a http://localhost:5000

**Solución**:
```bash
# 1. Verificar que el backend está sano
docker compose ps

# 2. Ver logs del backend
docker compose logs hector-backend

# 3. Verificar conectividad de la BD
docker compose logs hector-postgres

# 4. Reiniciar backend
docker compose restart hector-backend
```

### Problema: Base de datos vacía

**Síntoma**: No hay datos iniciales

**Solución**:
```bash
# 1. Conectarse a PostgreSQL
docker exec -it hector-postgres-db psql -U hector_user -d hector_db

# 2. Ver tablas
\dt

# 3. Ver datos
SELECT * FROM datos;

# 4. Si está vacía, ejecutar script manualmente
docker compose exec hector-postgres-db psql -U hector_user -d hector_db < database/init.sql
```

### Problema: Puertos en uso

**Síntoma**: "bind: address already in use"

**Solución**:
```bash
# Encontrar procesos usando los puertos
# Puerto 80
netstat -ano | findstr :80

# Puerto 5000
netstat -ano | findstr :5000

# Puerto 5432
netstat -ano | findstr :5432

# Matar procesos (si es necesario)
taskkill /PID [PID] /F

# O cambiar puertos en docker-compose.yml
```

---

## Monitoreo

### Ver el estado de los servicios

```bash



# Estado de todos los contenedores
docker compose ps

# Estadísticas en tiempo real
docker stats

# Logs de todos los servicios
docker compose logs -f

# Logs de un servicio específico
docker compose logs -f hector-backend
```

### Healthcheck

```bash
# Probar healthcheck del backend
curl http://localhost:5000/health

# Probar healthcheck del frontend
curl http://localhost:80

# Probar healthcheck de la BD
docker exec hector-postgres-db pg_isready -U hector_user -d hector_db
```

---

## Limpiar y Detener

### Detener los Servicios

```bash
# Detener sin eliminar
docker compose stop

# Detener y eliminar contenedores
docker compose down

# Detener, eliminar contenedores y volúmenes (CUIDADO)
docker compose down -v

# Detener, eliminar todo incluyendo imágenes
docker compose down -v --rmi all
```

---

## Conceptos Aprendidos

### 1. Contenedores Docker
- Creación de Dockerfiles personalizados
- Imágenes base (node:18-alpine, postgres:15-alpine)
- Layers y caché de construcción

### 2. Docker Compose
- Orquestación de múltiples servicios
- Dependencias entre servicios (`depends_on`)
- Redes internas y comunicación

### 3. Volúmenes y Persistencia
- Volúmenes nombrados vs anónimos
- Montaje de directorios
- Backup y restauración

### 4. Redes Docker
- Bridge networks
- DNS interno
- Exposición de puertos

### 5. Variables de Entorno
- Configuración mediante `.env`
- Seguridad de credenciales
- Portabilidad de aplicaciones

### 6. Healthchecks
- Verificación de estado automática
- Reintentos y timeouts
- Condiciones de dependencia

---

## Conclusiones

Esta arquitectura demuestra:

✅ **Microservicios escalables**: Cada servicio independiente y escalable  
✅ **Aislamiento**: Contenedores aislados pero intercomunicados  
✅ **Persistencia**: Datos durables mediante volúmenes  
✅ **Orquestación**: Docker Compose simplifica la gestión  
✅ **Desarrollo producción-like**: Ambiente similar a producción  
✅ **CI/CD Ready**: Fácil de integrar en pipelines  

---

## Repositorio GitHub

### Clonar Repositorio

```bash
git clone https://github.com/Hcato/Docker-compose.git
cd Docker-compose
```

### URL del Repositorio

```
https://github.com/Hcato/Docker-compose
```

**Nota**: Asegúrate de reemplazar `Hcato` con tu usuario de GitHub si es diferente.

---

## Licencia

Este proyecto es parte de la actividad individual de Sistemas Operativos.

---

## 👤 Autor

**Nombre**: Héctor Alonso Molina Jiménez  
**Materia**: Sistemas Operativos  
**Semestre**: 7mo C
**Fecha**: Noviembre 2024

---

## Contribuciones

Para contribuir o reportar problemas, por favor:

1. Fork el repositorio
2. Crea una rama (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request PORFAVOR

---

## Inicio Rápido (5 minutos)

Si ya tienes Docker instalado, inicia la arquitectura completa con:

```bash
# 1. Clonar o descargar el proyecto
git clone https://github.com/Hcato/Docker-compose.git
cd Docker-compose

# 2. Levantar servicios
docker compose up -d

# 3. Esperar 15 segundos (tiempo de arranque)
docker compose ps

# 4. Abrir en navegador
# Frontend: http://localhost
# Backend: http://localhost:5000
```

### Puertos de Servicios

| Servicio | Puerto | URL |
|----------|--------|-----|
| Frontend | 80 | http://localhost |
| Backend API | 5000 | http://localhost:5000 |
| PostgreSQL | 5432 | (interno) |

### Comandos Rápidos

```bash
# Ver logs en tiempo real
docker compose logs -f

# Ver estado de contenedores
docker compose ps

# Detener servicios
docker compose down

# Reiniciar
docker compose restart

# Ver recursos utilizados
docker stats
```

---

## Soporte

Para problemas o preguntas:

1. Revisa la sección [Troubleshooting](#troubleshooting)
2. Consulta los logs: `docker compose logs -f`
3. Crea un issue en el repositorio GitHub

---

## GOD Despliegue en AWS EC2

### Problemas y Soluciones Encontrados

Durante el despliegue en AWS EC2, encontre y resolvi los siguientes problemas:

#### Problema 1: Permisos de Docker (Permission Denied)

**Error**: `permission denied while trying to connect to the Docker daemon socket`

**Causa**: El usuario `ubuntu` no tiene permisos para acceder al socket de Docker.

**Solución**:
```bash
# Agregar usuario al grupo docker
sudo usermod -aG docker ubuntu

# Aplicar cambios sin cerrar sesión
newgrp docker

# Verificar que funciona
docker ps
```

#### Problema 2: Backend API con Healthcheck Fallando

**Error**: `wget: can't connect to remote host: Connection refused` en healthchecks

**Causa**: 
- `localhost` puede resolver a IPv6 (`::1`) en algunos entornos, pero el servidor escucha en IPv4.
- La imagen Alpine no tiene `wget` instalado siempre.

**Solución**: Cambiar healthcheck a usar Node.js y `127.0.0.1` (IPv4 forzado):

```yaml
healthcheck:
  test: ["CMD", "node", "-e", "require('http').get('http://127.0.0.1:5000/health', (r)=>{if(r.statusCode!==200) process.exit(1)})"]
  interval: 10s
  timeout: 5s
  retries: 5
  start_period: 30s
```

#### Problema 3: Frontend en Puerto 80 (Privilegiado)

**Error**: `http-server` no puede escuchar en puerto 80 sin permisos de root.

**Causa**: Puerto 80 es privilegiado en Linux.

**Solución**: 
1. Cambiar `http-server` a puerto 8080 (no-privilegiado) en `frontend/Dockerfile`:
```dockerfile
EXPOSE 8080
CMD ["http-server", "-p", "8080", "--gzip", "-c-1"]
```

2. Mapear puerto 80 → 8080 en `docker-compose.yml`:
```yaml
ports:
  - "80:8080"
```

### Pasos Completos para Desplegar en EC2

#### 1) Crear instancia EC2
- **Imagen**: Ubuntu Server 24.04 LTS (Free Tier)
- **Tipo**: t2.micro
- **Storage**: 30GB
- **Security Group**: Abre puertos 22 (SSH), 80, 5000, 5432

#### 2) Conectar por SSH y configurar Docker
```bash
ssh -i tu-key.pem ubuntu@tu-ip-ec2

# Actualizar sistema
sudo apt update && sudo apt upgrade -y

# Instalar Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Instalar Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Agregar usuario al grupo docker
sudo usermod -aG docker ubuntu
newgrp docker

# Verificar
docker --version
docker compose version
```

#### 3) Clonar repositorio
```bash
cd ~
git clone https://github.com/Hcato/Docker-compose.git
cd Docker-compose
```

#### 4) Levantar servicios con la configuración correcta
```bash
# Reconstruir (asegura la última versión)
docker compose build --no-cache

# Iniciar
docker compose up -d

# Verificar estado
docker compose ps

# Ver logs
docker compose logs -f
```

#### 5) Acceder desde navegador
- **Frontend**: `http://tu-ip-ec2`
- **Backend API**: `http://tu-ip-ec2:5000/molina`
- **Health Check**: `http://tu-ip-ec2:5000/health`

#### 6) Pruebas desde línea de comandos en EC2
```bash
# Frontend
curl -sS http://127.0.0.1 | head -20

# Backend
curl -sS http://127.0.0.1:5000/health
curl -sS http://127.0.0.1:5000/molina

# CRUD example
curl -X POST http://127.0.0.1:5000/datos \
  -H "Content-Type: application/json" \
  -d '{"nombre":"Prueba EC2","email":"test@ec2.com"}'
```

### Comandos Útiles en EC2

```bash
# Ver logs en tiempo real
docker compose logs -f hector-backend
docker compose logs -f hector-postgres
docker compose logs -f hector-frontend

# Reinicar un servicio específico
docker compose restart hector-backend

# Ver estado de contenedores
docker compose ps
docker inspect hector-backend-api --format='{{json .State.Health}}'

# Entrar en un contenedor
docker exec -it hector-backend-api sh
docker exec -it hector-postgres-db psql -U hector_user -d hector_db

# Limpiar y reiniciar todo
docker compose down
docker compose build --no-cache
docker compose up -d
```

### Variables de Entorno en EC2

Si necesitas cambiar la configuración, edita las variables en `docker-compose.yml`:

```yaml
environment:
  DB_HOST: hector-postgres
  DB_PORT: 5432
  DB_NAME: hector_db
  DB_USER: hector_user
  DB_PASSWORD: hector_password  # ⚠️ Cambiar en producción
  PORT: 5000
  NODE_ENV: production
```

**Nota de Seguridad**: En producción, usa variables de entorno reales y no las guardes en el repositorio. Usa `.env` con valores seguros.

---

**Última actualización**: Noviembre 16, 2024

---
