import logging
import structlog
from fastapi import FastAPI, HTTPException, Request
from pydantic import BaseModel
from typing import Dict, Any
import json
import time
import uuid

from app.logger import setup_logging, get_logger

app = FastAPI(title="Vector ClickHouse Pet Project", version="1.0.0")

setup_logging()
logger = get_logger(__name__)

class LogEntry(BaseModel):
    level: str
    message: str
    extra: Dict[str, Any] = {}

class HealthResponse(BaseModel):
    status: str
    timestamp: float

@app.middleware("http")
async def log_requests(request: Request, call_next):
    request_id = str(uuid.uuid4())
    start_time = time.time()

    logger.info(
        "Request started",
        request_id=request_id,
        method=request.method,
        url=str(request.url),
        client_ip=request.client.host
    )

    response = await call_next(request)

    process_time = time.time() - start_time

    logger.info(
        "Request completed",
        request_id=request_id,
        method=request.method,
        url=str(request.url),
        status_code=response.status_code,
        process_time=process_time
    )

    return response

@app.get("/", response_model=HealthResponse)
async def root():
    timestamp = time.time()
    logger.info("Health check requested", timestamp=timestamp)
    return HealthResponse(status="healthy", timestamp=timestamp)

@app.get("/health", response_model=HealthResponse)
async def health():
    timestamp = time.time()
    logger.info("Health endpoint accessed", timestamp=timestamp)
    return HealthResponse(status="healthy", timestamp=timestamp)

@app.post("/api/users")
async def create_user(user_data: Dict[str, Any]):
    user_id = str(uuid.uuid4())
    logger.info(
        "User creation started",
        user_id=user_id,
        username=user_data.get("username"),
        email=user_data.get("email")
    )

    try:
        if not user_data.get("username"):
            raise HTTPException(status_code=400, detail="Username is required")

        if not user_data.get("email"):
            raise HTTPException(status_code=400, detail="Email is required")

        logger.info(
            "User created successfully",
            user_id=user_id,
            username=user_data["username"],
            email=user_data["email"]
        )

        return {
            "user_id": user_id,
            "username": user_data["username"],
            "email": user_data["email"],
            "status": "created"
        }

    except HTTPException as e:
        logger.error(
            "User creation failed",
            user_id=user_id,
            error=str(e.detail),
            status_code=e.status_code
        )
        raise
    except Exception as e:
        logger.error(
            "Unexpected error during user creation",
            user_id=user_id,
            error=str(e),
            error_type=type(e).__name__
        )
        raise HTTPException(status_code=500, detail="Internal server error")

@app.get("/api/users/{user_id}")
async def get_user(user_id: str):
    logger.info("User retrieval requested", user_id=user_id)

    try:
        if not user_id:
            raise HTTPException(status_code=400, detail="User ID is required")

        logger.info("User retrieved successfully", user_id=user_id)

        return {
            "user_id": user_id,
            "username": f"user_{user_id[:8]}",
            "email": f"user_{user_id[:8]}@example.com",
            "status": "active"
        }

    except HTTPException as e:
        logger.error(
            "User retrieval failed",
            user_id=user_id,
            error=str(e.detail),
            status_code=e.status_code
        )
        raise
    except Exception as e:
        logger.error(
            "Unexpected error during user retrieval",
            user_id=user_id,
            error=str(e),
            error_type=type(e).__name__
        )
        raise HTTPException(status_code=500, detail="Internal server error")

@app.post("/api/log")
async def create_log(log_entry: LogEntry):
    log_id = str(uuid.uuid4())

    logger_func = getattr(logger, log_entry.level.lower(), logger.info)
    logger_func(
        log_entry.message,
        log_id=log_id,
        manual_log=True,
        **log_entry.extra
    )

    return {"log_id": log_id, "status": "logged"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)