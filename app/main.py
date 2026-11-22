from datetime import datetime, timedelta
from fastapi import FastAPI, Request
from fastapi.staticfiles import StaticFiles
from fastapi.responses import HTMLResponse, RedirectResponse
from starlette.middleware.sessions import SessionMiddleware

from app.config import error_logger, SEED_IDLE_TIMEOUT_MIN, SESSION_SECRET_KEY
from app.routers import auth, users, events, admin

app = FastAPI()


@app.exception_handler(Exception)
async def global_exception_handler(request: Request, exc: Exception):
    client_ip = request.client.host if request.client else "unknown"
    error_logger.error(
        "Unhandled error on %s %s (IP: %s): %s",
        request.method,
        request.url.path,
        client_ip,
        repr(exc),
        exc_info=True,
    )
    return HTMLResponse(
        content=(
            "<!DOCTYPE html><html><head><title>ResQMatch - Error</title></head>"
            "<body style='font-family: sans-serif; text-align: center; padding: 60px;'>"
            "<h2>Something went wrong</h2>"
            "<p>An unexpected error occurred. Please try again later.</p>"
            "<p><a href='/'>Return to Home</a></p>"
            "</body></html>"
        ),
        status_code=500,
    )


@app.middleware("http")
async def security_headers_and_idle_middleware(request: Request, call_next):
    public_paths = ("/login", "/register", "/forgot-password", "/change-password", "/verify-otp", "/privacy-notice", "/captcha", "/")
    if "session" in request.scope:
        user_id = request.session.get("user_id")
        last_activity = request.session.get("last_activity")
        if user_id and last_activity:
            last_time = datetime.fromisoformat(last_activity)
            if datetime.now() - last_time > timedelta(minutes=SEED_IDLE_TIMEOUT_MIN):
                request.session.clear()
                if not request.url.path.startswith(("/static", "/api/")) and request.url.path not in public_paths:
                    return RedirectResponse(url="/login?timeout=1", status_code=303)
        if request.session.get("user_id"):
            request.session["last_activity"] = datetime.now().isoformat()

    response = await call_next(request)
    response.headers["X-Frame-Options"] = "DENY"
    response.headers["X-Content-Type-Options"] = "nosniff"
    response.headers["Cache-Control"] = "no-store, no-cache, must-revalidate, max-age=0"
    response.headers["Pragma"] = "no-cache"
    return response


app.add_middleware(
    SessionMiddleware,
    secret_key=SESSION_SECRET_KEY,
    same_site="lax",
    https_only=False,
)

app.mount("/static", StaticFiles(directory="static"), name="static")

app.include_router(auth.router)
app.include_router(users.router)
app.include_router(events.router)
app.include_router(admin.router)