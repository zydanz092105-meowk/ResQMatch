import re
from typing import List
from datetime import datetime
from fastapi import APIRouter, Request, Form
from fastapi.responses import HTMLResponse, RedirectResponse, JSONResponse

from app.database import get_db_connection
from app.config import templates
from app.security import encrypt_data, decrypt_data, verify_csrf_token, log_event, get_nav_context
from app.routers.events import fetch_user_notifications

router = APIRouter()


@router.get("/dashboard")
async def show_dashboard(request: Request):
    user_id = request.session.get("user_id")
    if not user_id:
        return RedirectResponse(url="/login", status_code=303)

    conn = get_db_connection()
    if not conn:
        return HTMLResponse("<h2>Error</h2><p>Database connection failed.</p>", status_code=500)

    try:
        cursor = conn.cursor()
        cursor.execute(
            """
            SELECT e.id, e.event_name, e.organizer, e.event_datetime, r.role_type
            FROM event_roster r
            JOIN events e ON r.event_id = e.id
            WHERE r.user_id = %s AND r.status = 'pending_user'
            ORDER BY e.event_datetime ASC
            """,
            (user_id,),
        )
        invitations = [
            {
                "event_id": row[0],
                "event_name": row[1],
                "organizer": row[2],
                "event_datetime": row[3].strftime("%b %d, %Y %I:%M %p") if row[3] else "TBA",
                "role_type": row[4],
            }
            for row in cursor.fetchall()
        ]

        notifications = fetch_user_notifications(cursor, user_id, limit=10)
        cursor.execute(
            "UPDATE event_notifications SET is_read = TRUE WHERE recipient_user_id = %s AND is_read = FALSE",
            (user_id,),
        )
        conn.commit()

        ctx = get_nav_context(request)
        ctx["invitations"] = invitations
        ctx["notifications"] = notifications
        return templates.TemplateResponse(request=request, name="dashboard.html", context=ctx)
    finally:
        conn.close()


@router.get("/profile")
async def show_own_profile(request: Request):
    user_id = request.session.get("user_id")
    if not user_id:
        return RedirectResponse(url="/login", status_code=303)

    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        cursor.execute(
            """
            SELECT id_number, first_name, middle_name, family_name, name_extension, birthdate,
                   department, course, year_level, purok_street, barangay, municipality_city,
                   province, country, zip_code, email, fb_name, personal_contact,
                   drrm_skill, emergency_contact, last_training_date, medical_limitations_encrypted, role
            FROM users WHERE id = %s
            """,
            (user_id,),
        )
        u = cursor.fetchone()
        if not u:
            return RedirectResponse(url="/login", status_code=303)

        profile = {
            "id_number": u[0],
            "first_name": u[1],
            "middle_name": u[2] or "",
            "family_name": u[3],
            "name_extension": u[4] or "",
            "birthdate": u[5].strftime("%Y-%m-%d") if u[5] else "N/A",
            "department": u[6],
            "course": u[7],
            "year_level": u[8],
            "address": f"{u[9]}, {u[10]}, {u[11]}, {u[12]}, {u[13]} {u[14]}",
            "email": u[15],
            "fb_name": u[16] if u[16] else "Not provided",
            "personal_contact": u[17],
            "drrm_skill": u[18],
            "emergency_contact": u[19],
            "last_training_date": u[20].strftime("%Y-%m-%d") if u[20] else "None recorded",
            "medical_limitations": decrypt_data(u[21]) if u[21] else "None reported",
            "user_role": u[22],
        }

        ctx = get_nav_context(request)
        ctx["profile"] = profile
        ctx["is_own_profile"] = True
        ctx["full_access"] = True
        return templates.TemplateResponse(request=request, name="profile.html", context=ctx)
    finally:
        conn.close()


