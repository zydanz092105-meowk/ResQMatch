import re
from app.config import SEED_MAX_NAME_LEN


def validate_name_field(value: str, label: str, required: bool = True) -> str:
    val = value.strip()
    if not val:
        return f"{label} is required." if required else ""
    if any(c.isdigit() for c in val):
        return f"Numbers are not allowed in {label}."
    if not re.match(r"^[A-Za-z ]+$", val):
        return f"Special characters are not allowed in {label}."
    if "  " in val:
        return "Double space is not allowed."
    min_len = 1 if not required else 2
    if len(val) < min_len:
        return f"{label} must be at least {min_len} character{'s' if min_len > 1 else ''}."
    if len(val) > SEED_MAX_NAME_LEN:
        return f"{label} cannot exceed {SEED_MAX_NAME_LEN} characters."
    compact = val.replace(" ", "")
    if len(compact) > 1 and compact.isupper():
        return "Do not use all capital letters."
    if re.search(r"([a-zA-Z])\1\1", val, re.IGNORECASE):
        return "Three consecutive identical letters are not allowed."
    words = val.split(" ")
    if not all(w[0].isupper() and (len(w) == 1 or w[1:].islower()) for w in words if w):
        return "First letter of your name must be capital."
    return ""


def validate_title_place(value: str, label: str, min_len: int = 2, max_len: int = 50) -> str:
    val = value.strip()
    if not val:
        return f"{label} is required."
    if "  " in val:
        return "Double space is not allowed."
    if not re.match(r"^[A-Za-z ]+$", val):
        return f"{label} may contain letters and spaces only."
    if not (min_len <= len(val) <= max_len):
        return f"{label} must be between {min_len} and {max_len} characters."
    minor_words = {"del", "de", "ng", "sa", "of", "and"}
    words = val.split(" ")
    for idx, w in enumerate(words):
        if not w:
            continue
        if idx > 0 and w.lower() in minor_words and w.islower():
            continue
        if not (w[0].isupper() and (len(w) == 1 or w[1:].islower())):
            return f"{label} must be in Title Case."
    return ""


def validate_auth_answer(value: str, label: str) -> str:
    val = value.strip()
    if not val:
        return f"{label} is required."
    if "  " in val:
        return "Double space is not allowed."
    if not re.match(r"^[A-Za-z ]+$", val):
        return f"{label} may contain letters and spaces only."
    if not (2 <= len(val) <= 50):
        return f"{label} must be between 2 and 50 characters."
    return ""