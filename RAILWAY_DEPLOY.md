# Deploy en Railway — Guía paso a paso

## Pre-requisitos
- Cuenta en https://railway.app (gratis)
- Git instalado
- El proyecto clip-engine descomprimido

---

## Paso 1 — Subir a GitHub

```bash
cd clip-engine
git init
git add .
git commit -m "initial commit"
```

Ir a https://github.com/new → crear repo → luego:

```bash
git remote add origin https://github.com/TU_USUARIO/clip-engine.git
git branch -M main
git push -u origin main
```

---

## Paso 2 — Crear proyecto en Railway

1. Ir a https://railway.app/new
2. Elegir **"Deploy from GitHub repo"**
3. Conectar tu cuenta de GitHub
4. Seleccionar el repo `clip-engine`

---

## Paso 3 — Agregar PostgreSQL

En el dashboard del proyecto Railway:
1. Click **"+ New"** → **"Database"** → **"Add PostgreSQL"**
2. Railway crea la DB automáticamente y expone `DATABASE_URL`

---

## Paso 4 — Configurar servicio Backend

Railway va a detectar el repo. Necesitás crear **3 servicios** desde el mismo repo:

### Servicio 1: Backend API
- **Root Directory**: `backend`
- **Dockerfile**: `Dockerfile`
- **Variables de entorno** (en el panel Variables):

```
DATABASE_URL        → (copiar de PostgreSQL service → DATABASE_URL)
STORAGE_PATH        → /tmp/storage
SOURCE_ASSETS_PATH  → /tmp/storage/source_assets
GENERATED_OUTPUTS_PATH → /tmp/storage/generated_outputs
FFMPEG_PATH         → ffmpeg
FFPROBE_PATH        → ffprobe
PORT                → 8000
```

### Servicio 2: Worker
- **Root Directory**: `backend`
- **Dockerfile**: `Dockerfile.worker`
- **Variables de entorno**: las mismas que el backend (sin PORT)

```
DATABASE_URL        → (mismo que backend)
STORAGE_PATH        → /tmp/storage
SOURCE_ASSETS_PATH  → /tmp/storage/source_assets
GENERATED_OUTPUTS_PATH → /tmp/storage/generated_outputs
```

### Servicio 3: Frontend
- **Root Directory**: `frontend`
- **Dockerfile**: `Dockerfile`
- **Variables de entorno**:

```
NEXT_PUBLIC_API_URL → https://TU-BACKEND.up.railway.app
```
(Copiás la URL pública que Railway genera para el backend)

---

## Paso 5 — Generar dominios públicos

Para cada servicio:
1. Click en el servicio → **"Settings"** → **"Networking"**
2. Click **"Generate Domain"**

Railway te da URLs como:
- Backend: `https://clip-engine-backend-xxxx.up.railway.app`
- Frontend: `https://clip-engine-frontend-xxxx.up.railway.app`

---

## Paso 6 — Actualizar NEXT_PUBLIC_API_URL

Una vez que tengas la URL del backend:
1. Ir al servicio Frontend → Variables
2. Actualizar `NEXT_PUBLIC_API_URL` con la URL real del backend
3. Railway hace redeploy automático

---

## Verificar deploy

```bash
# Health check del backend
curl https://TU-BACKEND.up.railway.app/health

# Docs de la API
# Abrir en browser: https://TU-BACKEND.up.railway.app/docs
```

---

## Notas importantes

### Storage en Railway
Railway no tiene volúmenes persistentes en el plan gratuito.
Los archivos se guardan en `/tmp/storage` que se borra en cada redeploy.

**Para storage persistente** (archivos que sobreviven redeploys):
- Agregar **Railway Volume** (plan Pro) o
- Integrar **Cloudflare R2** / **AWS S3** (gratis hasta 10GB)

### Plan gratuito Railway
- 500 horas/mes de ejecución
- 1GB RAM por servicio
- Suficiente para testing y demos

### FFmpeg en Railway
El Dockerfile instala FFmpeg desde apt. Railway buildea la imagen
con FFmpeg incluido — funciona sin configuración extra.

---

## Alternativa: Deploy directo con Railway CLI

```bash
# Instalar CLI
npm install -g @railway/cli

# Login
railway login

# Crear proyecto
railway init

# Deploy backend
cd backend
railway up --service backend

# Deploy worker
railway up --service worker

# Deploy frontend
cd ../frontend
railway up --service frontend
```
