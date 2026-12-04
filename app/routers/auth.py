import re
from typing import List
from datetime import datetime, timedelta, date
from fastapi import APIRouter, Request, Form
from fastapi.responses import HTMLResponse, RedirectResponse, JSONResponse

from app.database import get_db_connection
from app.config import (
    pwd_context,
    templates,
    SEED_MIN_USERNAME,
    SEED_MAX_USERNAME,
    SEED_MIN_PASSWORD,
    SEED_FORGOT_PW_TRIG,
    SEED_OTP_EXPIRY_MIN,
)
from app.security import (
    encrypt_data,
    get_csrf_token,
    verify_csrf_token,
    verify_captcha,
    render_captcha_png,
    log_event,
    send_system_email,
    generate_and_send_otp,
    evaluate_password_strength,
    get_ip_block_remaining,
    check_and_enforce_ip_block,
    apply_failed_attempt_and_lockout,
)
from app.validators import validate_name_field, validate_title_place, validate_auth_answer

router = APIRouter()

MAX_LOGIN_ATTEMPTS = 3


def _format_attempt_display(count: int, max_attempts: int = MAX_LOGIN_ATTEMPTS) -> str:
    safe_count = max(1, min(int(count), max_attempts))
    return f"Wrong password attempts: {safe_count} of {max_attempts}"


@router.get("/", response_class=HTMLResponse)
async def home(request: Request):
    if request.session.get("user_id"):
        return RedirectResponse(url="/dashboard", status_code=303)
    return templates.TemplateResponse(request=request, name="index.html", context={"request": request})


@router.get("/privacy-notice", response_class=HTMLResponse)
async def privacy_notice(request: Request):
    return templates.TemplateResponse(request=request, name="privacy_notice.html", context={"request": request})


@router.get("/captcha")
async def get_captcha_image(request: Request):
    return render_captcha_png(request)


@router.get("/api/check-username")
async def check_username_availability(username: str = ""):
    uname = username.strip()
    if not uname:
        return JSONResponse({"available": False, "message": ""})
    if not re.match(r"^[A-Za-z][A-Za-z0-9]*$", uname):
        return JSONResponse({"available": False, "message": "Username must start with a letter and contain letters and digits only."})
    if not (SEED_MIN_USERNAME <= len(uname) <= SEED_MAX_USERNAME):
        return JSONResponse({"available": False, "message": f"Username must be {SEED_MIN_USERNAME} to {SEED_MAX_USERNAME} characters."})

    conn = get_db_connection()
    if not conn:
        return JSONResponse({"available": False, "message": "Could not verify username right now."}, status_code=500)
    try:
        cursor = conn.cursor()
        cursor.execute("SELECT 1 FROM users WHERE LOWER(username) = LOWER(%s) LIMIT 1", (uname,))
        taken = cursor.fetchone() is not None
        if taken:
            return JSONResponse({"available": False, "message": "This username is already taken."})
        return JSONResponse({"available": True, "message": "Username is available."})
    finally:
        conn.close()


@router.get("/register")
async def show_registration_form(request: Request):
    return templates.TemplateResponse(
        request=request,
        name="register.html",
        context={
            "request": request,
            "csrf_token": get_csrf_token(request),
            "errors": {},
            "form_data": {"country": "Philippines", "drrm_skills": []},
        },
    )


