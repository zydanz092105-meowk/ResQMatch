from urllib.parse import quote_plus
from datetime import datetime
from fastapi import APIRouter, Request, Form
from fastapi.responses import RedirectResponse

from app.database import get_db_connection
from app.config import templates
from app.security import verify_csrf_token, log_event, get_nav_context

router = APIRouter()


def create_notification(cursor, recipient_user_id: int, event_id: int | None, title: str, message: str):
    cursor.execute(
        """
        INSERT INTO event_notifications (recipient_user_id, event_id, title, message)
        VALUES (%s, %s, %s, %s)
        """,
        (recipient_user_id, event_id, title, message),
    )


def notify_admins(cursor, event_id: int | None, title: str, message: str):
    cursor.execute("SELECT id FROM users WHERE role = 'admin'")
    admin_ids = [row[0] for row in cursor.fetchall()]
    for admin_id in admin_ids:
        create_notification(cursor, admin_id, event_id, title, message)


def fetch_user_notifications(cursor, user_id: int, limit: int = 10):
    cursor.execute(
        """
        SELECT id, event_id, title, message, is_read, created_at
        FROM event_notifications
        WHERE recipient_user_id = %s
        ORDER BY id DESC
        LIMIT %s
        """,
        (user_id, limit),
    )
    return [
        {
            "id": r[0],
            "event_id": r[1],
            "title": r[2],
            "message": r[3],
            "is_read": bool(r[4]),
            "created_at": r[5].strftime("%b %d, %Y %I:%M %p") if r[5] else "",
        }
        for r in cursor.fetchall()
    ]


@router.get("/events")
async def list_events(request: Request):
    user_id = request.session.get("user_id")
    role = request.session.get("role")
    if not user_id:
        return RedirectResponse(url="/login", status_code=303)

    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        cursor.execute(
            """
            SELECT id, event_name, organizer, event_details, medics_requested,
                   event_datetime, event_end_datetime, application_deadline
            FROM events
            ORDER BY event_datetime ASC
            """
        )
        event_rows = cursor.fetchall()

        all_non_admin_users = []
        if role == "admin":
            cursor.execute(
                """
                SELECT id, first_name, family_name, drrm_skill
                FROM users
                WHERE id != %s AND role != 'admin'
                ORDER BY family_name ASC, first_name ASC
                """,
                (user_id,),
            )
            all_non_admin_users = [
                {"id": r[0], "name": f"{r[2]}, {r[1]}", "skills": r[3]}
                for r in cursor.fetchall()
            ]

        events_data = []
        now = datetime.now()
        for ev in event_rows:
            ev_id, ev_name, org, details, req_slots, ev_start, ev_end, deadline_dt = ev

            cursor.execute(
                """
                SELECT r.id, r.user_id, u.first_name, u.family_name, u.drrm_skill, r.role_type, r.status
                FROM event_roster r
                JOIN users u ON r.user_id = u.id
                WHERE r.event_id = %s
                ORDER BY r.created_at ASC
                """,
                (ev_id,),
            )
            roster_rows = cursor.fetchall()

            approved_requested = [r for r in roster_rows if r[5] == "requested" and r[6] == "approved"]
            approved_volunteers = [r for r in roster_rows if r[5] == "volunteer" and r[6] == "approved"]
            pending_list = [r for r in roster_rows if r[6] in ("pending_admin", "pending_user")]
            my_entry = next((r for r in roster_rows if r[1] == user_id), None)

            # Exclude members who are already assigned, pending, or approved on this event
            assigned_or_active_ids = {
                r[1] for r in roster_rows if r[6] in ("pending_user", "pending_admin", "approved")
            }
            available_users = [
                u for u in all_non_admin_users if u["id"] not in assigned_or_active_ids
            ]

            slots_filled = len(approved_requested)
            slots_full = slots_filled >= req_slots
            deadline_passed = now > deadline_dt if deadline_dt else False

            if ev_start and ev_end:
                schedule_str = f"From: {ev_start.strftime('%b %d, %Y %I:%M %p')} — To: {ev_end.strftime('%b %d, %Y %I:%M %p')}"
            elif ev_start:
                schedule_str = f"{ev_start.strftime('%b %d, %Y %I:%M %p')} (1-Day Event)"
            else:
                schedule_str = "TBA"

            events_data.append(
                {
                    "id": ev_id,
                    "event_name": ev_name,
                    "organizer": org,
                    "event_details": details,
                    "medics_requested": req_slots,
                    "slots_filled": slots_filled,
                    "slots_full": slots_full,
                    "is_multi_day": bool(ev_end),
                    "event_datetime_raw": ev_start.strftime("%Y-%m-%dT%H:%M") if ev_start else "",
                    "event_end_datetime_raw": ev_end.strftime("%Y-%m-%dT%H:%M") if ev_end else "",
                    "deadline_raw": deadline_dt.strftime("%Y-%m-%dT%H:%M") if deadline_dt else "",
                    "event_schedule_str": schedule_str,
                    "deadline_str": deadline_dt.strftime("%b %d, %Y %I:%M %p") if deadline_dt else "TBA",
                    "deadline_passed": deadline_passed,
                    "approved_requested": [
                        {"roster_id": r[0], "user_id": r[1], "name": f"{r[3]}, {r[2]}", "skills": r[4]}
                        for r in approved_requested
                    ],
                    "approved_volunteers": [
                        {"roster_id": r[0], "user_id": r[1], "name": f"{r[3]}, {r[2]}", "skills": r[4]}
                        for r in approved_volunteers
                    ],
                    "pending_list": [
                        {"roster_id": r[0], "user_id": r[1], "name": f"{r[3]}, {r[2]}", "skills": r[4], "role_type": r[5], "status": r[6]}
                        for r in pending_list
                    ],
                    "available_users": available_users,
                    "my_status": my_entry[6] if my_entry else None,
                    "my_role_type": my_entry[5] if my_entry else None,
                    "my_roster_id": my_entry[0] if my_entry else None,
                }
            )

        notifications = fetch_user_notifications(cursor, user_id, limit=10)
        cursor.execute(
            "UPDATE event_notifications SET is_read = TRUE WHERE recipient_user_id = %s AND is_read = FALSE",
            (user_id,),
        )
        conn.commit()

        ctx = get_nav_context(request)
        ctx["events"] = events_data
        ctx["notifications"] = notifications
        ctx["error_msg"] = request.query_params.get("error")
        ctx["success_msg"] = request.query_params.get("success")

        return templates.TemplateResponse(request=request, name="events.html", context=ctx)
    finally:
        conn.close()


