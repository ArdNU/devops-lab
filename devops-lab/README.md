# 🚀 Mini DevOps Lab

> Локальная инфраструктура "как у настоящих компаний" — Docker, Nginx reverse proxy, CI/CD через GitHub Actions.

![CI/CD](https://github.com/YOUR_USERNAME/devops-lab/actions/workflows/ci-cd.yml/badge.svg)
![Docker](https://img.shields.io/badge/Docker-ready-2496ED?logo=docker&logoColor=white)
![Nginx](https://img.shields.io/badge/Nginx-reverse_proxy-009639?logo=nginx&logoColor=white)
![FastAPI](https://img.shields.io/badge/FastAPI-0.111-009688?logo=fastapi&logoColor=white)

---

## 🏗️ Архитектура

```
                        ┌─────────────────────────────────────────┐
                        │            Docker Network               │
                        │                                         │
  Browser / Client      │   ┌──────────┐      ┌──────────────┐   │
  ─────────────────►    │   │          │ /api/ │   FastAPI    │   │
     :80               ─┼──►│  Nginx   │──────►│     API      │   │
                        │   │  Reverse │       │   :8000      │   │
                        │   │  Proxy   │       └──────────────┘   │
                        │   │          │       ┌──────────────┐   │
                        │   │  :80     │  /    │  Static Web  │   │
                        │   │          │──────►│   (Nginx)    │   │
                        │   └──────────┘       │    :80       │   │
                        │                      └──────────────┘   │
                        └─────────────────────────────────────────┘
```

```mermaid
graph TD
    Client([🌐 Browser]) -->|HTTP :80| Nginx

    subgraph Docker Network
        Nginx[⚙️ Nginx\nReverse Proxy\n:80]

        Nginx -->|/api/*| API[🐍 FastAPI\n:8000]
        Nginx -->|/| Web[📄 Static Web\n:80]

        API --- DB[(📦 In-Memory\nState)]
    end

    subgraph CI/CD
        GH[GitHub Push] --> Actions[GitHub Actions]
        Actions --> Test[🧪 Run Tests]
        Test --> Build[🐳 Docker Build]
        Build --> Deploy[🚀 SSH Deploy]
        Deploy --> Docker
    end

    style Nginx fill:#009639,color:#fff
    style API fill:#009688,color:#fff
    style Web fill:#2496ED,color:#fff
    style Actions fill:#2088FF,color:#fff
```

---

## 📁 Структура проекта

```
devops-lab/
├── .github/
│   └── workflows/
│       └── ci-cd.yml          # GitHub Actions pipeline
├── nginx/
│   └── nginx.conf             # Reverse proxy config
├── services/
│   ├── api/
│   │   ├── main.py            # FastAPI приложение
│   │   ├── requirements.txt
│   │   └── Dockerfile
│   └── web/
│       ├── index.html         # Статический фронтенд
│       └── Dockerfile
├── scripts/
│   ├── deploy.sh              # Запуск инфраструктуры
│   ├── cleanup.sh             # Очистка окружения
│   └── logs.sh                # Просмотр логов
├── docker-compose.yml
└── README.md
```

---

## ⚡ Быстрый старт

### Требования
- [Docker](https://docs.docker.com/get-docker/) + Docker Compose
- Git

### Запуск за 1 команду

```bash
git clone https://github.com/YOUR_USERNAME/devops-lab.git
cd devops-lab
chmod +x scripts/*.sh
./scripts/deploy.sh
```

Или вручную:

```bash
docker compose up -d --build
```

### Доступные адреса

| URL | Что открывается |
|-----|----------------|
| `http://localhost` | Веб-интерфейс |
| `http://localhost/api/` | API root |
| `http://localhost/api/docs` | Swagger UI (автодокументация) |
| `http://localhost/health` | Health check |

---

## 🔀 Маршрутизация Nginx

| Путь | Куда проксируется | Описание |
|------|------------------|----------|
| `/api/*` | `api:8000` | FastAPI backend |
| `/health` | `api:8000/health` | Health check |
| `/` | `web:80` | Статический сайт |

Включены: **rate limiting** (10 req/s на IP), **healthcheck**, **upstream балансировка**.

---

## 🔄 CI/CD Pipeline

```
Push to main
    │
    ▼
┌─────────┐    ┌─────────────┐    ┌──────────────────┐
│  Test   │───►│    Build    │───►│     Deploy       │
│         │    │             │    │                  │
│ pytest  │    │ docker build│    │ ssh → git pull   │
│ lint    │    │ nginx -t    │    │ docker compose up│
└─────────┘    └─────────────┘    └──────────────────┘
```

Pipeline автоматически:
1. Запускает тесты при каждом push/PR
2. Собирает Docker образы
3. Валидирует Nginx конфиг
4. Деплоит на сервер через SSH (только ветка `main`)

### Настройка деплоя на сервер

Добавь в **Settings → Secrets** репозитория:

| Secret | Значение |
|--------|----------|
| `SERVER_HOST` | IP или домен сервера |
| `SERVER_USER` | Пользователь SSH |
| `SSH_PRIVATE_KEY` | Приватный SSH ключ |

---

## 🛠️ Скрипты

```bash
./scripts/deploy.sh          # Поднять всё
./scripts/cleanup.sh         # Снести всё
./scripts/logs.sh            # Все логи
./scripts/logs.sh api        # Логи конкретного сервиса
```

---

## 🐳 Docker команды

```bash
docker compose ps            # Статус контейнеров
docker compose logs -f       # Следить за логами
docker compose restart api   # Перезапустить сервис
docker compose down          # Остановить всё
docker stats                 # Мониторинг ресурсов
```

---

## 📊 Сервисы

### 🐍 API (FastAPI)
- **Port**: 8000 (внутренний)
- **Framework**: FastAPI + Uvicorn
- **Endpoints**: `/`, `/health`, `/api/v1/info`
- **Docs**: автогенерируемые через OpenAPI

### 📄 Web (Static)
- **Port**: 80 (внутренний)
- **Сервер**: Nginx Alpine
- **Контент**: Dashboard с ping к API

### ⚙️ Nginx (Reverse Proxy)
- **Port**: 80 (публичный)
- **Функции**: routing, rate limiting, logging

---

## 🧠 Чему учит этот проект

- **Docker** — контейнеризация сервисов, multi-container setup
- **Docker Compose** — оркестрация, networks, depends_on, healthcheck
- **Nginx** — reverse proxy, upstream, rate limiting
- **GitHub Actions** — CI/CD pipeline (test → build → deploy)
- **Shell scripting** — автоматизация деплоя

---

## 📄 Лицензия

MIT — делай что хочешь.