@router.post("/register")
async def process_registration(
    request: Request,
    csrf_token: str = Form(""),
    captcha_input: str = Form(""),
    website_url: str = Form(""),
    department: str = Form(""),
    course: str = Form(""),
    year_level: str = Form(""),
    id_number: str = Form(""),
    first_name: str = Form(""),
    middle_name: str = Form(""),
    family_name: str = Form(""),
    name_extension: str = Form(""),
    name_extension_other: str = Form(""),
    birthdate: str = Form(""),
    purok_street: str = Form(""),
    barangay: str = Form(""),
    municipality_city: str = Form(""),
    province: str = Form(""),
    zip_code: str = Form(""),
    country: str = Form(""),
    email: str = Form(""),
    fb_name: str = Form(""),
    personal_contact: str = Form(""),
    emergency_contact: str = Form(""),
    drrm_skills: List[str] = Form(default=[]),
    drrm_skills_other: str = Form(""),
    last_training_date: str = Form(""),
    medical_limitations: str = Form(""),
    username: str = Form(""),
    password: str = Form(""),
    confirm_password: str = Form(""),
    auth_q1: str = Form(""),
    auth_q4: str = Form(""),
    auth_q6: str = Form(""),
    privacy_consent: str = Form(""),
):
    form_data = {
        "department": department,
        "course": course,
        "year_level": year_level,
        "id_number": id_number,
        "first_name": first_name,
        "middle_name": middle_name,
        "family_name": family_name,
        "name_extension": name_extension,
        "name_extension_other": name_extension_other,
        "birthdate": birthdate,
        "purok_street": purok_street,
        "barangay": barangay,
        "municipality_city": municipality_city,
        "province": province,
        "zip_code": zip_code,
        "country": country,
        "email": email,
        "fb_name": fb_name,
        "personal_contact": personal_contact,
        "emergency_contact": emergency_contact,
        "drrm_skills": drrm_skills,
        "drrm_skills_other": drrm_skills_other,
        "last_training_date": last_training_date,
        "medical_limitations": medical_limitations,
        "username": username,
        "privacy_consent": privacy_consent,
    }

    conn = get_db_connection()
    if not conn:
        return HTMLResponse("<h2>Error</h2><p>Service temporarily unavailable. Please try again later.</p>", status_code=500)

    try:
        cursor = conn.cursor()

        if not verify_csrf_token(request, csrf_token):
            log_event(cursor, request, "CSRF_REJECTED", username, details="Missing or invalid CSRF on /register")
            conn.commit()
            return HTMLResponse("<h2>403 Forbidden</h2><p>CSRF token verification failed.</p><a href='/register'>Return</a>", status_code=403)

        if website_url.strip() != "":
            log_event(cursor, request, "HONEYPOT_TRIGGERED", username, details="Bot filled hidden field")
            conn.commit()
            return HTMLResponse("<h2>Registration Successful!</h2><p>Your profile has been received.</p>", status_code=200)

        errors = {}

        if not verify_captcha(request, captcha_input):
            log_event(cursor, request, "CAPTCHA_FAILED", username, details="Invalid or missing CAPTCHA on /register")
            errors["captcha_input"] = "Invalid or expired CAPTCHA code. Please try again."

        if not department.strip():
            errors["department"] = "Department / College is required."
        if not course.strip():
            errors["course"] = "Course / Degree Program is required."
        allowed_years = ["1st Year", "2nd Year", "3rd Year", "4th Year"]
        if year_level not in allowed_years:
            errors["year_level"] = "Please select a valid Year Level."

        clean_id = id_number.strip()
        if not re.match(r"^\d{4}-\d{4}$", clean_id):
            errors["id_number"] = "ID Number must follow the format xxxx-xxxx."

        fn_err = validate_name_field(first_name, "First Name", required=True)
        if fn_err:
            errors["first_name"] = fn_err

        mn_err = validate_name_field(middle_name, "Middle Name", required=False)
        if mn_err:
            errors["middle_name"] = mn_err

        ln_err = validate_name_field(family_name, "Family Name", required=True)
        if ln_err:
            errors["family_name"] = ln_err

        final_ext = ""
        if name_extension in ("Jr.", "Sr."):
            final_ext = name_extension
        elif name_extension == "Other":
            ext_val = name_extension_other.strip()
            allowed_other_ext = {"I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"}
            if not ext_val:
                errors["name_extension"] = "Please specify your Name Extension."
            elif ext_val not in allowed_other_ext and not re.match(r"^[A-Za-z]{1,10}\.?$", ext_val):
                errors["name_extension"] = "Please enter a valid Name Extension (e.g., I, II, III, IV, IX, X)."
            else:
                final_ext = ext_val
        elif name_extension != "":
            errors["name_extension"] = "Please select a valid Name Extension."

        today = date.today()
        if not birthdate.strip():
            errors["birthdate"] = "Birthdate is required."
        else:
            try:
                bdate = date.fromisoformat(birthdate.strip())
                if bdate > today:
                    errors["birthdate"] = "Birthdate cannot be in the future."
                else:
                    age = today.year - bdate.year - ((today.month, today.day) < (bdate.month, bdate.day))
                    if age < 18:
                        errors["birthdate"] = "You must be at least 18 years old to register."
            except ValueError:
                errors["birthdate"] = "Please enter a valid birthdate."

        ps = purok_street.strip()
        if not ps:
            errors["purok_street"] = "Purok / Street is required."
        elif "  " in ps:
            errors["purok_street"] = "Double space is not allowed."
        elif not re.match(r"^[A-Za-z0-9 ]+$", ps):
            errors["purok_street"] = "Purok / Street may contain letters, digits, and spaces only."
        elif not (3 <= len(ps) <= 50):
            errors["purok_street"] = "Purok / Street must be between 3 and 50 characters."

        for field_key, val, label in [
            ("barangay", barangay, "Barangay"),
            ("municipality_city", municipality_city, "Municipality / City"),
            ("province", province, "Province"),
            ("country", country, "Country"),
        ]:
            err = validate_title_place(val, label)
            if err:
                errors[field_key] = err

        if not re.match(r"^\d{4}$", zip_code.strip()):
            errors["zip_code"] = "ZIP Code must be exactly 4 digits."

        clean_email = email.strip().lower()
        if not clean_email or " " in clean_email or len(clean_email) > 100 or not re.match(r"^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$", clean_email):
            errors["email"] = "Please enter a valid email address."

        if fb_name.strip() and not re.match(r"^[A-Za-z0-9\s.\-]+$", fb_name.strip()):
            errors["fb_name"] = "Facebook Profile Name contains invalid characters."

        if not re.match(r"^09\d{9}$", personal_contact.strip()):
            errors["personal_contact"] = "Contact number must be 11 digits and start with 09."

        if not re.match(r"^09\d{9}$", emergency_contact.strip()):
            errors["emergency_contact"] = "Emergency contact must be 11 digits and start with 09."

        allowed_skills = ["First Aid", "Basic Life Support", "Search and Rescue", "Logistics", "Relief Distribution", "Water Rescue"]
        selected_skills = [s for s in drrm_skills if s in allowed_skills]
        if drrm_skills_other.strip():
            if not re.match(r"^[A-Za-z0-9\s,\-]+$", drrm_skills_other.strip()):
                errors["drrm_skills"] = "Other skills may contain letters, numbers, spaces, and commas only."
            else:
                selected_skills.append(drrm_skills_other.strip())
        if not selected_skills and "drrm_skills" not in errors:
            errors["drrm_skills"] = "Please select a valid skill from the list."

        if last_training_date.strip():
            try:
                tdate = date.fromisoformat(last_training_date.strip())
                if tdate > today:
                    errors["last_training_date"] = "Training date cannot be in the future."
            except ValueError:
                errors["last_training_date"] = "Please enter a valid training date."

        med_val = medical_limitations.strip()
        if med_val:
            if len(med_val) > 100 or not re.match(r"^[A-Za-z ,]+$", med_val):
                errors["medical_limitations"] = "Physical limitations may contain letters, spaces, and commas only."

        clean_username = username.strip()
        if not re.match(r"^[A-Za-z][A-Za-z0-9]*$", clean_username):
            errors["username"] = "Username must start with a letter and contain letters and digits only."
        elif not (SEED_MIN_USERNAME <= len(clean_username) <= SEED_MAX_USERNAME):
            errors["username"] = f"Username must be between {SEED_MIN_USERNAME} and {SEED_MAX_USERNAME} characters."

        if not (SEED_MIN_PASSWORD <= len(password) <= 64):
            errors["password"] = f"Password must be between {SEED_MIN_PASSWORD} and 64 characters."
        elif evaluate_password_strength(password, SEED_MIN_PASSWORD) == "Weak":
            errors["password"] = "Weak password is not accepted. Include mixed case, numbers, or symbols."

        if password != confirm_password:
            errors["confirm_password"] = "Passwords do not match."

        for q_key, q_val, q_label in [
            ("auth_q1", auth_q1, "Answer 1"),
            ("auth_q4", auth_q4, "Answer 2"),
            ("auth_q6", auth_q6, "Answer 3"),
        ]:
            q_err = validate_auth_answer(q_val, q_label)
            if q_err:
                errors[q_key] = q_err

        if not privacy_consent:
            errors["privacy_consent"] = "You must agree to the Privacy Notice to register."

        if "id_number" not in errors:
            cursor.execute("SELECT 1 FROM users WHERE id_number = %s LIMIT 1", (clean_id,))
            if cursor.fetchone():
                errors["id_number"] = "This ID Number is already registered."

        if "email" not in errors:
            cursor.execute("SELECT 1 FROM users WHERE LOWER(email) = %s LIMIT 1", (clean_email,))
            if cursor.fetchone():
                errors["email"] = "This email is already registered."

        if "username" not in errors:
            cursor.execute("SELECT 1 FROM users WHERE LOWER(username) = LOWER(%s) LIMIT 1", (clean_username,))
            if cursor.fetchone():
                errors["username"] = "This username is already taken."

        if errors:
            conn.commit()
            return templates.TemplateResponse(
                request=request,
                name="register.html",
                context={
                    "request": request,
                    "csrf_token": get_csrf_token(request),
                    "errors": errors,
                    "form_data": form_data,
                },
                status_code=400,
            )

        drrm_skill_str = ", ".join(selected_skills)
        hashed_password = pwd_context.hash(password)
        hashed_q1 = pwd_context.hash(auth_q1.lower().strip())
        hashed_q4 = pwd_context.hash(auth_q4.lower().strip())
        hashed_q6 = pwd_context.hash(auth_q6.lower().strip())
        consent_date = datetime.now()
        encrypted_medical = encrypt_data(med_val)

        cursor.execute(
            """
            INSERT INTO users (
                id_number, first_name, middle_name, family_name, name_extension, birthdate,
                department, course, year_level,
                purok_street, barangay, municipality_city, province, country, zip_code,
                email, fb_name, personal_contact, emergency_contact,
                drrm_skill, last_training_date, medical_limitations_encrypted,
                username, password_hash, auth_q1_hash, auth_q4_hash, auth_q6_hash,
                privacy_consent_date, is_verified
            ) VALUES (
                %s, %s, %s, %s, %s, %s,
                %s, %s, %s,
                %s, %s, %s, %s, %s, %s,
                %s, %s, %s, %s,
                %s, %s, %s,
                %s, %s, %s, %s, %s,
                %s, FALSE
            ) RETURNING id
            """,
            (
                clean_id, first_name.strip(), middle_name.strip(), family_name.strip(), final_ext, birthdate.strip(),
                department.strip(), course.strip(), year_level,
                ps, barangay.strip(), municipality_city.strip(), province.strip(), country.strip(), zip_code.strip(),
                clean_email, fb_name.strip() if fb_name.strip() else None, personal_contact.strip(), emergency_contact.strip(),
                drrm_skill_str, last_training_date.strip() if last_training_date.strip() else None, encrypted_medical,
                clean_username, hashed_password, hashed_q1, hashed_q4, hashed_q6,
                consent_date,
            ),
        )
        new_user_id = cursor.fetchone()[0]

        cursor.execute("INSERT INTO password_history (user_id, password_hash) VALUES (%s, %s)", (new_user_id, hashed_password))
        log_event(cursor, request, "REGISTERED", clean_username, user_id=new_user_id, details="Account created (pending OTP verification)")
        generate_and_send_otp(cursor, request, new_user_id, clean_username, clean_email, "register")
        conn.commit()

        request.session["otp_user_id"] = new_user_id
        request.session["otp_username"] = clean_username
        request.session["otp_email"] = clean_email
        request.session["otp_purpose"] = "register"
        request.session["otp_last_sent"] = datetime.now().isoformat()

        return RedirectResponse(url="/verify-otp", status_code=303)

    except Exception as e:
        conn.rollback()
        print(f"[REGISTRATION ERROR] {e}")
        return templates.TemplateResponse(
            request=request,
            name="register.html",
            context={
                "request": request,
                "csrf_token": get_csrf_token(request),
                "errors": {"general": "Unable to complete registration right now. Please check your entries and try again."},
                "form_data": form_data,
            },
            status_code=500,
        )
    finally:
        conn.close()