@router.post("/events/create")
async def create_event(
    request: Request,
    csrf_token: str = Form(""),
    event_name: str = Form(...),
    organizer: str = Form(...),
    event_details: str = Form(...),
    medics_requested: int = Form(...),
    event_datetime: str = Form(...),
    event_end_datetime: str = Form(""),
    application_deadline: str = Form(...),
):
    user_id = request.session.get("user_id")
    role = request.session.get("role")
    username = request.session.get("username", "unknown")

    if not user_id or role != "admin":
        return RedirectResponse(url=f"/events?error={quote_plus('Admin access required.')}", status_code=303)

    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        if not verify_csrf_token(request, csrf_token):
            log_event(cursor, request, "CSRF_REJECTED", username, user_id=user_id, details="CSRF failed on /events/create")
            conn.commit()
            return RedirectResponse(url=f"/events?error={quote_plus('Session expired or invalid token.')}", status_code=303)

        ev_start = datetime.fromisoformat(event_datetime)
        ev_end = datetime.fromisoformat(event_end_datetime) if event_end_datetime.strip() else None
        dl_dt = datetime.fromisoformat(application_deadline)
        now = datetime.now()

        if ev_start <= now:
            return RedirectResponse(url=f"/events?error={quote_plus('The Event Start Date cannot be set in the past.')}", status_code=303)
        if ev_end and ev_end <= ev_start:
            return RedirectResponse(url=f"/events?error={quote_plus('The End Date must be after the Start Date.')}", status_code=303)
        if dl_dt <= now:
            return RedirectResponse(url=f"/events?error={quote_plus('The Application Deadline cannot be set in the past.')}", status_code=303)
        if dl_dt >= ev_start:
            return RedirectResponse(url=f"/events?error={quote_plus('The Application Deadline must be scheduled BEFORE the Event Date.')}", status_code=303)

        clean_name = event_name.strip()
        cursor.execute(
            """
            INSERT INTO events (
                event_name, organizer, event_details, medics_requested,
                event_datetime, event_end_datetime, application_deadline, created_by
            ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
            RETURNING id
            """,
            (clean_name, organizer.strip(), event_details.strip(), max(1, medics_requested), ev_start, ev_end, dl_dt, user_id),
        )
        new_event_id = cursor.fetchone()[0]

        # Notify all non-admin members that a new event was posted
        cursor.execute("SELECT id FROM users WHERE role != 'admin'")
        for (member_id,) in cursor.fetchall():
            create_notification(
                cursor,
                member_id,
                new_event_id,
                "New Medic Duty Event Posted",
                f"A new event '{clean_name}' ({ev_start.strftime('%b %d, %Y %I:%M %p')}) is now open.",
            )

        log_event(cursor, request, "EVENT_CREATED", username, user_id=user_id, details=f"Created event: {clean_name}")
        conn.commit()
        return RedirectResponse(url=f"/events?success={quote_plus('Event successfully published!')}", status_code=303)
    finally:
        conn.close()


