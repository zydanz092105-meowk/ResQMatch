import os
import io
import base64
import random
import secrets
import smtplib
from datetime import datetime, timedelta
from email.message import EmailMessage
from fastapi import Request
from fastapi.responses import Response
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
from PIL import Image, ImageDraw, ImageFont

from app.config import (
    AES_KEY,
    pwd_context,
    SEED_FORGOT_PW_TRIG,
    SEED_LOCKOUT_T1,
    SEED_LOCKOUT_T2,
    SEED_LOCKOUT_T3,
    SEED_OTP_EXPIRY_MIN,
    SEED_IP_BLOCK_LIMIT,
    SMTP_SERVER,
    SMTP_PORT,
    SMTP_EMAIL,
    SMTP_APP_PASSWORD,
)


def encrypt_data(plaintext: str) -> str:
    if not plaintext:
        return ""
    aesgcm = AESGCM(AES_KEY)
    nonce = os.urandom(12)
    ciphertext = aesgcm.encrypt(nonce, plaintext.encode("utf-8"), None)
    return base64.b64encode(nonce + ciphertext).decode("utf-8")


def decrypt_data(ciphertext_b64: str) -> str:
    if not ciphertext_b64:
        return ""
    try:
        data = base64.b64decode(ciphertext_b64)
        nonce, ciphertext = data[:12], data[12:]
        aesgcm = AESGCM(AES_KEY)
        return aesgcm.decrypt(nonce, ciphertext, None).decode("utf-8")
    except Exception:
        return "Decryption Error"


def get_csrf_token(request: Request) -> str:
    if "csrf_token" not in request.session:
        request.session["csrf_token"] = secrets.token_hex(32)
    return request.session["csrf_token"]


def verify_csrf_token(request: Request, submitted_token: str) -> bool:
    session_token = request.session.get("csrf_token")
    if not session_token or not submitted_token:
        return False
    return secrets.compare_digest(session_token, submitted_token)


def generate_captcha_text(length: int = 6) -> str:
    chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
    return "".join(secrets.choice(chars) for _ in range(length))


def verify_captcha(request: Request, submitted_captcha: str) -> bool:
    expected = request.session.pop("captcha_code", None)
    if not expected or not submitted_captcha:
        return False
    return secrets.compare_digest(expected.upper(), submitted_captcha.strip().upper())


def render_captcha_png(request: Request) -> Response:
    code = generate_captcha_text(6)
    request.session["captcha_code"] = code

    width, height = 210, 65
    img = Image.new("RGB", (width, height), color=(248, 249, 250))
    draw = ImageDraw.Draw(img)

    for _ in range(8):
        x1, y1 = random.randint(0, width), random.randint(0, height)
        x2, y2 = random.randint(0, width), random.randint(0, height)
        color = (random.randint(140, 200), random.randint(140, 200), random.randint(140, 200))
        draw.line((x1, y1, x2, y2), fill=color, width=2)

    for _ in range(120):
        x, y = random.randint(0, width), random.randint(0, height)
        draw.point((x, y), fill=(random.randint(120, 190), random.randint(120, 190), random.randint(120, 190)))

    try:
        font = ImageFont.load_default(size=30)
    except TypeError:
        font = ImageFont.load_default()

    x_offset = 18
    for ch in code:
        y_offset = random.randint(10, 22)
        char_color = (random.randint(160, 220), random.randint(20, 60), random.randint(20, 60))
        draw.text((x_offset, y_offset), ch, fill=char_color, font=font)
        x_offset += 29

    buf = io.BytesIO()
    img.save(buf, format="PNG")
    return Response(
        content=buf.getvalue(),
        media_type="image/png",
        headers={"Cache-Control": "no-store, no-cache, must-revalidate, max-age=0"},
    )


def log_event(cursor, request: Request, event_type: str, username_typed: str = "", user_id: int = None, details: str = ""):
    client_ip = request.client.host if request.client else "unknown"
    user_agent = request.headers.get("user-agent", "unknown")
    cursor.execute(
        """
        INSERT INTO audit_logs (username, event_type, ip_address, user_id, user_agent, details)
        VALUES (%s, %s, %s, %s, %s, %s)
        """,
        (username_typed, event_type, client_ip, user_id, user_agent, details),
    )


