# ✅ Task Manager — Full Stack Docker App

A production-ready Task Manager built with Docker, featuring load balancing, SSL, caching, and a REST API.

## 🏗️ Architecture

```
Internet
    ↓
  Nginx (Port 80/443)        ← Reverse Proxy + SSL + Load Balancer
    ↓           ↓
 Flask1       Flask2         ← REST API (Load Balanced)
    ↓           ↓
PostgreSQL    Redis           ← Database + Cache
```

## 🛠️ Tech Stack

| Service    | Technology         |
|------------|--------------------|
| Proxy      | Nginx Alpine       |
| Backend    | Flask + Gunicorn   |
| Database   | PostgreSQL 16      |
| Cache      | Redis 7            |
| Container  | Docker Compose     |

## 📁 Project Structure

```
task-manager/
├── Dockerfile              # Multi-stage build
├── docker-compose.yml      # 5 services
├── .dockerignore
├── .gitignore
├── flask_app.py            # REST API
├── init.sql                # DB schema + seed data
├── requirements.txt
├── .env                    # Secrets (NOT pushed to GitHub)
├── conf/
│   └── nginx.conf          # Reverse proxy + load balancer + SSL
├── ssl/
│   └── generate_ssl.sh     # Self-signed certificate generator
└── static/
    └── style.css
```

## 🚀 Getting Started

### Prerequisites
- Docker
- Docker Compose

### 1. Clone the repository
```bash
git clone https://github.com/YOUR_USERNAME/task-manager.git
cd task-manager
```

### 2. Create your `.env` file
```bash
cp .env.example .env
```
Edit `.env` and fill in your values:
```env
POSTGRES_DB=taskmanager
POSTGRES_USER=taskuser
POSTGRES_PASSWORD=your_password_here
SECRET_KEY=your_secret_key_here
```

### 3. Generate SSL certificate
```bash
cd ssl && bash generate_ssl.sh && cd ..
```

### 4. Build and start all services
```bash
docker compose up -d --build
```

### 5. Verify all services are healthy
```bash
docker compose ps
```
All 5 services should show `healthy`.

### 6. Open in browser
```
https://localhost
```
> Click **Advanced → Proceed to localhost** to bypass the self-signed certificate warning.

---

## 📡 API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/` | Main UI |
| GET | `/api/health` | Health check (DB + Redis status) |
| GET | `/api/tasks` | Get all tasks |
| POST | `/api/tasks` | Add a new task |
| PATCH | `/api/tasks/<id>/done` | Mark task as done |

### Examples

```bash
# Health check
curl -k https://localhost/api/health

# Get all tasks
curl -k https://localhost/api/tasks

# Add a task
curl -k -X POST https://localhost/api/tasks \
  -H "Content-Type: application/json" \
  -d '{"title":"My Task","priority":"high"}'

# Mark task as done
curl -k -X PATCH https://localhost/api/tasks/1/done
```

---

## 🔧 Useful Commands

```bash
# View logs
docker compose logs -f
docker compose logs flask1

# Restart all services
docker compose down && docker compose up -d

# Full reset (clears database)
docker compose down -v && docker compose up -d --build

# Check database
docker exec -it files-postgres-1 psql -U taskuser -d taskmanager -c '\dt'

# Check Redis cache
docker exec -it files-redis-1 redis-cli keys '*'
```

---

## 🔒 Security Notes

- `.env` is **never** pushed to GitHub — listed in `.gitignore`
- SSL certificates are **never** pushed to GitHub — listed in `.gitignore`
- App runs as **non-root** user inside the container
- Rate limiting: **30 requests/minute** per IP on API endpoints
- Only **TLS 1.2 and 1.3** are allowed

---

## 🐛 Troubleshooting

| Problem | Fix |
|---------|-----|
| Port 80/443 already in use | `sudo systemctl stop nginx` |
| `host not found in upstream flask1` | `docker compose down && docker compose up -d` |
| 502 Bad Gateway | `docker compose logs flask1` |
| SSL certificate missing | Run `cd ssl && bash generate_ssl.sh` |
| DB table not found | `docker compose down -v && docker compose up -d --build` |
| Services not healthy | `docker compose logs` |