@router.post("/events/{event_id}/edit")
async def edit_event(
    request: Request,
    event_id: int,
    csrf_token: str = Form(""),
    event_name: str = Form(...),
    organizer: str = Form(...),
    event_details: str = Form(...),
    medics_requested: int = Form(...),
    event_datetime: str = Form(...),
    event_end_datetime: str = Form(""),
    application_deadline: str = Form(...),
):
    user_id = request.session.get("user_id")
    role = request.session.get("role")
    username = request.session.get("username", "unknown")

    if not user_id or role != "admin":
        return RedirectResponse(url=f"/events?error={quote_plus('Admin access required.')}", status_code=303)

    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        if not verify_csrf_token(request, csrf_token):
            return RedirectResponse(url=f"/events?error={quote_plus('Session expired or invalid token.')}", status_code=303)

        ev_start = datetime.fromisoformat(event_datetime)
        ev_end = datetime.fromisoformat(event_end_datetime) if event_end_datetime.strip() else None
        dl_dt = datetime.fromisoformat(application_deadline)
        now = datetime.now()

        if ev_start <= now:
            return RedirectResponse(url=f"/events?error={quote_plus('The Event Start Date cannot be set in the past.')}", status_code=303)
        if ev_end and ev_end <= ev_start:
            return RedirectResponse(url=f"/events?error={quote_plus('The End Date must be after the Start Date.')}", status_code=303)
        if dl_dt <= now:
            return RedirectResponse(url=f"/events?error={quote_plus('The Application Deadline cannot be set in the past.')}", status_code=303)
        if dl_dt >= ev_start:
            return RedirectResponse(url=f"/events?error={quote_plus('The Application Deadline must be scheduled BEFORE the Event Date.')}", status_code=303)

        cursor.execute(
            """
            UPDATE events SET
                event_name = %s, organizer = %s, event_details = %s,
                medics_requested = %s, event_datetime = %s, event_end_datetime = %s, application_deadline = %s
            WHERE id = %s
            """,
            (event_name.strip(), organizer.strip(), event_details.strip(), max(1, medics_requested), ev_start, ev_end, dl_dt, event_id),
        )

        log_event(cursor, request, "EVENT_UPDATED", username, user_id=user_id, details=f"Updated event ID {event_id}")
        conn.commit()
        return RedirectResponse(url=f"/events?success={quote_plus('Event updated successfully.')}", status_code=303)
    finally:
        conn.close()