def send_system_email(to_email: str, subject: str, body: str):
    print("\n" + "=" * 65)
    print(f"[RESQMATCH EMAIL DISPATCH] To: {to_email}")
    print(f"Subject: {subject}")
    print("-" * 65)
    print(body)
    print("=" * 65 + "\n")

    if SMTP_EMAIL and SMTP_APP_PASSWORD:
        try:
            msg = EmailMessage()
            msg["Subject"] = subject
            msg["From"] = f"ResQMatch Security <{SMTP_EMAIL}>"
            msg["To"] = to_email
            msg.set_content(body)
            with smtplib.SMTP(SMTP_SERVER, SMTP_PORT, timeout=10) as server:
                server.starttls()
                server.login(SMTP_EMAIL, SMTP_APP_PASSWORD)
                server.send_message(msg)
        except Exception as e:
            print(f"[SMTP WARNING] Could not send external email: {e}")


def generate_and_send_otp(cursor, request: Request, user_id: int, username: str, email: str, purpose: str) -> bool:
    cursor.execute(
        "UPDATE otps SET is_used = TRUE WHERE user_id = %s AND purpose = %s AND is_used = FALSE",
        (user_id, purpose),
    )
    otp_code = f"{secrets.randbelow(1000000):06d}"
    otp_hash = pwd_context.hash(otp_code)
    expires_at = datetime.now() + timedelta(minutes=SEED_OTP_EXPIRY_MIN)

    cursor.execute(
        """
        INSERT INTO otps (user_id, purpose, otp_hash, expires_at, attempts, is_used)
        VALUES (%s, %s, %s, %s, 0, FALSE)
        """,
        (user_id, purpose, otp_hash, expires_at),
    )

    purpose_titles = {
        "register": "Verify your account",
        "login": "Your log-in code",
        "reset": "Password reset code",
    }
    subject_label = purpose_titles.get(purpose, "Security code")
    expiry_str = expires_at.strftime("%I:%M:%S %p")

    email_body = (
        f"ResQMatch: NSRC University DRRM Allocation System\n"
        f"Purpose: {subject_label}\n\n"
        f"Your 6-digit one-time password (OTP) is: {otp_code}\n"
        f"This code expires at {expiry_str} ({SEED_OTP_EXPIRY_MIN} minutes).\n\n"
        f"If you did not request this code, ignore this email and consider changing your password."
    )
    send_system_email(email, f"ResQMatch - {subject_label}", email_body)
    log_event(cursor, request, "OTP_SENT", username, user_id=user_id, details=f"Purpose: {purpose}")
    return True


def send_lockout_alert_email(cursor, request: Request, user_id: int, username: str, email: str, failed_attempts: int, tier_num: int):
    client_ip = request.client.host if request.client else "unknown"
    user_agent = request.headers.get("user-agent", "unknown")
    now_pht = datetime.now().strftime("%Y-%m-%d %I:%M:%S %p PHT")

    subject = "ResQMatch Security Alert: Failed sign-in attempts on your account"
    body = (
        f"Hello {username},\n\n"
        f"We detected failed sign-in attempts on your ResQMatch account (Lockout Tier {tier_num} reached).\n\n"
        f"- Failed attempts: {failed_attempts}\n"
        f"- Date and Time: {now_pht}\n"
        f"- IP Address: {client_ip}\n"
        f"- Browser / Device: {user_agent}\n\n"
        f"If this was not you, reset your password now: http://127.0.0.1:8000/forgot-password\n"
    )
    send_system_email(email, subject, body)
    log_event(cursor, request, "ALERT_EMAIL_SENT", username, user_id=user_id, details=f"Lockout Tier {tier_num} alert emailed")


def evaluate_password_strength(password: str, min_len: int = 8) -> str:
    if len(password) < min_len:
        return "Weak"
    has_lower = any(c.islower() for c in password)
    has_upper = any(c.isupper() for c in password)
    has_digit = any(c.isdigit() for c in password)
    has_special = any(not c.isalnum() for c in password)
    score = sum([has_lower, has_upper, has_digit, has_special])
    if score >= 3 and len(password) >= 10:
        return "Strong"
    elif score >= 2:
        return "Medium"
    return "Weak"


