# 🎯 GUÍA RÁPIDA - Microservicios Docker Compose

## Inicio Rápido (5 minutos)

### 1️⃣ Iniciar la arquitectura

```bash
cd DockerCompose
docker compose up -d
```

### 2️⃣ Esperar 15 segundos (tiempo de arranque)

```bash
# Ver estado
docker compose ps
```

### 3️⃣ Abrir en navegador

```
http://localhost
```

---

## 📊 Puertos

| Servicio | Puerto | URL |
|----------|--------|-----|
| Frontend | 80 | http://localhost |
| Backend | 5000 | http://localhost:5000 |
| Database | 5432 | localhost:5432 |

---

## 🔧 Comandos Esenciales

### Ver logs

```bash
docker compose logs -f                    # Todos
docker compose logs -f alon-backend      # Backend
docker compose logs -f alon-postgres     # BD
docker compose logs -f alon-frontend     # Frontend
```

### Detener

```bash
docker compose down           # Detener (sin borrar datos)
docker compose down -v        # Detener + borrar volúmenes (⚠️ BORRA DATOS)
```

### Reiniciar

```bash
docker compose restart
```

### Estado

```bash
docker compose ps             # Ver contenedores
docker stats                  # Ver recursos
```

---

## 📝 API Endpoints

### Base URL: `http://localhost:5000`

| Método | Endpoint | Función |
|--------|----------|---------|
| GET | `/` | Info general |
| GET | `/health` | Estado API |
| GET | `/hernandez` | Nombre completo |
| GET | `/datos` | Listar todos |
| POST | `/datos` | Crear |
| PUT | `/datos/:id` | Actualizar |
| DELETE | `/datos/:id` | Eliminar |

### Ejemplo: Agregar datos

```bash
curl -X POST http://localhost:5000/datos \
  -H "Content-Type: application/json" \
  -d '{"nombre":"Tu Nombre","email":"tu@email.com"}'
```

---

## 🧪 Test Rápidos

### ✅ Frontend

```bash
curl http://localhost
# Debe retornar HTML
```

### ✅ Backend

```bash
curl http://localhost:5000/health
# {"status":"ok",...}
```

### ✅ Database

```bash
docker exec alon-postgres-db pg_isready -U alon_user
# accepting connections
```

---

## 🐛 Problemas Comunes

### Contenedores no arrancan

```bash
# Ver logs
docker compose logs

# Limpiar y reintentar
docker compose down -v
docker compose build --no-cache
docker compose up -d
```

### Puerto ya en uso

```bash
# Windows
netstat -ano | findstr :80
netstat -ano | findstr :5000
netstat -ano | findstr :5432

# Matar proceso
taskkill /PID [PID] /F
```

### API no responde

```bash
# Verificar estado del backend
docker compose ps alon-backend

# Ver logs
docker compose logs alon-backend

# Reiniciar
docker compose restart alon-backend
```

---

## 💾 Persistencia

### Verificar datos persisten

```bash
# 1. Agregar dato
curl -X POST http://localhost:5000/datos \
  -H "Content-Type: application/json" \
  -d '{"nombre":"Test","email":"test@test.com"}'

# 2. Detener
docker compose stop

# 3. Reiniciar
docker compose up -d

# 4. Verificar datos
curl http://localhost:5000/datos
# El registro debe seguir ahí
```

---

## 📊 Arquitectura Simple

```
┌─────────────────────────┐
│   Tu Navegador          │
│   http://localhost:80   │
└────────────┬────────────┘
             │
┌────────────▼────────────┐
│   FRONTEND              │
│   HTML + JavaScript     │
└────────────┬────────────┘
             │
┌────────────▼────────────┐
│   BACKEND API           │
│   Express.js            │
│   :5000                 │
└────────────┬────────────┘
             │
┌────────────▼────────────┐
│   PostgreSQL            │
│   Base de Datos         │
│   :5432                 │
└─────────────────────────┘
```

---

## 👤 Info del Proyecto

- **Autor**: Alón Hernández
- **BD**: alon_db
- **Usuario BD**: alon_user
- **Contraseña BD**: alon_password
- **Endpoint especial**: /hernandez

---

## 📚 Documentación Completa

Ver `README.md` para documentación detallada.

---

## 🎓 Conceptos Clave

✅ **Contenedores**: Aislamiento de aplicaciones  
✅ **Redes**: Comunicación entre servicios  
✅ **Volúmenes**: Persistencia de datos  
✅ **Orquestación**: Docker Compose gestiona todo  

---

**¡Listo! Ya tienes microservicios funcionando 🚀**