@router.get("/login")
async def show_login_form(request: Request):
    csrf_token = get_csrf_token(request)
    timeout_msg = "Your session expired due to 8 minutes of inactivity." if request.query_params.get("timeout") else None

    success_type = request.query_params.get("success")
    success_msg = None
    if success_type == "registered":
        success_msg = "Account registration successful! You may now log in."
    elif success_type == "password_changed":
        success_msg = "Successfully Change Password. You may now log in."
    elif request.query_params.get("verified"):
        success_msg = "Account verified! You may now log in."

    return templates.TemplateResponse(
        request=request,
        name="login.html",
        context={
            "request": request,
            "csrf_token": csrf_token,
            "timeout_msg": timeout_msg,
            "success_msg": success_msg,
            "error_msg": None,
            "attempt_msg": None,
            "show_forgot": False,
            "lockout_seconds": 0,
        },
    )


@router.post("/login")
async def process_login(
    request: Request,
    csrf_token: str = Form(""),
    captcha_input: str = Form(""),
    username: str = Form(...),
    password: str = Form(...),
):
    conn = get_db_connection()
    if not conn:
        return HTMLResponse("<h2>Error</h2><p>Database connection failed.</p>", status_code=500)
    try:
        cursor = conn.cursor()

        if not verify_csrf_token(request, csrf_token):
            log_event(cursor, request, "CSRF_REJECTED", username, details="Missing or invalid CSRF on /login")
            conn.commit()
            return HTMLResponse("<h2>403 Forbidden</h2><p>CSRF token verification failed.</p><a href='/login'>Return</a>", status_code=403)

        client_ip = request.client.host if request.client else "unknown"
        ip_block_remaining = get_ip_block_remaining(cursor, client_ip)
        if ip_block_remaining > 0:
            log_event(cursor, request, "LOGIN_FAILED", username, details="Attempt from blocked IP")
            conn.commit()
            return templates.TemplateResponse(
                request=request,
                name="login.html",
                context={
                    "request": request,
                    "csrf_token": get_csrf_token(request),
                    "error_msg": "Too many failed attempts from your network. Temporarily blocked.",
                    "attempt_msg": None,
                    "show_forgot": True,
                    "lockout_seconds": ip_block_remaining,
                },
                status_code=429,
            )

        if not verify_captcha(request, captcha_input):
            log_event(cursor, request, "CAPTCHA_FAILED", username, details="Invalid or missing CAPTCHA on /login")
            conn.commit()
            return templates.TemplateResponse(
                request=request,
                name="login.html",
                context={
                    "request": request,
                    "csrf_token": get_csrf_token(request),
                    "error_msg": "Invalid CAPTCHA code. Please try again.",
                    "attempt_msg": None,
                    "show_forgot": False,
                    "lockout_seconds": 0,
                },
                status_code=400,
            )

        cursor.execute(
            """
            SELECT id, password_hash, first_name, failed_attempts, locked_until, role, email, is_verified
            FROM users WHERE username = %s
            """,
            (username,),
        )
        user = cursor.fetchone()

        if user:
            user_id, pwd_hash, first_name, failed_attempts, locked_until, role, email, is_verified = user

            if locked_until and datetime.now() < locked_until:
                log_event(cursor, request, "LOGIN_FAILED", username, user_id=user_id, details="Attempt while account locked")
                conn.commit()
                time_left_seconds = max(1, int((locked_until - datetime.now()).total_seconds()))
                attempt_display = failed_attempts if failed_attempts else MAX_LOGIN_ATTEMPTS
                return templates.TemplateResponse(
                    request=request,
                    name="login.html",
                    context={
                        "request": request,
                        "csrf_token": get_csrf_token(request),
                        "error_msg": "Invalid username or password.",
                        "attempt_msg": _format_attempt_display(attempt_display, MAX_LOGIN_ATTEMPTS),
                        "show_forgot": True,
                        "lockout_seconds": time_left_seconds,
                    },
                    status_code=403,
                )

            if pwd_context.verify(password, pwd_hash):
                request.session.pop("guest_login_attempts", None)
                if not is_verified:
                    generate_and_send_otp(cursor, request, user_id, username, email, "register")
                    conn.commit()
                    request.session["otp_user_id"] = user_id
                    request.session["otp_username"] = username
                    request.session["otp_email"] = email
                    request.session["otp_purpose"] = "register"
                    request.session["otp_last_sent"] = datetime.now().isoformat()
                    return RedirectResponse(url="/verify-otp", status_code=303)

                generate_and_send_otp(cursor, request, user_id, username, email, "login")
                conn.commit()

                request.session["otp_user_id"] = user_id
                request.session["otp_username"] = username
                request.session["otp_email"] = email
                request.session["otp_first_name"] = first_name
                request.session["otp_role"] = role
                request.session["otp_purpose"] = "login"
                request.session["otp_last_sent"] = datetime.now().isoformat()
                return RedirectResponse(url="/verify-otp", status_code=303)
            else:
                updated_attempts, lockout_seconds = apply_failed_attempt_and_lockout(
                    cursor, request, user_id, username, email, failed_attempts, "Bad password"
                )
                conn.commit()
                cycle_attempt = ((updated_attempts - 1) % MAX_LOGIN_ATTEMPTS) + 1 if updated_attempts > 0 else 1
                return templates.TemplateResponse(
                    request=request,
                    name="login.html",
                    context={
                        "request": request,
                        "csrf_token": get_csrf_token(request),
                        "error_msg": "Invalid username or password.",
                        "attempt_msg": _format_attempt_display(cycle_attempt, MAX_LOGIN_ATTEMPTS),
                        "show_forgot": updated_attempts >= SEED_FORGOT_PW_TRIG,
                        "lockout_seconds": lockout_seconds,
                    },
                    status_code=403 if lockout_seconds > 0 else 401,
                )
        else:
            log_event(cursor, request, "LOGIN_FAILED", username, details="Unknown username")
            ip_sec = check_and_enforce_ip_block(cursor, request, username)
            conn.commit()
            guest_count = (request.session.get("guest_login_attempts", 0) % MAX_LOGIN_ATTEMPTS) + 1
            request.session["guest_login_attempts"] = guest_count
            return templates.TemplateResponse(
                request=request,
                name="login.html",
                context={
                    "request": request,
                    "csrf_token": get_csrf_token(request),
                    "error_msg": "Invalid username or password.",
                    "attempt_msg": _format_attempt_display(guest_count, MAX_LOGIN_ATTEMPTS),
                    "show_forgot": False,
                    "lockout_seconds": ip_sec,
                },
                status_code=429 if ip_sec > 0 else 401,
            )
    finally:
        conn.close()