@router.post("/events/{event_id}/delete")
async def delete_event(
    request: Request,
    event_id: int,
    csrf_token: str = Form(""),
):
    user_id = request.session.get("user_id")
    role = request.session.get("role")
    username = request.session.get("username", "unknown")

    if not user_id or role != "admin":
        return RedirectResponse(url=f"/events?error={quote_plus('Admin access required.')}", status_code=303)

    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        if not verify_csrf_token(request, csrf_token):
            return RedirectResponse(url=f"/events?error={quote_plus('Session expired or invalid token.')}", status_code=303)

        cursor.execute("DELETE FROM events WHERE id = %s", (event_id,))
        log_event(cursor, request, "EVENT_DELETED", username, user_id=user_id, details=f"Deleted event ID {event_id}")
        conn.commit()
        return RedirectResponse(url=f"/events?success={quote_plus('Event deleted successfully.')}", status_code=303)
    finally:
        conn.close()


@router.post("/events/{event_id}/apply")
async def apply_for_event(
    request: Request,
    event_id: int,
    csrf_token: str = Form(""),
):
    user_id = request.session.get("user_id")
    role = request.session.get("role")
    username = request.session.get("username", "unknown")
    if not user_id:
        return RedirectResponse(url="/login", status_code=303)

    if role == "admin":
        return RedirectResponse(url=f"/events?error={quote_plus('Administrators cannot apply for medic duty events.')}", status_code=303)

    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        if not verify_csrf_token(request, csrf_token):
            return RedirectResponse(url=f"/events?error={quote_plus('Session expired or invalid token.')}", status_code=303)

        cursor.execute("SELECT event_name, medics_requested, application_deadline FROM events WHERE id = %s", (event_id,))
        ev = cursor.fetchone()
        if not ev:
            return RedirectResponse(url="/events", status_code=303)

        ev_name, req_slots, deadline = ev
        if deadline and datetime.now() > deadline:
            return RedirectResponse(url=f"/events?error={quote_plus('The deadline for this event has passed.')}", status_code=303)

        cursor.execute(
            """
            SELECT COUNT(*) FROM event_roster
            WHERE event_id = %s AND role_type = 'requested' AND status = 'approved'
            """,
            (event_id,),
        )
        filled = cursor.fetchone()[0]

        role_type = "volunteer" if filled >= req_slots else "requested"

        cursor.execute(
            """
            INSERT INTO event_roster (event_id, user_id, role_type, status)
            VALUES (%s, %s, %s, 'pending_admin')
            ON CONFLICT (event_id, user_id) DO UPDATE SET role_type = EXCLUDED.role_type, status = 'pending_admin'
            """,
            (event_id, user_id, role_type),
        )

        cursor.execute("SELECT first_name, family_name FROM users WHERE id = %s", (user_id,))
        u_row = cursor.fetchone()
        member_label = f"{u_row[0]} {u_row[1]} ({username})" if u_row else username

        notify_admins(
            cursor,
            event_id,
            "New Event Application",
            f"{member_label} applied to '{ev_name}' as a {role_type} medic.",
        )

        log_event(cursor, request, "EVENT_APPLIED", username, user_id=user_id, details=f"Applied to event {event_id} as {role_type}")
        conn.commit()
        return RedirectResponse(url=f"/events?success={quote_plus('Application submitted successfully!')}", status_code=303)
    finally:
        conn.close()


@router.post("/events/{event_id}/resign")
async def member_resign_event(
    request: Request,
    event_id: int,
    csrf_token: str = Form(""),
):
    user_id = request.session.get("user_id")
    username = request.session.get("username", "unknown")
    if not user_id:
        return RedirectResponse(url="/login", status_code=303)

    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        if not verify_csrf_token(request, csrf_token):
            return RedirectResponse(url=f"/events?error={quote_plus('Session expired or invalid token.')}", status_code=303)

        cursor.execute("SELECT event_name FROM events WHERE id = %s", (event_id,))
        ev = cursor.fetchone()
        ev_name = ev[0] if ev else f"Event #{event_id}"

        cursor.execute(
            """
            DELETE FROM event_roster
            WHERE event_id = %s AND user_id = %s AND status = 'approved'
            RETURNING id
            """,
            (event_id, user_id),
        )
        deleted = cursor.fetchone()
        if not deleted:
            return RedirectResponse(
                url=f"/events?error={quote_plus('You do not have an approved duty to resign from on this event.')}",
                status_code=303,
            )

        cursor.execute("SELECT first_name, family_name FROM users WHERE id = %s", (user_id,))
        u_row = cursor.fetchone()
        member_label = f"{u_row[0]} {u_row[1]} ({username})" if u_row else username

        notify_admins(
            cursor,
            event_id,
            "Member Resigned from Event",
            f"{member_label} resigned from their approved duty on '{ev_name}'.",
        )

        log_event(cursor, request, "EVENT_RESIGNED", username, user_id=user_id, details=f"Resigned from event {event_id}")
        conn.commit()
        return RedirectResponse(url=f"/events?success={quote_plus('You have resigned from this event.')}", status_code=303)
    finally:
        conn.close()