def get_ip_block_remaining(cursor, client_ip: str) -> int:
    cursor.execute("SELECT blocked_until FROM ip_blocks WHERE ip_address = %s", (client_ip,))
    row = cursor.fetchone()
    if row and row[0] and datetime.now() < row[0]:
        return max(1, int((row[0] - datetime.now()).total_seconds()))
    return 0


def check_and_enforce_ip_block(cursor, request: Request, username_typed: str = ""):
    client_ip = request.client.host if request.client else "unknown"
    ten_mins_ago = datetime.now() - timedelta(minutes=10)
    cursor.execute(
        """
        SELECT COUNT(*) FROM audit_logs
        WHERE ip_address = %s AND event_type = 'LOGIN_FAILED' AND created_at >= %s
        """,
        (client_ip, ten_mins_ago),
    )
    fail_count = cursor.fetchone()[0]

    if fail_count >= SEED_IP_BLOCK_LIMIT:
        blocked_until = datetime.now() + timedelta(minutes=10)
        cursor.execute(
            """
            INSERT INTO ip_blocks (ip_address, blocked_until, reason)
            VALUES (%s, %s, %s)
            ON CONFLICT (ip_address) DO UPDATE SET blocked_until = EXCLUDED.blocked_until, reason = EXCLUDED.reason
            """,
            (client_ip, blocked_until, f"{fail_count} failures in 10 minutes"),
        )
        log_event(cursor, request, "IP_BLOCKED", username_typed, details=f"IP blocked for 10 min ({fail_count} failures)")
        return 600
    return 0


def apply_failed_attempt_and_lockout(cursor, request: Request, user_id: int, username: str, email: str, current_fails: int, reason: str):
    failed_attempts = (current_fails or 0) + 1
    log_event(cursor, request, "LOGIN_FAILED", username, user_id=user_id, details=f"{reason} (Attempt #{failed_attempts})")

    lockout_seconds = 0
    event_tag = ""
    tier_num = 0

    if failed_attempts >= 9:
        lockout_seconds = SEED_LOCKOUT_T3
        event_tag = "LOCKOUT_TIER_3"
        tier_num = 3
    elif failed_attempts == 6:
        lockout_seconds = SEED_LOCKOUT_T2
        event_tag = "LOCKOUT_TIER_2"
        tier_num = 2
    elif failed_attempts == 3:
        lockout_seconds = SEED_LOCKOUT_T1
        event_tag = "LOCKOUT_TIER_1"
        tier_num = 1

    if lockout_seconds > 0:
        lock_time = datetime.now() + timedelta(seconds=lockout_seconds)
        cursor.execute("UPDATE users SET failed_attempts = %s, locked_until = %s WHERE id = %s", (failed_attempts, lock_time, user_id))
        log_event(cursor, request, event_tag, username, user_id=user_id, details=f"Locked for {lockout_seconds}s")
        if failed_attempts in (3, 6, 9):
            send_lockout_alert_email(cursor, request, user_id, username, email, failed_attempts, tier_num)
    else:
        cursor.execute("UPDATE users SET failed_attempts = %s WHERE id = %s", (failed_attempts, user_id))

    ip_block_sec = check_and_enforce_ip_block(cursor, request, username)
    return failed_attempts, max(lockout_seconds, ip_block_sec)


def get_nav_context(request: Request):
    return {
        "request": request,
        "user_id": request.session.get("user_id"),
        "username": request.session.get("username"),
        "first_name": request.session.get("first_name"),
        "role": request.session.get("role"),
        "csrf_token": get_csrf_token(request),
    }