@router.get("/verify-otp")
async def show_otp_form(request: Request):
    otp_user_id = request.session.get("otp_user_id")
    otp_purpose = request.session.get("otp_purpose")
    if not otp_user_id or not otp_purpose:
        return RedirectResponse(url="/login", status_code=303)

    last_sent_str = request.session.get("otp_last_sent")
    cooldown_remaining = 0
    if last_sent_str:
        elapsed = (datetime.now() - datetime.fromisoformat(last_sent_str)).total_seconds()
        if elapsed < 60:
            cooldown_remaining = int(60 - elapsed)

    return templates.TemplateResponse(
        request=request,
        name="2fa.html",
        context={
            "request": request,
            "csrf_token": get_csrf_token(request),
            "purpose": otp_purpose,
            "expiry_minutes": SEED_OTP_EXPIRY_MIN,
            "cooldown_remaining": cooldown_remaining,
            "error_msg": None,
            "info_msg": None,
        },
    )


@router.post("/verify-otp")
async def process_otp(
    request: Request,
    csrf_token: str = Form(""),
    otp_code: str = Form(...),
):
    otp_user_id = request.session.get("otp_user_id")
    otp_purpose = request.session.get("otp_purpose")
    otp_username = request.session.get("otp_username", "unknown")
    otp_email = request.session.get("otp_email", "")

    if not otp_user_id or not otp_purpose:
        return RedirectResponse(url="/login", status_code=303)

    conn = get_db_connection()
    try:
        cursor = conn.cursor()

        if not verify_csrf_token(request, csrf_token):
            log_event(cursor, request, "CSRF_REJECTED", otp_username, user_id=otp_user_id, details="CSRF failed on /verify-otp")
            conn.commit()
            return HTMLResponse("<h2>403 Forbidden</h2><p>CSRF token verification failed.</p><a href='/login'>Return</a>", status_code=403)

        cursor.execute(
            """
            SELECT id, otp_hash, expires_at, attempts, is_used
            FROM otps
            WHERE user_id = %s AND purpose = %s
            ORDER BY id DESC LIMIT 1
            """,
            (otp_user_id, otp_purpose),
        )
        otp_row = cursor.fetchone()

        error_text = None
        if not otp_row:
            error_text = "No active OTP found. Please request a new code."
        else:
            otp_id, otp_hash, expires_at, attempts, is_used = otp_row

            if is_used or attempts >= 3:
                log_event(cursor, request, "OTP_FAILED", otp_username, user_id=otp_user_id, details="OTP already used or canceled after 3 wrong tries")
                error_text = "This OTP has been canceled after 3 failed attempts or already used. Please click Resend OTP."
            elif datetime.now() > expires_at:
                cursor.execute("UPDATE otps SET is_used = TRUE WHERE id = %s", (otp_id,))
                log_event(cursor, request, "OTP_FAILED", otp_username, user_id=otp_user_id, details="OTP expired")
                error_text = "This OTP has expired. Please request a new code."
            elif pwd_context.verify(otp_code.strip(), otp_hash):
                cursor.execute("UPDATE otps SET is_used = TRUE WHERE id = %s", (otp_id,))

                if otp_purpose == "register":
                    cursor.execute("UPDATE users SET is_verified = TRUE WHERE id = %s", (otp_user_id,))
                    log_event(cursor, request, "ACCOUNT_VERIFIED", otp_username, user_id=otp_user_id, details="Registration OTP verified")
                    conn.commit()
                    request.session.clear()
                    return RedirectResponse(url="/login?success=registered", status_code=303)

                elif otp_purpose == "login":
                    cursor.execute("UPDATE users SET failed_attempts = 0, locked_until = NULL WHERE id = %s", (otp_user_id,))
                    log_event(cursor, request, "LOGIN_SUCCESS", otp_username, user_id=otp_user_id, details="Password and Login OTP verified")
                    conn.commit()

                    first_name = request.session.get("otp_first_name")
                    role = request.session.get("otp_role")
                    request.session.clear()

                    request.session["user_id"] = otp_user_id
                    request.session["username"] = otp_username
                    request.session["first_name"] = first_name
                    request.session["role"] = role
                    request.session["last_activity"] = datetime.now().isoformat()
                    get_csrf_token(request)

                    return RedirectResponse(url="/dashboard", status_code=303)

                elif otp_purpose == "reset":
                    conn.commit()
                    request.session["reset_verified_user_id"] = otp_user_id
                    request.session["reset_verified_username"] = otp_username
                    request.session["reset_verified_email"] = otp_email
                    request.session.pop("otp_user_id", None)
                    request.session.pop("otp_purpose", None)
                    return RedirectResponse(url="/change-password", status_code=303)
            else:
                new_attempts = attempts + 1
                cursor.execute("UPDATE otps SET attempts = %s, is_used = %s WHERE id = %s", (new_attempts, new_attempts >= 3, otp_id))
                log_event(cursor, request, "OTP_FAILED", otp_username, user_id=otp_user_id, details=f"Wrong OTP ({new_attempts}/3)")

                if otp_purpose == "login":
                    cursor.execute("SELECT failed_attempts FROM users WHERE id = %s", (otp_user_id,))
                    cur_fails = cursor.fetchone()[0]
                    apply_failed_attempt_and_lockout(cursor, request, otp_user_id, otp_username, otp_email, cur_fails, "Wrong Login OTP")

                if new_attempts >= 3:
                    error_text = "Three wrong entries. This OTP is now canceled. Please request a new one."
                else:
                    error_text = f"Invalid OTP code. {3 - new_attempts} attempt(s) remaining before code is canceled."

        conn.commit()
        return templates.TemplateResponse(
            request=request,
            name="2fa.html",
            context={
                "request": request,
                "csrf_token": get_csrf_token(request),
                "purpose": otp_purpose,
                "expiry_minutes": SEED_OTP_EXPIRY_MIN,
                "cooldown_remaining": 0,
                "error_msg": error_text,
                "info_msg": None,
            },
            status_code=401,
        )
    finally:
        conn.close()