@router.post("/events/{event_id}/assign")
async def admin_assign_member(
    request: Request,
    event_id: int,
    csrf_token: str = Form(""),
    target_user_id: int = Form(...),
):
    user_id = request.session.get("user_id")
    role = request.session.get("role")
    username = request.session.get("username", "unknown")

    if not user_id or role != "admin":
        return RedirectResponse(url=f"/events?error={quote_plus('Admin access required.')}", status_code=303)

    if target_user_id == user_id:
        return RedirectResponse(url=f"/events?error={quote_plus('Administrators cannot assign themselves to an event.')}", status_code=303)

    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        if not verify_csrf_token(request, csrf_token):
            return RedirectResponse(url=f"/events?error={quote_plus('Session expired or invalid token.')}", status_code=303)

        cursor.execute("SELECT event_name, medics_requested FROM events WHERE id = %s", (event_id,))
        ev = cursor.fetchone()
        if not ev:
            return RedirectResponse(url="/events", status_code=303)

        ev_name, req_slots = ev
        cursor.execute(
            """
            SELECT status FROM event_roster
            WHERE event_id = %s AND user_id = %s
            """,
            (event_id, target_user_id),
        )
        existing = cursor.fetchone()
        if existing and existing[0] in ("pending_user", "pending_admin", "approved"):
            return RedirectResponse(
                url=f"/events?error={quote_plus('That member is already assigned, pending, or approved for this event.')}",
                status_code=303,
            )

        cursor.execute(
            """
            SELECT COUNT(*) FROM event_roster
            WHERE event_id = %s AND role_type = 'requested' AND status = 'approved'
            """,
            (event_id,),
        )
        filled = cursor.fetchone()[0]

        role_type = "volunteer" if filled >= req_slots else "requested"

        cursor.execute(
            """
            INSERT INTO event_roster (event_id, user_id, role_type, status)
            VALUES (%s, %s, %s, 'pending_user')
            ON CONFLICT (event_id, user_id) DO UPDATE SET role_type = EXCLUDED.role_type, status = 'pending_user'
            """,
            (event_id, target_user_id, role_type),
        )

        create_notification(
            cursor,
            target_user_id,
            event_id,
            "Event Duty Assignment Request",
            f"You have been requested to be assigned to '{ev_name}' as a {role_type} medic. Please accept or decline.",
        )

        log_event(cursor, request, "EVENT_MEMBER_ASSIGNED", username, user_id=user_id, details=f"Assigned user {target_user_id} to event {event_id}")
        conn.commit()
        return RedirectResponse(url=f"/events?success={quote_plus('Member assigned! They will receive a pending request.')}", status_code=303)
    finally:
        conn.close()


