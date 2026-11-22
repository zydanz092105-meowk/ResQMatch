from fastapi import APIRouter, Request
from fastapi.responses import HTMLResponse, JSONResponse

from app.database import get_db_connection
from app.config import templates
from app.security import log_event, get_nav_context, build_monitor_data

router = APIRouter()


@router.get("/admin-dashboard")
async def show_admin_dashboard(request: Request):
    user_id = request.session.get("user_id")
    role = request.session.get("role")
    username = request.session.get("username", "unknown")

    conn = get_db_connection()
    try:
        cursor = conn.cursor()

        if not user_id:
            return RedirectResponse(url="/login", status_code=303)
        if role != "admin":
            log_event(cursor, request, "ADMIN_ACCESS_DENIED", username, user_id=user_id, details="Non-admin tried opening dashboard")
            conn.commit()
            return HTMLResponse("<h2>Access denied</h2><p>You do not have permission to view this page.</p><a href='/dashboard'>Return</a>", status_code=403)

        log_event(cursor, request, "ADMIN_VIEWED_DASHBOARD", username, user_id=user_id, details="Admin opened security monitor")
        conn.commit()

        monitor_data = build_monitor_data(cursor)
        ctx = get_nav_context(request)
        ctx["admin_name"] = request.session.get("first_name")
        ctx.update(monitor_data)

        return templates.TemplateResponse(request=request, name="admin_dashboard.html", context=ctx)
    finally:
        conn.close()


@router.get("/api/admin/monitor-data")
async def get_admin_monitor_data(
    request: Request,
    date_from: str = "",
    date_to: str = "",
    event_type: str = "",
    username: str = "",
    ip: str = "",
):
    user_id = request.session.get("user_id")
    role = request.session.get("role")
    if not user_id or role != "admin":
        return JSONResponse(content={}, status_code=403)

    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        data = build_monitor_data(cursor, date_from=date_from, date_to=date_to, event_type=event_type, username=username, ip=ip)
        return JSONResponse(content=data)
    finally:
        conn.close()