@router.post("/resend-otp")
async def resend_otp(request: Request, csrf_token: str = Form("")):
    otp_user_id = request.session.get("otp_user_id")
    otp_purpose = request.session.get("otp_purpose")
    otp_username = request.session.get("otp_username", "unknown")
    otp_email = request.session.get("otp_email", "")

    if not otp_user_id or not otp_purpose:
        return RedirectResponse(url="/login", status_code=303)

    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        if not verify_csrf_token(request, csrf_token):
            log_event(cursor, request, "CSRF_REJECTED", otp_username, user_id=otp_user_id, details="CSRF failed on /resend-otp")
            conn.commit()
            return HTMLResponse("<h2>403 Forbidden</h2>", status_code=403)

        last_sent_str = request.session.get("otp_last_sent")
        if last_sent_str:
            elapsed = (datetime.now() - datetime.fromisoformat(last_sent_str)).total_seconds()
            if elapsed < 60:
                wait_sec = int(60 - elapsed)
                return templates.TemplateResponse(
                    request=request,
                    name="2fa.html",
                    context={
                        "request": request,
                        "csrf_token": get_csrf_token(request),
                        "purpose": otp_purpose,
                        "expiry_minutes": SEED_OTP_EXPIRY_MIN,
                        "cooldown_remaining": wait_sec,
                        "error_msg": f"Please wait {wait_sec} seconds before requesting another OTP.",
                        "info_msg": None,
                    },
                )

        fifteen_mins_ago = datetime.now() - timedelta(minutes=15)
        cursor.execute(
            """
            SELECT COUNT(*) FROM otps
            WHERE user_id = %s AND purpose = %s AND created_at > %s
            """,
            (otp_user_id, otp_purpose, fifteen_mins_ago),
        )
        recent_count = cursor.fetchone()[0]

        if recent_count >= 4:
            return templates.TemplateResponse(
                request=request,
                name="2fa.html",
                context={
                    "request": request,
                    "csrf_token": get_csrf_token(request),
                    "purpose": otp_purpose,
                    "expiry_minutes": SEED_OTP_EXPIRY_MIN,
                    "cooldown_remaining": 60,
                    "error_msg": "Maximum limit of 3 OTP resends per 15 minutes reached. Please try again later.",
                    "info_msg": None,
                },
                status_code=429,
            )

        generate_and_send_otp(cursor, request, otp_user_id, otp_username, otp_email, otp_purpose)
        conn.commit()
        request.session["otp_last_sent"] = datetime.now().isoformat()

        return templates.TemplateResponse(
            request=request,
            name="2fa.html",
            context={
                "request": request,
                "csrf_token": get_csrf_token(request),
                "purpose": otp_purpose,
                "expiry_minutes": SEED_OTP_EXPIRY_MIN,
                "cooldown_remaining": 60,
                "error_msg": None,
                "info_msg": "A new 6-digit OTP has been sent to your email (previous code canceled).",
            },
        )
    finally:
        conn.close()


