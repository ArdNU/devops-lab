from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import os, time

app = FastAPI(title="DevOps Lab API", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

START_TIME = time.time()

@app.get("/")
def root():
    return {"service": "api", "status": "ok", "version": "1.0.0"}

@app.get("/health")
def health():
    return {
        "status": "healthy",
        "uptime_seconds": round(time.time() - START_TIME),
        "environment": os.getenv("ENV", "development")
    }

@app.get("/api/v1/info")
def info():
    return {
        "name": "Mini DevOps Lab",
        "stack": ["FastAPI", "Nginx", "Docker", "GitHub Actions"],
        "author": "Dias"
    }
