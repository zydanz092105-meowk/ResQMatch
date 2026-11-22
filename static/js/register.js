// Enable wizard mode only when JavaScript is active (guarantees S3 no-JS fallback)
document.body.classList.add("js-enabled");

const stepTitles = {
    1: "Step 1 of 5: Academic Information",
    2: "Step 2 of 5: Personal Information",
    3: "Step 3 of 5: Current Address",
    4: "Step 4 of 5: NSRC DRRM Profile & Contact",
    5: "Step 5 of 5: Account Security & Data Privacy"
};

let usernameAvailable = true;
let usernameTimer = null;

function setErr(fieldId, msg) {
    const el = document.getElementById("err-" + fieldId);
    if (el) el.textContent = msg || "";
    return !msg;
}

function showStep(stepNum) {
    document.querySelectorAll(".step-pane").forEach(p => p.classList.remove("active"));
    const target = document.getElementById("step-" + stepNum);
    if (target) target.classList.add("active");
    document.getElementById("stepTitle").textContent = stepTitles[stepNum];
    document.getElementById("stepBadge").textContent = stepNum + " / 5";
    document.getElementById("stepProgress").style.width = (stepNum * 20) + "%";
    window.scrollTo({ top: 0, behavior: "smooth" });
}

function toggleExtOther() {
    const sel = document.getElementById("name_extension").value;
    const inp = document.getElementById("name_extension_other");
    if (sel === "Other") {
        inp.classList.remove("d-none");
    } else {
        inp.classList.add("d-none");
        inp.value = "";
    }
}

function updateAge() {
    const bval = document.getElementById("birthdate").value;
    const ageBox = document.getElementById("age_display");
    if (!bval) { ageBox.value = ""; return null; }
    const bdate = new Date(bval + "T00:00:00");
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    if (bdate > today) {
        ageBox.value = "Invalid";
        setErr("birthdate", "Birthdate cannot be in the future.");
        return -1;
    }
    let age = today.getFullYear() - bdate.getFullYear();
    const m = today.getMonth() - bdate.getMonth();
    if (m < 0 || (m === 0 && today.getDate() < bdate.getDate())) age--;
    ageBox.value = age;
    if (age < 18) {
        setErr("birthdate", "You must be at least 18 years old to register.");
    } else {
        setErr("birthdate", "");
    }
    return age;
}

function validateNameClient(val, label, required) {
    const v = val.trim();
    if (!v) return required ? `${label} is required.` : "";
    if (/\d/.test(v)) return `Numbers are not allowed in ${label}.`;
    if (!/^[A-Za-z ]+$/.test(v)) return `Special characters are not allowed in ${label}.`;
    if (v.includes("  ")) return "Double space is not allowed.";
    const minLen = required ? 2 : 1;
    if (v.length < minLen) return `${label} must be at least ${minLen} character(s).`;
    if (v.length > 28) return `${label} cannot exceed 28 characters.`;
    const compact = v.replace(/ /g, "");
    if (compact.length > 1 && compact === compact.toUpperCase()) return "Do not use all capital letters.";
    if (/([a-zA-Z])\1\1/i.test(v)) return "Three consecutive identical letters are not allowed.";
    const words = v.split(" ");
    const titleOk = words.every(w => w.length > 0 && w[0] === w[0].toUpperCase() && w.slice(1) === w.slice(1).toLowerCase());
    if (!titleOk) return "First letter of your name must be capital.";
    return "";
}

function validateTitlePlaceClient(val, label) {
    const v = val.trim();
    if (!v) return `${label} is required.`;
    if (v.includes("  ")) return "Double space is not allowed.";
    if (!/^[A-Za-z ]+$/.test(v)) return `${label} may contain letters and spaces only.`;
    if (v.length < 2 || v.length > 50) return `${label} must be between 2 and 50 characters.`;
    const minorWords = new Set(["del", "de", "ng", "sa", "of", "and"]);
    const words = v.split(" ");
    const titleOk = words.every((w, idx) => {
        if (!w.length) return true;
        if (idx > 0 && minorWords.has(w.toLowerCase()) && w === w.toLowerCase()) return true;
        return w[0] === w[0].toUpperCase() && w.slice(1) === w.slice(1).toLowerCase();
    });
    if (!titleOk) return `${label} must be in Title Case.`;
    return "";
}