@router.get("/forgot-password")
async def show_forgot_password(request: Request):
    return templates.TemplateResponse(
        request=request,
        name="forgot_password.html",
        context={"request": request, "csrf_token": get_csrf_token(request), "error_msg": None},
    )


@router.post("/forgot-password")
async def process_forgot_password(
    request: Request,
    csrf_token: str = Form(""),
    captcha_input: str = Form(""),
    username: str = Form(...),
    question_col: str = Form(...),
    answer: str = Form(...),
    re_answer: str = Form(...),
):
    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        if not verify_csrf_token(request, csrf_token):
            log_event(cursor, request, "CSRF_REJECTED", username, details="CSRF failed on /forgot-password")
            conn.commit()
            return HTMLResponse("<h2>403 Forbidden</h2>", status_code=403)

        if not verify_captcha(request, captcha_input):
            log_event(cursor, request, "CAPTCHA_FAILED", username, details="Invalid or missing CAPTCHA on /forgot-password")
            conn.commit()
            return templates.TemplateResponse(
                request=request,
                name="forgot_password.html",
                context={"request": request, "csrf_token": get_csrf_token(request), "error_msg": "Invalid CAPTCHA code. Please try again."},
                status_code=400,
            )

        if answer.strip() != re_answer.strip():
            return templates.TemplateResponse(
                request=request,
                name="forgot_password.html",
                context={"request": request, "csrf_token": get_csrf_token(request), "error_msg": "Answers do not match."},
            )

        allowed_cols = ["auth_q1_hash", "auth_q4_hash", "auth_q6_hash"]
        if question_col not in allowed_cols:
            return RedirectResponse(url="/forgot-password", status_code=303)

        log_event(cursor, request, "RESET_REQUESTED", username, details=f"Question selected: {question_col}")

        cursor.execute(f"SELECT id, email, failed_attempts, locked_until, {question_col} FROM users WHERE username = %s", (username,))
        user = cursor.fetchone()

        if user:
            user_id, email, failed_attempts, locked_until, target_hash = user

            if locked_until and datetime.now() < locked_until:
                time_left = max(1, int((locked_until - datetime.now()).total_seconds()))
                conn.commit()
                return templates.TemplateResponse(
                    request=request,
                    name="forgot_password.html",
                    context={"request": request, "csrf_token": get_csrf_token(request), "error_msg": f"Account locked. Try again in {time_left} seconds."},
                )

            if pwd_context.verify(answer.lower().strip(), target_hash):
                generate_and_send_otp(cursor, request, user_id, username, email, "reset")
                conn.commit()
                request.session["otp_user_id"] = user_id
                request.session["otp_username"] = username
                request.session["otp_email"] = email
                request.session["otp_purpose"] = "reset"
                request.session["otp_last_sent"] = datetime.now().isoformat()
                return RedirectResponse(url="/verify-otp", status_code=303)
            else:
                apply_failed_attempt_and_lockout(cursor, request, user_id, username, email, failed_attempts, "Wrong security answer on reset")
                conn.commit()
                return templates.TemplateResponse(
                    request=request,
                    name="forgot_password.html",
                    context={"request": request, "csrf_token": get_csrf_token(request), "error_msg": "Invalid recovery credentials provided."},
                )
        else:
            log_event(cursor, request, "LOGIN_FAILED", username, details="Reset attempt for unknown user")
            conn.commit()
            return templates.TemplateResponse(
                request=request,
                name="forgot_password.html",
                context={"request": request, "csrf_token": get_csrf_token(request), "error_msg": "Invalid recovery credentials provided."},
            )
    finally:
        conn.close()


