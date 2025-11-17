# 📦 Guía para Subir a GitHub

## Alón Hernández - Microservicios Docker Compose

---

## 1️⃣ Crear Repositorio en GitHub

### En GitHub.com

1. Ve a [github.com/new](https://github.com/new)
2. **Nombre del repositorio**: `DockerCompose`
3. **Descripción**: "Arquitectura de Microservicios con Docker Compose - Sistemas Operativos"
4. Selecciona **Public** (para que el profesor pueda ver)
5. ✅ Habilita "Add a README file" (opcional, lo reemplazaremos)
6. Clic en "Create repository"

---

## 2️⃣ Clonar o Inicializar Git Localmente

### Opción A: Ya tienes git en tu carpeta

```bash
cd c:\Users\alonh\OneDrive\Desktop\production\Study\7mo\SistemasOperativos\DockerCompose

# Verificar si ya hay .git
dir -la | findstr .git

# Si no existe, inicializar
git init
```

### Opción B: Clonar del repositorio vacío

```bash
# Si ya existe carpeta local con código
cd ..
mv DockerCompose DockerCompose-backup

# Clonar vacío
git clone https://github.com/TU_USUARIO/DockerCompose.git
cd DockerCompose

# Copiar archivos del backup
cp -r ../DockerCompose-backup/* .
```

---

## 3️⃣ Configurar Git

```bash
# Usuario
git config user.name "Alón Hernández"
git config user.email "alonh@example.com"

# Opcional: Configurar globalmente
git config --global user.name "Alón Hernández"
git config --global user.email "alonh@example.com"
```

---

## 4️⃣ Agregar Archivos

```bash
# Ver archivos no tracked
git status

# Agregar todos los archivos
git add .

# Verificar que se agregaron
git status
```

---

## 5️⃣ Hacer Commit

```bash
git commit -m "feat: Arquitectura completa de microservicios Docker Compose

- Frontend: HTML/JS con http-server
- Backend: Express.js con API REST
- Database: PostgreSQL con persistencia
- Orquestación: docker-compose.yml
- Documentación completa: README, QUICKSTART, ARQUITECTURA
- Scripts: start.sh, test.sh, test-persistence.sh
- Endpoint especial: /hernandez retorna nombre completo
- CRUD completo: GET, POST, PUT, DELETE
- Volúmenes nombrados: persistencia garantizada
- Red interna: comunicación segura entre servicios"
```

---

## 6️⃣ Agregar Remote

```bash
# Ver remotes existentes
git remote -v

# Si no hay remote, agregarlo
git remote add origin https://github.com/TU_USUARIO/DockerCompose.git

# Verificar
git remote -v
```

---

## 7️⃣ Hacer Push

```bash
# Primera vez (puede pedir credenciales)
git branch -M main
git push -u origin main

# Siguientes veces
git push
```

### Si pide credenciales

Opciones:

**A) Token de Personal Access**
1. GitHub → Settings → Developer settings → Personal access tokens → Tokens (classic)
2. Generar nuevo token con permisos `repo`
3. Usar token como contraseña cuando pide

**B) SSH Key** (recomendado)
1. `ssh-keygen -t rsa -b 4096`
2. Agregar `~/.ssh/id_rsa.pub` en GitHub Settings → SSH keys
3. Cambiar URL: `git remote set-url origin git@github.com:TU_USUARIO/DockerCompose.git`

**C) Credential Manager** (Windows)
1. Ya debería estar configurado
2. Ingresa tus credenciales cuando pide

---

## 8️⃣ Verificar en GitHub

1. Ve a `https://github.com/TU_USUARIO/DockerCompose`
2. Verifica que todos los archivos estén
3. README.md debería mostrarse en la página

---

## 📁 Estructura de Carpetas en GitHub

```
DockerCompose/
├── frontend/
│   ├── Dockerfile
│   └── index.html
├── backend/
│   ├── Dockerfile
│   ├── package.json
│   ├── server.js
│   └── .env
├── database/
│   └── init.sql
├── docker-compose.yml
├── README.md              ← Documentación principal
├── QUICKSTART.md          ← Inicio rápido
├── ARQUITECTURA.md        ← Diagramas detallados
├── COMUNICACION.md        ← Flujo de datos
├── .gitignore
├── start.sh              ← Script arranque
├── test.sh              ← Script tests
├── test-persistence.sh  ← Script persistencia
└── GITHUB.md            ← Este archivo
```

---

## 📝 Contenido README en GitHub

El `README.md` mostrará:

