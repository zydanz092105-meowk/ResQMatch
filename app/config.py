import os
import logging
from pathlib import Path
from dotenv import load_dotenv
from passlib.context import CryptContext
from fastapi.templating import Jinja2Templates

load_dotenv()

BASE_DIR = Path(__file__).resolve().parent.parent
LOG_DIR = BASE_DIR / "logs"
LOG_DIR.mkdir(exist_ok=True)

error_logger = logging.getLogger("resqmatch_errors")
error_logger.setLevel(logging.ERROR)
if not error_logger.handlers:
    file_handler = logging.FileHandler(LOG_DIR / "error.log", encoding="utf-8")
    file_handler.setFormatter(logging.Formatter("%(asctime)s [%(levelname)s] %(message)s"))
    error_logger.addHandler(file_handler)

# =====================================================================
# SEED CONFIGURATION (Student No: 241-01038 -> D1 = 3, D2 = 8)
# =====================================================================
SEED_MIN_USERNAME = 6
SEED_MAX_USERNAME = 19
SEED_MIN_PASSWORD = 8
SEED_MAX_NAME_LEN = 28
SEED_FORGOT_PW_TRIG = 3
SEED_LOCKOUT_T1 = 18
SEED_LOCKOUT_T2 = 36
SEED_LOCKOUT_T3 = 72
SEED_OTP_EXPIRY_MIN = 5
SEED_IDLE_TIMEOUT_MIN = 8
SEED_IP_BLOCK_LIMIT = 16

# =====================================================================
# SMTP & SECRET CONFIGURATION
# =====================================================================
SMTP_SERVER = os.getenv("SMTP_SERVER", "smtp.gmail.com")
SMTP_PORT = int(os.getenv("SMTP_PORT", "587"))
SMTP_EMAIL = os.getenv("SMTP_EMAIL", "")
SMTP_APP_PASSWORD = os.getenv("SMTP_PASSWORD", "")

SESSION_SECRET_KEY = os.getenv("SESSION_SECRET_KEY")
if not SESSION_SECRET_KEY:
    raise RuntimeError("Missing SESSION_SECRET_KEY in .env file.")

_aes_key_raw = os.getenv("AES_KEY")
if not _aes_key_raw or len(_aes_key_raw.encode("utf-8")) != 32:
    raise RuntimeError("AES_KEY must be set in .env and be exactly 32 bytes long.")
AES_KEY = _aes_key_raw.encode("utf-8")

templates = Jinja2Templates(directory="templates")
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")