def build_monitor_data(cursor, date_from: str = "", date_to: str = "", event_type: str = "", username: str = "", ip: str = ""):
    cursor.execute("SELECT COUNT(*) FROM audit_logs WHERE event_type = 'LOGIN_SUCCESS' AND DATE(created_at) = CURRENT_DATE")
    success_logins = cursor.fetchone()[0]

    cursor.execute("SELECT COUNT(*) FROM audit_logs WHERE event_type = 'LOGIN_FAILED' AND DATE(created_at) = CURRENT_DATE")
    failed_logins = cursor.fetchone()[0]

    cursor.execute("SELECT COUNT(*) FROM users WHERE locked_until > NOW()")
    locked_now = cursor.fetchone()[0]

    cursor.execute("SELECT COUNT(*) FROM ip_blocks WHERE blocked_until > NOW()")
    ip_blocked_now = cursor.fetchone()[0]

    cursor.execute("SELECT COUNT(*) FROM audit_logs WHERE event_type = 'OTP_SENT' AND DATE(created_at) = CURRENT_DATE")
    otps_sent = cursor.fetchone()[0]

    cursor.execute("SELECT COUNT(*) FROM audit_logs WHERE event_type = 'OTP_FAILED' AND DATE(created_at) = CURRENT_DATE")
    otps_failed = cursor.fetchone()[0]

    cursor.execute("SELECT COUNT(*) FROM audit_logs WHERE event_type = 'ALERT_EMAIL_SENT' AND DATE(created_at) = CURRENT_DATE")
    alerts_sent = cursor.fetchone()[0]

    now = datetime.now().replace(minute=0, second=0, microsecond=0)
    hours_list = [now - timedelta(hours=i) for i in range(23, -1, -1)]
    hourly_map = {h.strftime("%Y-%m-%d %H"): 0 for h in hours_list}

    cursor.execute(
        """
        SELECT TO_CHAR(DATE_TRUNC('hour', created_at), 'YYYY-MM-DD HH24') AS hr, COUNT(*)
        FROM audit_logs
        WHERE event_type = 'LOGIN_FAILED' AND created_at >= NOW() - INTERVAL '24 hours'
        GROUP BY hr
        """
    )
    for hr_key, cnt in cursor.fetchall():
        if hr_key in hourly_map:
            hourly_map[hr_key] = cnt

    hourly_labels = [h.strftime("%H:00") for h in hours_list]
    hourly_counts = [hourly_map[h.strftime("%Y-%m-%d %H")] for h in hours_list]

    cursor.execute(
        """
        SELECT a.ip_address, COUNT(*) AS fails,
               EXISTS(SELECT 1 FROM ip_blocks b WHERE b.ip_address = a.ip_address AND b.blocked_until > NOW()) AS is_blocked
        FROM audit_logs a
        WHERE a.event_type = 'LOGIN_FAILED' AND a.created_at >= NOW() - INTERVAL '24 hours'
        GROUP BY a.ip_address
        ORDER BY fails DESC
        LIMIT 5
        """
    )
    top_ips = [{"ip": r[0], "failures": r[1], "blocked": bool(r[2])} for r in cursor.fetchall()]

    cursor.execute("SELECT pattern, target, details, COALESCE(severity, 'MED'), created_at FROM security_flags ORDER BY id DESC LIMIT 15")
    flags = [
        {
            "pattern": f[0],
            "target": f[1],
            "details": f[2],
            "severity": f[3],
            "time": f[4].strftime("%Y-%m-%d %H:%M") if f[4] else "N/A",
        }
        for f in cursor.fetchall()
    ]

    query = "SELECT created_at, event_type, username, ip_address, user_agent FROM audit_logs WHERE 1=1"
    params = []

    if date_from:
        query += " AND DATE(created_at) >= %s"
        params.append(date_from)
    if date_to:
        query += " AND DATE(created_at) <= %s"
        params.append(date_to)
    if event_type:
        query += " AND event_type = %s"
        params.append(event_type)
    if username:
        query += " AND username ILIKE %s"
        params.append(f"%{username}%")
    if ip:
        query += " AND ip_address ILIKE %s"
        params.append(f"%{ip}%")

    query += " ORDER BY id DESC LIMIT 50"
    cursor.execute(query, tuple(params))
    events = [
        {
            "time": e[0].strftime("%Y-%m-%d %H:%M:%S") if e[0] else "N/A",
            "event": e[1],
            "username": e[2],
            "ip": e[3],
            "browser": e[4],
        }
        for e in cursor.fetchall()
    ]

    return {
        "stats": {
            "success": success_logins,
            "failed": failed_logins,
            "locked": locked_now,
            "ip_blocked": ip_blocked_now,
            "otp_sent": otps_sent,
            "otp_failed": otps_failed,
            "alerts": alerts_sent,
        },
        "hourly_labels": hourly_labels,
        "hourly_counts": hourly_counts,
        "top_ips": top_ips,
        "flags": flags,
        "events": events,
    }