function validateAuthAnswerClient(val, label) {
    const v = val.trim();
    if (!v) return `${label} is required.`;
    if (v.includes("  ")) return "Double space is not allowed.";
    if (!/^[A-Za-z ]+$/.test(v)) return `${label} may contain letters and spaces only.`;
    if (v.length < 2 || v.length > 50) return `${label} must be between 2 and 50 characters.`;
    return "";
}

function evaluateStrength(pwd) {
    if (pwd.length < 8) return "Weak";
    let score = 0;
    if (/[a-z]/.test(pwd)) score++;
    if (/[A-Z]/.test(pwd)) score++;
    if (/\d/.test(pwd)) score++;
    if (/[^A-Za-z0-9]/.test(pwd)) score++;
    if (score >= 3 && pwd.length >= 10) return "Strong";
    if (score >= 2) return "Medium";
    return "Weak";
}

function checkPasswordStrength() {
    const pwd = document.getElementById("regPassword").value;
    const bar = document.getElementById("pwdStrengthBar");
    const txt = document.getElementById("pwdStrengthText");
    if (!pwd) {
        bar.style.width = "0%";
        bar.className = "progress-bar";
        txt.textContent = "Strength: — (8–64 chars; Weak cannot submit)";
        return "Weak";
    }
    const level = evaluateStrength(pwd);
    if (level === "Weak") {
        bar.style.width = "33%";
        bar.className = "progress-bar bg-danger";
        txt.innerHTML = 'Strength: <strong class="text-danger">Weak</strong> (Cannot submit)';
    } else if (level === "Medium") {
        bar.style.width = "66%";
        bar.className = "progress-bar bg-warning";
        txt.innerHTML = 'Strength: <strong class="text-warning">Medium</strong>';
    } else {
        bar.style.width = "100%";
        bar.className = "progress-bar bg-success";
        txt.innerHTML = 'Strength: <strong class="text-success">Strong</strong>';
    }
    return level;
}

function checkPasswordMatch() {
    const p1 = document.getElementById("regPassword").value;
    const p2 = document.getElementById("regConfirmPassword").value;
    if (p2 && p1 !== p2) {
        setErr("confirm_password", "Passwords do not match.");
        return false;
    }
    setErr("confirm_password", "");
    return true;
}

function scheduleUsernameCheck() {
    clearTimeout(usernameTimer);
    const uname = document.getElementById("username").value.trim();
    const statusDiv = document.getElementById("username-status");
    setErr("username", "");
    if (!uname) {
        statusDiv.textContent = "";
        usernameAvailable = false;
        return;
    }
    statusDiv.className = "small mt-1 text-muted";
    statusDiv.textContent = "Checking availability...";
    usernameTimer = setTimeout(async () => {
        try {
            const res = await fetch("/api/check-username?username=" + encodeURIComponent(uname));
            const data = await res.json();
            usernameAvailable = Boolean(data.available);
            statusDiv.className = data.available ? "field-ok" : "field-error";
            statusDiv.textContent = data.message;
        } catch (e) {
            statusDiv.textContent = "";
        }
    }, 350);
}

