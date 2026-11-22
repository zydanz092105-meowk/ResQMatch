import sys
import os
from datetime import datetime, timedelta
import psycopg2

# Import your app's .env-backed database connection (no hardcoded passwords!)
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from app.database import get_db_connection

SEED_IP_BLOCK_LIMIT = 16  # 8 + D2 (D2 = 8)


def run_monitor():
    conn = get_db_connection()
    if not conn:
        print("[ERROR] Could not connect to PostgreSQL database.")
        sys.exit(1)

    cursor = conn.cursor()

    # Philippine Time (UTC+8)
    now_pht = datetime.now()
    twenty_four_hours_ago = now_pht - timedelta(hours=24)
    today_date = now_pht.date()

    print(f"\nIT 107 Monitoring Report  -  {now_pht.strftime('%Y-%m-%d %H:%M PHT')}")

    # Total scanned events in the last 24 hours
    cursor.execute("SELECT COUNT(*) FROM audit_logs WHERE created_at >= %s", (twenty_four_hours_ago,))
    total_scanned = cursor.fetchone()[0]
    print(f"Scanned: {total_scanned:,} events (last 24 hours)\n")

    new_flags = 0
    duplicate_flags = 0

    def write_flag(pattern, target, details, severity="MED"):
        nonlocal new_flags, duplicate_flags
        try:
            cursor.execute("""
                INSERT INTO security_flags (pattern, target, details, severity, flag_date)
                VALUES (%s, %s, %s, %s, %s)
            """, (pattern, target, details, severity, today_date))
            conn.commit()
            new_flags += 1
            print(f"[{severity:<4}] {pattern:<20} {target:<16} {details}")
        except psycopg2.errors.UniqueViolation:
            conn.rollback()
            duplicate_flags += 1

    # ====================================================================
    # PATTERN 1: IP over threshold (>= 16 failures across any usernames in 24h)
    # ====================================================================
    cursor.execute("""
        SELECT ip_address, COUNT(*), COUNT(DISTINCT username)
        FROM audit_logs
        WHERE event_type = 'LOGIN_FAILED' AND created_at >= %s
        GROUP BY ip_address HAVING COUNT(*) >= %s
    """, (twenty_four_hours_ago, SEED_IP_BLOCK_LIMIT))

    for ip, fails, user_count in cursor.fetchall():
        write_flag("IP over threshold", ip, f"{fails} failures across {user_count} username(s)", "HIGH")

    # ====================================================================
    # PATTERN 2: Account targeted (Failures from >= 3 different IPs in 24h)
    # ====================================================================
    cursor.execute("""
        SELECT username, COUNT(DISTINCT ip_address)
        FROM audit_logs
        WHERE event_type = 'LOGIN_FAILED' AND created_at >= %s AND username != ''
        GROUP BY username HAVING COUNT(DISTINCT ip_address) >= 3
    """, (twenty_four_hours_ago,))

    for user, ip_count in cursor.fetchall():
        write_flag("Account targeted", user, f"failures from {ip_count} IPs", "MED")

    # ====================================================================
    # PATTERN 3: OTP guessing (>= 5 OTP_FAILED within any 10-min window in 24h)
    # ====================================================================
    cursor.execute("""
        SELECT username, created_at
        FROM audit_logs
        WHERE event_type = 'OTP_FAILED' AND created_at >= %s AND username != ''
        ORDER BY username, created_at ASC
    """, (twenty_four_hours_ago,))

    otp_by_user = {}
    for uname, ts in cursor.fetchall():
        otp_by_user.setdefault(uname, []).append(ts)

    for uname, timestamps in otp_by_user.items():
        max_in_window = 0
        for i in range(len(timestamps)):
            window_end = timestamps[i] + timedelta(minutes=10)
            count = sum(1 for t in timestamps[i:] if t <= window_end)
            if count > max_in_window:
                max_in_window = count
        if max_in_window >= 5:
            write_flag("OTP guessing", uname, f"{max_in_window} wrong OTPs in 10 minutes", "MED")

    # ====================================================================
    # PATTERN 4: Off-hours log-in (LOGIN_SUCCESS between 12:00 AM and 5:00 AM)
    # ====================================================================
    cursor.execute("""
        SELECT username, ip_address, created_at
        FROM audit_logs
        WHERE event_type = 'LOGIN_SUCCESS' AND created_at >= %s
    """, (twenty_four_hours_ago,))

    for user, ip, created_at in cursor.fetchall():
        if 0 <= created_at.hour < 5:
            write_flag("Off-hours log-in", user, f"Login at {created_at.strftime('%I:%M %p')} from {ip}", "LOW")

    print(f"\nNew flags written: {new_flags}      Already flagged today: {duplicate_flags}\n")
    conn.close()


if __name__ == "__main__":
    run_monitor()