@router.get("/edit-profile")
async def edit_profile_form(request: Request):
    user_id = request.session.get("user_id")
    if not user_id:
        return RedirectResponse(url="/login", status_code=303)

    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        cursor.execute(
            """
            SELECT department, course, year_level, fb_name,
                   personal_contact, emergency_contact, drrm_skill, medical_limitations_encrypted
            FROM users WHERE id = %s
            """,
            (user_id,),
        )
        user_data = cursor.fetchone()

        if not user_data:
            return RedirectResponse(url="/login", status_code=303)

        current_data = {
            "department": user_data[0],
            "course": user_data[1],
            "year_level": user_data[2],
            "fb_name": user_data[3] if user_data[3] else "",
            "personal_contact": user_data[4],
            "emergency_contact": user_data[5],
            "drrm_skills_raw": user_data[6] or "",
            "medical_limitations": decrypt_data(user_data[7]) if user_data[7] else "",
        }

        ctx = get_nav_context(request)
        ctx["current_data"] = current_data
        return templates.TemplateResponse(request=request, name="edit_profile.html", context=ctx)
    finally:
        conn.close()


@router.post("/edit-profile")
async def process_edit_profile(
    request: Request,
    csrf_token: str = Form(""),
    department: str = Form(...),
    course: str = Form(...),
    year_level: str = Form(...),
    fb_name: str = Form(""),
    personal_contact: str = Form(...),
    emergency_contact: str = Form(...),
    drrm_skills: List[str] = Form(default=[]),
    drrm_skills_other: str = Form(""),
    medical_limitations: str = Form(""),
):
    user_id = request.session.get("user_id")
    username = request.session.get("username", "unknown")

    if not user_id:
        return RedirectResponse(url="/login", status_code=303)

    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        if not verify_csrf_token(request, csrf_token):
            log_event(cursor, request, "CSRF_REJECTED", username, user_id=user_id, details="CSRF failed on /edit-profile")
            conn.commit()
            return HTMLResponse("<h2>403 Forbidden</h2><p>CSRF token verification failed.</p>", status_code=403)

        allowed_years = ["1st Year", "2nd Year", "3rd Year", "4th Year"]
        if year_level not in allowed_years:
            return HTMLResponse("<h2>Error</h2><p>Invalid Year Level.</p><a href='/edit-profile'>Try again</a>", status_code=400)

        if not re.match(r"^09\d{9}$", personal_contact.strip()) or not re.match(r"^09\d{9}$", emergency_contact.strip()):
            return HTMLResponse("<h2>Error</h2><p>Contact Numbers must be 11 digits and start with 09.</p><a href='/edit-profile'>Try again</a>", status_code=400)

        if fb_name.strip() and not re.match(r"^[A-Za-z0-9\s.\-]+$", fb_name.strip()):
            return HTMLResponse("<h2>Error</h2><p>Facebook Profile Name contains invalid characters.</p><a href='/edit-profile'>Try again</a>", status_code=400)

        allowed_skills = ["First Aid", "Basic Life Support", "Search and Rescue", "Logistics", "Relief Distribution", "Water Rescue"]
        selected_skills = [s for s in drrm_skills if s in allowed_skills]
        if drrm_skills_other.strip():
            if not re.match(r"^[A-Za-z0-9\s,\-]+$", drrm_skills_other.strip()):
                return HTMLResponse("<h2>Error</h2><p>Other skills contain invalid characters.</p><a href='/edit-profile'>Try again</a>", status_code=400)
            selected_skills.append(drrm_skills_other.strip())

        if not selected_skills:
            return HTMLResponse("<h2>Error</h2><p>Please select or specify at least one DRRM skill.</p><a href='/edit-profile'>Try again</a>", status_code=400)

        drrm_skill_str = ", ".join(selected_skills)
        encrypted_medical = encrypt_data(medical_limitations)

        cursor.execute(
            """
            UPDATE users SET
                department = %s, course = %s, year_level = %s, fb_name = %s,
                personal_contact = %s, emergency_contact = %s, drrm_skill = %s,
                medical_limitations_encrypted = %s
            WHERE id = %s
            """,
            (
                department.strip(), course.strip(), year_level, fb_name.strip() if fb_name.strip() else None,
                personal_contact.strip(), emergency_contact.strip(), drrm_skill_str,
                encrypted_medical, user_id,
            ),
        )

        log_event(cursor, request, "PROFILE_UPDATED", username, user_id=user_id, details="User updated their NSRC profile")
        conn.commit()
        return RedirectResponse(url="/profile", status_code=303)

    except Exception as e:
        conn.rollback()
        print(f"[EDIT PROFILE ERROR] {e}")
        return HTMLResponse("<h2>Update Failed</h2><p>An error occurred saving your profile.</p><a href='/edit-profile'>Try again</a>", status_code=500)
    finally:
        conn.close()