function validateStep(stepNum) {
    let ok = true;
    if (stepNum === 1) {
        ok &= setErr("department", document.getElementById("department").value.trim() ? "" : "Department / College is required.");
        ok &= setErr("course", document.getElementById("course").value.trim() ? "" : "Course / Degree Program is required.");
        ok &= setErr("year_level", document.getElementById("year_level").value ? "" : "Please select a valid Year Level.");
    } else if (stepNum === 2) {
        const idv = document.getElementById("id_number").value.trim();
        ok &= setErr("id_number", /^\d{4}-\d{4}$/.test(idv) ? "" : "ID Number must follow the format xxxx-xxxx.");
        const age = updateAge();
        if (age === null) ok &= setErr("birthdate", "Birthdate is required.");
        else if (age < 18) ok = false;

        ok &= setErr("first_name", validateNameClient(document.getElementById("first_name").value, "First Name", true));
        ok &= setErr("middle_name", validateNameClient(document.getElementById("middle_name").value, "Middle Name", false));
        ok &= setErr("family_name", validateNameClient(document.getElementById("family_name").value, "Family Name", true));

        const ext = document.getElementById("name_extension").value;
        const extOther = document.getElementById("name_extension_other").value.trim();
        if (ext === "Other" && !extOther) {
            ok &= setErr("name_extension", "Please specify your Name Extension.");
        } else {
            setErr("name_extension", "");
        }
    } else if (stepNum === 3) {
        const ps = document.getElementById("purok_street").value.trim();
        let psErr = "";
        if (!ps) psErr = "Purok / Street is required.";
        else if (ps.includes("  ")) psErr = "Double space is not allowed.";
        else if (!/^[A-Za-z0-9 ]+$/.test(ps)) psErr = "Purok / Street may contain letters, digits, and spaces only.";
        else if (ps.length < 3 || ps.length > 50) psErr = "Purok / Street must be between 3 and 50 characters.";
        ok &= setErr("purok_street", psErr);

        ok &= setErr("barangay", validateTitlePlaceClient(document.getElementById("barangay").value, "Barangay"));
        ok &= setErr("municipality_city", validateTitlePlaceClient(document.getElementById("municipality_city").value, "Municipality / City"));
        ok &= setErr("province", validateTitlePlaceClient(document.getElementById("province").value, "Province"));
        ok &= setErr("country", validateTitlePlaceClient(document.getElementById("country").value, "Country"));

        const zip = document.getElementById("zip_code").value.trim();
        ok &= setErr("zip_code", /^\d{4}$/.test(zip) ? "" : "ZIP Code must be exactly 4 digits.");
    } else if (stepNum === 4) {
        const em = document.getElementById("email").value.trim();
        ok &= setErr("email", (/^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$/.test(em) && !em.includes(" ") && em.length <= 100) ? "" : "Please enter a valid email address.");

        const pc = document.getElementById("personal_contact").value.trim();
        ok &= setErr("personal_contact", /^09\d{9}$/.test(pc) ? "" : "Contact number must be 11 digits and start with 09.");

        const ec = document.getElementById("emergency_contact").value.trim();
        ok &= setErr("emergency_contact", /^09\d{9}$/.test(ec) ? "" : "Emergency contact must be 11 digits and start with 09.");

        const checkedCount = document.querySelectorAll(".skill-cb:checked").length;
        const otherSkill = document.getElementById("otherSkillInput").value.trim();
        ok &= setErr("drrm_skills", (checkedCount > 0 || otherSkill.length > 0) ? "" : "Please select a valid skill from the list.");

        const tdate = document.getElementById("last_training_date").value;
        if (tdate) {
            const td = new Date(tdate + "T00:00:00");
            const today = new Date();
            today.setHours(0, 0, 0, 0);
            ok &= setErr("last_training_date", td > today ? "Training date cannot be in the future." : "");
        } else {
            setErr("last_training_date", "");
        }

        const med = document.getElementById("medical_limitations").value.trim();
        if (med && (!/^[A-Za-z ,]+$/.test(med) || med.length > 100)) {
            ok &= setErr("medical_limitations", "Physical limitations may contain letters, spaces, and commas only.");
        } else {
            setErr("medical_limitations", "");
        }
    } else if (stepNum === 5) {
        const un = document.getElementById("username").value.trim();
        let unErr = "";
        if (!/^[A-Za-z][A-Za-z0-9]*$/.test(un)) unErr = "Username must start with a letter and contain letters and digits only.";
        else if (un.length < 6 || un.length > 19) unErr = "Username must be between 6 and 19 characters.";
        else if (!usernameAvailable) unErr = "This username is already taken.";
        ok &= setErr("username", unErr);

        const pwd = document.getElementById("regPassword").value;
        const strength = checkPasswordStrength();
        let pwdErr = "";
        if (pwd.length < 8 || pwd.length > 64) pwdErr = "Password must be between 8 and 64 characters.";
        else if (strength === "Weak") pwdErr = "Weak password is not accepted. Include mixed case, numbers, or symbols.";
        ok &= setErr("password", pwdErr);

        const cpwd = document.getElementById("regConfirmPassword").value;
        ok &= setErr("confirm_password", (pwd === cpwd && cpwd.length > 0) ? "" : "Passwords do not match.");

        ok &= setErr("auth_q1", validateAuthAnswerClient(document.getElementById("auth_q1").value, "Answer 1"));
        ok &= setErr("auth_q4", validateAuthAnswerClient(document.getElementById("auth_q4").value, "Answer 2"));
        ok &= setErr("auth_q6", validateAuthAnswerClient(document.getElementById("auth_q6").value, "Answer 3"));

        const cap = document.getElementById("captcha_input").value.trim();
        ok &= setErr("captcha_input", cap ? "" : "Please enter the CAPTCHA code.");

        const consent = document.getElementById("privacyConsent").checked;
        ok &= setErr("privacy_consent", consent ? "" : "You must agree to the Privacy Notice to register.");
    }
    return Boolean(ok);
}

