# ✂️ Clip Engine

Sistema completo de clipping automático de contenido para TikTok / Reels / Shorts.

## Stack

| Capa | Tecnología |
|------|-----------|
| Backend API | FastAPI + SQLAlchemy |
| Video Processing | FFmpeg (real, no mock) |
| Database | SQLite (dev) / PostgreSQL (prod) |
| Worker | Python loop continuo con for_update |
| Frontend | Next.js 14 App Router + Tailwind |
| Deploy | Docker Compose |

## Inicio rápido

```bash
git clone <repo>
cd clip-engine

# Dev (SQLite)
docker-compose up --build

# Producción (Postgres)
POSTGRES_PASSWORD=mysecret docker-compose -f docker-compose.prod.yml up --build
```

- **Frontend**: http://localhost:3000
- **API Docs**: http://localhost:8000/docs
- **Health**: http://localhost:8000/health

## Flujo completo

### 1. Agregar creator
```
POST /api/creators/
{ "name": "John", "platform": "tiktok", "handle": "johndoe" }
```

### 2. Aprobar creator
```
POST /api/creators/{id}/approve
```

### 3. Subir video fuente
```
POST /api/videos/upload   (multipart: file + creator_id + title)
```

### 4. Autorizar video
```
POST /api/videos/{id}/authorize
```

### 5. Crear job de clipping
```
POST /api/jobs/
{
  "video_id": "...",
  "clip_duration": 30,
  "max_clips": 5,
  "target_resolution": "1080x1920"
}
```

### 6. Ver clips generados
```
GET /api/clips/?job_id={id}
```

## Output por clip

```
storage/generated_outputs/job_{id}/clip_000/
├── clip_000.mp4          # Clip re-encoded H264+AAC
├── subtitles_000.srt     # Subtítulos con timing real
├── caption_000.txt       # Caption con hooks + hashtags
├── metadata_000.json     # Metadata completa
└── thumb_000.jpg         # Thumbnail extraído
```

## Pipeline FFmpeg

1. `ffprobe` → extrae duración, resolución, fps, codec
2. Calcula segmentos de corte distribuidos uniformemente
3. `ffmpeg -ss {start} -i input -t {dur} -c:v libx264 -preset fast -crf 23 -c:a aac -vf scale+pad` → clip.mp4
4. `ffmpeg -ss 1 -vframes 1` → thumbnail
5. Genera SRT con timing real (Whisper si disponible, estructurado si no)
6. Caption.txt con hooks, CTAs y hashtags por posición del clip
7. metadata.json con toda la info del clip

## Variables de entorno

| Variable | Default | Descripción |
|----------|---------|-------------|
| DATABASE_URL | sqlite:///... | URL de base de datos |
| SOURCE_ASSETS_PATH | ../storage/source_assets | Directorio de videos fuente |
| GENERATED_OUTPUTS_PATH | ../storage/generated_outputs | Directorio de outputs |
| FFMPEG_PATH | ffmpeg | Path a binario FFmpeg |
| MAX_CLIP_DURATION | 60 | Duración máxima de clip (seg) |
| WORKER_POLL_INTERVAL | 5 | Intervalo de polling del worker |

## Deploy en Railway

1. Crear proyecto Railway
2. Agregar PostgreSQL plugin
3. Deploy backend con `DATABASE_URL` del plugin
4. El `Procfile` o `railway.json` apunta a `uvicorn main:app`

## Con Whisper (subtítulos reales)

```bash
# En requirements.txt agregar:
openai-whisper==20231117
torch==2.1.0

# El pipeline detecta automáticamente si está disponible
```