@router.get("/change-password")
async def show_change_password(request: Request):
    if not request.session.get("reset_verified_user_id"):
        return RedirectResponse(url="/login", status_code=303)

    return templates.TemplateResponse(
        request=request,
        name="change_password.html",
        context={"request": request, "csrf_token": get_csrf_token(request), "error_msg": None, "success_msg": None},
    )


@router.post("/change-password")
async def process_change_password(
    request: Request,
    csrf_token: str = Form(""),
    new_password: str = Form(...),
    confirm_password: str = Form(...),
):
    user_id = request.session.get("reset_verified_user_id")
    username = request.session.get("reset_verified_username", "unknown")
    email = request.session.get("reset_verified_email", "")

    if not user_id:
        return RedirectResponse(url="/login", status_code=303)

    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        if not verify_csrf_token(request, csrf_token):
            log_event(cursor, request, "CSRF_REJECTED", username, user_id=user_id, details="CSRF failed on /change-password")
            conn.commit()
            return HTMLResponse("<h2>403 Forbidden</h2>", status_code=403)

        if new_password != confirm_password:
            return templates.TemplateResponse(
                request=request,
                name="change_password.html",
                context={"request": request, "csrf_token": get_csrf_token(request), "error_msg": "Mismatch Password.", "success_msg": None},
            )

        if not (SEED_MIN_PASSWORD <= len(new_password) <= 64):
            return templates.TemplateResponse(
                request=request,
                name="change_password.html",
                context={"request": request, "csrf_token": get_csrf_token(request), "error_msg": f"Password must be between {SEED_MIN_PASSWORD} and 64 characters.", "success_msg": None},
            )

        if evaluate_password_strength(new_password, SEED_MIN_PASSWORD) == "Weak":
            return templates.TemplateResponse(
                request=request,
                name="change_password.html",
                context={"request": request, "csrf_token": get_csrf_token(request), "error_msg": "Weak password is not accepted.", "success_msg": None},
            )

        cursor.execute(
            """
            SELECT password_hash FROM password_history
            WHERE user_id = %s ORDER BY id DESC LIMIT 3
            """,
            (user_id,),
        )
        recent_hashes = [row[0] for row in cursor.fetchall()]

        cursor.execute("SELECT password_hash FROM users WHERE id = %s", (user_id,))
        curr_hash = cursor.fetchone()
        if curr_hash and curr_hash[0] not in recent_hashes:
            recent_hashes.append(curr_hash[0])

        for old_hash in recent_hashes[:3]:
            if pwd_context.verify(new_password, old_hash):
                return templates.TemplateResponse(
                    request=request,
                    name="change_password.html",
                    context={
                        "request": request,
                        "csrf_token": get_csrf_token(request),
                        "error_msg": "You cannot reuse a recent password.",
                        "success_msg": None,
                    },
                )

        new_hash = pwd_context.hash(new_password)
        cursor.execute("UPDATE users SET password_hash = %s, failed_attempts = 0, locked_until = NULL WHERE id = %s", (new_hash, user_id))
        cursor.execute("INSERT INTO password_history (user_id, password_hash) VALUES (%s, %s)", (user_id, new_hash))
        log_event(cursor, request, "PASSWORD_CHANGED", username, user_id=user_id, details="Password reset completed")

        now_pht = datetime.now().strftime("%Y-%m-%d %I:%M:%S %p PHT")
        client_ip = request.client.host if request.client else "unknown"
        user_agent = request.headers.get("user-agent", "unknown")
        alert_body = (
            f"Hello {username},\n\n"
            f"Your ResQMatch password was changed successfully.\n\n"
            f"- Date and Time: {now_pht}\n"
            f"- IP Address: {client_ip}\n"
            f"- Browser / Device: {user_agent}\n\n"
            f"If this was not you, reset your password now: http://127.0.0.1:8000/forgot-password\n"
        )
        send_system_email(email, "ResQMatch Security Alert: Your password was changed", alert_body)
        log_event(cursor, request, "ALERT_EMAIL_SENT", username, user_id=user_id, details="Password changed alert emailed")
        conn.commit()

        request.session.clear()
        get_csrf_token(request)

        return RedirectResponse(url="/login?success=password_changed", status_code=303)
    finally:
        conn.close()


@router.get("/logout")
async def logout(request: Request):
    is_timeout = request.query_params.get("timeout") == "1"
    request.session.clear()
    if is_timeout:
        return RedirectResponse(url="/login?timeout=1", status_code=303)
    return RedirectResponse(url="/login", status_code=303)