- ✅ Título y descripción
- ✅ Tabla de contenidos
- ✅ Objetivo general
- ✅ Requisitos del sistema
- ✅ Arquitectura con diagramas
- ✅ Estructura de carpetas
- ✅ Servicios
- ✅ Instalación y ejecución
- ✅ Pruebas
- ✅ Endpoints API
- ✅ Troubleshooting
- ✅ Conclusiones

---

## 🔗 Compartir con Profesor

### URL del Repositorio

```
https://github.com/TU_USUARIO/DockerCompose
```

Reemplaza `TU_USUARIO` con tu usuario de GitHub.

### En el Reporte

Incluye:

```
📌 REPOSITORIO GITHUB
URL: https://github.com/[TU_USUARIO]/DockerCompose

📌 INSTRUCCIONES DE CLONACIÓN
git clone https://github.com/[TU_USUARIO]/DockerCompose.git
cd DockerCompose

📌 PARA EJECUTAR
docker compose up -d

📌 ACCESO
http://localhost

📌 AUTOR
Alón Hernández
```

---

## 🔄 Actualizar Cambios Futuros

```bash
# 1. Hacer cambios a archivos

# 2. Ver qué cambió
git status

# 3. Agregar cambios
git add .

# 4. Commit
git commit -m "Descripción de cambios"

# 5. Push
git push
```

---

## 🏷️ Crear Tags de Versiones

```bash
# Crear tag
git tag -a v1.0 -m "Primera versión completada"

# Push del tag
git push origin v1.0

# Ver todos los tags
git tag -l
```

---

## 📊 Archivo .gitignore

El `.gitignore` ya está configurado para excluir:

```
node_modules/        # Dependencias (se instalan con npm install)
.env.local          # Variables locales
dist/               # Archivos compilados
logs/               # Archivos de log
.DS_Store           # Archivos del sistema
.idea/              # IDE settings
*.log               # Archivos de log
```

---

## ✅ Checklist Final

- [ ] Repositorio creado en GitHub
- [ ] Git inicializado localmente
- [ ] Usuario y email configurados
- [ ] Todos los archivos agregados
- [ ] Commit realizado
- [ ] Remote agregado
- [ ] Push exitoso
- [ ] Verificado en GitHub web
- [ ] README visible
- [ ] URL lista para compartir

---

## 🆘 Problemas Comunes

### Error: "fatal: Not a git repository"

```bash
git init
git add .
git commit -m "Initial commit"
```

### Error: "Permission denied" o falla de autenticación

```bash
# Opción 1: Token PAT
# Usa token en lugar de contraseña

# Opción 2: SSH
ssh-keygen -t rsa -b 4096
# Agregar key en GitHub Settings

# Opción 3: Credential Manager (Windows)
# Reinicia terminal y volverá a pedir
```

### Error: "Your branch is ahead of 'origin/main'"

```bash
git push origin main
```

### Cambios no aparecen en GitHub

```bash
git status  # Verificar qué falta

git add .   # Agregar cambios

git commit -m "Mensaje"

git push    # Hacer push
```

---

## 📱 Comandos Útiles

```bash
# Ver historial de commits
git log --oneline

# Ver diferencias
git diff

# Ver estado
git status

# Deshacer cambio (archivo)
git checkout -- archivo.txt

# Deshacer último commit (mantiene cambios)
git reset --soft HEAD~1

# Ver remote
git remote -v

# Cambiar URL remote
git remote set-url origin [nueva-url]

# Ver branches
git branch -a

# Ver commits del remote
git log origin/main
```

---

## 🎯 Formato de Respuesta

Para el reporte, incluye:

```markdown
# Actividad Individual - Microservicios Docker Compose

## Autor
Alón Hernández

## Repositorio GitHub
[URL del repositorio]

## Cómo ejecutar
1. git clone [URL]
2. cd DockerCompose
3. docker compose up -d
4. Abrir http://localhost

## Servicios
- Frontend: http://localhost
- Backend: http://localhost:5000
- Database: localhost:5432

## Documentación
- README.md: Documentación completa
- QUICKSTART.md: Guía rápida
- ARQUITECTURA.md: Diagramas detallados
- COMUNICACION.md: Flujo de datos

## Pruebas
✅ Frontend carga correctamente
✅ API responde en /hernandez
✅ CRUD funciona completamente
✅ Datos persisten tras reiniciar
✅ Red interna configurada
✅ Volúmenes nombrados creados
```

---

**Guía de GitHub completada**
Alón Hernández - Noviembre 2024