@router.post("/events/{event_id}/respond")
async def member_respond_assignment(
    request: Request,
    event_id: int,
    csrf_token: str = Form(""),
    decision: str = Form(...),
):
    user_id = request.session.get("user_id")
    username = request.session.get("username", "unknown")
    if not user_id:
        return RedirectResponse(url="/login", status_code=303)

    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        if not verify_csrf_token(request, csrf_token):
            return RedirectResponse(url=f"/events?error={quote_plus('Session expired or invalid token.')}", status_code=303)

        cursor.execute("SELECT event_name, medics_requested FROM events WHERE id = %s", (event_id,))
        ev = cursor.fetchone()
        if not ev:
            return RedirectResponse(url="/events", status_code=303)

        ev_name, req_slots = ev
        cursor.execute("SELECT first_name, family_name FROM users WHERE id = %s", (user_id,))
        u_row = cursor.fetchone()
        member_label = f"{u_row[0]} {u_row[1]} ({username})" if u_row else username

        if decision == "accept":
            cursor.execute(
                """
                SELECT COUNT(*) FROM event_roster
                WHERE event_id = %s AND role_type = 'requested' AND status = 'approved'
                """,
                (event_id,),
            )
            filled = cursor.fetchone()[0]
            new_role_type = "volunteer" if filled >= req_slots else "requested"
            cursor.execute(
                """
                UPDATE event_roster SET status = 'approved', role_type = %s
                WHERE event_id = %s AND user_id = %s AND status = 'pending_user'
                """,
                (new_role_type, event_id, user_id),
            )
            flash_msg = "Duty assignment accepted!"
        else:
            cursor.execute(
                """
                UPDATE event_roster SET status = 'rejected'
                WHERE event_id = %s AND user_id = %s AND status = 'pending_user'
                """,
                (event_id, user_id),
            )
            notify_admins(
                cursor,
                event_id,
                "Member Declined Event Assignment",
                f"{member_label} declined the assignment for '{ev_name}'.",
            )
            flash_msg = "Duty assignment declined."

        log_event(cursor, request, "EVENT_INVITE_RESPONSE", username, user_id=user_id, details=f"User {decision}ed invite for event {event_id}")
        conn.commit()
        return RedirectResponse(url=f"/events?success={quote_plus(flash_msg)}", status_code=303)
    finally:
        conn.close()


@router.post("/events/{event_id}/manage")
async def admin_manage_roster(
    request: Request,
    event_id: int,
    csrf_token: str = Form(""),
    roster_id: int = Form(...),
    action: str = Form(...),
):
    user_id = request.session.get("user_id")
    role = request.session.get("role")
    username = request.session.get("username", "unknown")

    if not user_id or role != "admin":
        return RedirectResponse(url=f"/events?error={quote_plus('Admin access required.')}", status_code=303)

    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        if not verify_csrf_token(request, csrf_token):
            return RedirectResponse(url=f"/events?error={quote_plus('Session expired or invalid token.')}", status_code=303)

        cursor.execute(
            """
            SELECT r.user_id, e.event_name, e.medics_requested
            FROM event_roster r
            JOIN events e ON r.event_id = e.id
            WHERE r.id = %s AND r.event_id = %s
            """,
            (roster_id, event_id),
        )
        target_row = cursor.fetchone()
        if not target_row:
            return RedirectResponse(url=f"/events?error={quote_plus('Roster entry not found.')}", status_code=303)

        target_user_id, ev_name, req_slots = target_row

        if action == "remove":
            cursor.execute("DELETE FROM event_roster WHERE id = %s AND event_id = %s", (roster_id, event_id))
            create_notification(
                cursor,
                target_user_id,
                event_id,
                "Removed from Event Roster",
                f"You have been removed from '{ev_name}'.",
            )
        elif action == "reject":
            cursor.execute("UPDATE event_roster SET status = 'rejected' WHERE id = %s AND event_id = %s", (roster_id, event_id))
            create_notification(
                cursor,
                target_user_id,
                event_id,
                "Event Application / Duty Rejected",
                f"Your application or duty status for '{ev_name}' was rejected.",
            )
        elif action == "approve":
            cursor.execute(
                """
                SELECT COUNT(*) FROM event_roster
                WHERE event_id = %s AND role_type = 'requested' AND status = 'approved'
                """,
                (event_id,),
            )
            filled = cursor.fetchone()[0]
            final_role = "volunteer" if filled >= req_slots else "requested"
            cursor.execute(
                """
                UPDATE event_roster SET status = 'approved', role_type = %s
                WHERE id = %s AND event_id = %s
                """,
                (final_role, roster_id, event_id),
            )
            create_notification(
                cursor,
                target_user_id,
                event_id,
                "Event Duty Approved",
                f"You have been approved for '{ev_name}' as a {final_role} medic.",
            )

        log_event(cursor, request, "EVENT_ROSTER_MANAGED", username, user_id=user_id, details=f"Admin action '{action}' on roster {roster_id}")
        conn.commit()
        return RedirectResponse(url=f"/events?success={quote_plus('Roster updated successfully.')}", status_code=303)
    finally:
        conn.close()