@router.get("/members")
async def list_members(request: Request):
    user_id = request.session.get("user_id")
    role = request.session.get("role")
    if not user_id:
        return RedirectResponse(url="/login", status_code=303)

    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        cursor.execute(
            """
            SELECT id, id_number, first_name, family_name, department, course, year_level, fb_name, drrm_skill, role
            FROM users
            ORDER BY family_name ASC, first_name ASC
            """
        )
        rows = cursor.fetchall()
        members = [
            {
                "id": r[0],
                "id_number": r[1] if role == "admin" else "Restricted",
                "first_name": r[2],
                "family_name": r[3],
                "department": r[4],
                "course": r[5],
                "year_level": r[6],
                "fb_name": r[7] if r[7] else "Not provided",
                "drrm_skill": r[8],
                "user_role": r[9],
            }
            for r in rows
        ]

        ctx = get_nav_context(request)
        ctx["members"] = members
        return templates.TemplateResponse(request=request, name="members.html", context=ctx)
    finally:
        conn.close()


@router.get("/members/{target_id}")
async def view_member_profile(request: Request, target_id: int):
    user_id = request.session.get("user_id")
    role = request.session.get("role")
    if not user_id:
        return RedirectResponse(url="/login", status_code=303)

    if user_id == target_id:
        return RedirectResponse(url="/profile", status_code=303)

    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        cursor.execute(
            """
            SELECT id_number, first_name, middle_name, family_name, name_extension, birthdate,
                   department, course, year_level, purok_street, barangay, municipality_city,
                   province, country, zip_code, email, fb_name, personal_contact,
                   drrm_skill, emergency_contact, last_training_date, medical_limitations_encrypted, role
            FROM users WHERE id = %s
            """,
            (target_id,),
        )
        u = cursor.fetchone()
        if not u:
            return HTMLResponse("<h2>Member Not Found</h2><a href='/members'>Back to Directory</a>", status_code=404)

        is_admin = role == "admin"
        profile = {
            "id_number": u[0] if is_admin else "Protected (Admin Only)",
            "first_name": u[1],
            "middle_name": u[2] or "",
            "family_name": u[3],
            "name_extension": u[4] or "",
            "birthdate": u[5].strftime("%Y-%m-%d") if (is_admin and u[5]) else "Protected",
            "department": u[6],
            "course": u[7],
            "year_level": u[8],
            "address": f"{u[9]}, {u[10]}, {u[11]}, {u[12]}, {u[13]} {u[14]}" if is_admin else "Protected",
            "email": u[15] if is_admin else "Protected",
            "fb_name": u[16] if u[16] else "Not provided",
            "personal_contact": u[17] if is_admin else "Protected",
            "drrm_skill": u[18],
            "emergency_contact": u[19] if is_admin else "Protected",
            "last_training_date": u[20].strftime("%Y-%m-%d") if (is_admin and u[20]) else "None recorded",
            "medical_limitations": decrypt_data(u[21]) if (is_admin and u[21]) else "Protected",
            "user_role": u[22],
        }

        ctx = get_nav_context(request)
        ctx["profile"] = profile
        ctx["is_own_profile"] = False
        ctx["full_access"] = is_admin
        return templates.TemplateResponse(request=request, name="profile.html", context=ctx)
    finally:
        conn.close()


@router.get("/api/keep-alive")
async def keep_alive(request: Request):
    if not request.session.get("user_id"):
        return JSONResponse({"status": "expired"}, status_code=401)
    request.session["last_activity"] = datetime.now().isoformat()
    return JSONResponse({"status": "ok"})