document.addEventListener("DOMContentLoaded", () => {
    document.querySelectorAll(".btn-next-step").forEach(btn => {
        btn.addEventListener("click", () => {
            const current = parseInt(btn.dataset.current, 10);
            if (validateStep(current) && current < 5) showStep(current + 1);
        });
    });

    document.querySelectorAll(".btn-prev-step").forEach(btn => {
        btn.addEventListener("click", () => {
            const current = parseInt(btn.dataset.current, 10);
            if (current > 1) showStep(current - 1);
        });
    });

    document.getElementById("birthdate")?.addEventListener("change", updateAge);
    document.getElementById("name_extension")?.addEventListener("change", toggleExtOther);
    document.getElementById("username")?.addEventListener("input", scheduleUsernameCheck);
    document.getElementById("regPassword")?.addEventListener("input", checkPasswordStrength);
    document.getElementById("regConfirmPassword")?.addEventListener("input", checkPasswordMatch);

    document.getElementById("otherSkillInput")?.addEventListener("input", (e) => {
        const toggle = document.getElementById("skillOtherToggle");
        if (toggle) toggle.checked = e.target.value.trim().length > 0;
    });

    document.querySelectorAll(".btn-toggle-pwd").forEach(btn => {
        btn.addEventListener("click", () => {
            const input = document.getElementById(btn.dataset.target);
            if (!input) return;
            if (input.type === "password") {
                input.type = "text";
                btn.textContent = "Hide";
            } else {
                input.type = "password";
                btn.textContent = "Show";
            }
        });
    });

    document.getElementById("refreshCaptchaBtn")?.addEventListener("click", () => {
        const img = document.getElementById("captchaImg");
        if (img) img.src = "/captcha?t=" + new Date().getTime();
    });

    document.getElementById("registerForm")?.addEventListener("submit", (e) => {
        for (let s = 1; s <= 5; s++) {
            if (!validateStep(s)) {
                e.preventDefault();
                showStep(s);
                return;
            }
        }
    });

    // Recalculate age if birthdate was preserved, and jump to first step with server errors
    if (document.getElementById("birthdate")?.value) updateAge();
    const panes = document.querySelectorAll(".step-pane");
    for (const pane of panes) {
        const errs = pane.querySelectorAll(".field-error");
        const hasErr = Array.from(errs).some(el => el.textContent.trim().length > 0);
        if (hasErr) {
            showStep(parseInt(pane.dataset.step, 10));
            break;
        }
    }
});