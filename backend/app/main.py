from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.core.config import settings
from app.database import initialize_database
from app.api.auth import router
from app.models import entities
from sqlalchemy import text
from app.database import engine
from redis import Redis
from fastapi import HTTPException

@asynccontextmanager
async def lifespan(app: FastAPI):
    initialize_database()
    yield

app = FastAPI(title=settings.app_name, version="1.1.0", lifespan=lifespan)
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://127.0.0.1:8081",
        "http://127.0.0.1:8082",
        "http://localhost:8081",
        "http://localhost:8082",
        "http://127.0.0.1:4200",
        "http://localhost:4200",
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
app.include_router(router, prefix="/api/v1")

@app.get("/health")
def health():
    try:
        with engine.connect() as connection:
            connection.execute(text("SELECT 1"))
        Redis.from_url(settings.redis_url, socket_connect_timeout=2, socket_timeout=2).ping()
    except Exception:
        raise HTTPException(503, "Database or Redis unavailable")
    return {"status": "ok", "postgres": "ok", "redis": "ok"}
