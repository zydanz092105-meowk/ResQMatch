document.addEventListener("DOMContentLoaded", () => {
    const newPwd = document.getElementById("new_password");
    const confirmPwd = document.getElementById("confirm_password");
    const bar = document.getElementById("pwdStrengthBar");
    const txt = document.getElementById("pwdStrengthText");
    const errNew = document.getElementById("err-new_password");
    const errConfirm = document.getElementById("err-confirm_password");
    const form = document.getElementById("changePwdForm");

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

    function checkMatch() {
        if (confirmPwd.value && newPwd.value !== confirmPwd.value) {
            errConfirm.textContent = "Mismatch Password.";
            return false;
        }
        errConfirm.textContent = "";
        return true;
    }

    function updateStrength() {
        const pwd = newPwd.value;
        if (!pwd) {
            bar.style.width = "0%";
            bar.className = "progress-bar";
            txt.textContent = "Strength: — (Weak cannot be submitted)";
            errNew.textContent = "";
            return "Weak";
        }

        const level = evaluateStrength(pwd);
        if (level === "Weak") {
            bar.style.width = "33%";
            bar.className = "progress-bar bg-danger";
            txt.innerHTML = 'Strength: <strong class="text-danger">Weak</strong> (Cannot be submitted)';
        } else if (level === "Medium") {
            bar.style.width = "66%";
            bar.className = "progress-bar bg-warning";
            txt.innerHTML = 'Strength: <strong class="text-warning">Medium</strong>';
            errNew.textContent = "";
        } else {
            bar.style.width = "100%";
            bar.className = "progress-bar bg-success";
            txt.innerHTML = 'Strength: <strong class="text-success">Strong</strong>';
            errNew.textContent = "";
        }
        checkMatch();
        return level;
    }

    newPwd?.addEventListener("input", updateStrength);
    confirmPwd?.addEventListener("input", checkMatch);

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

    form?.addEventListener("submit", (e) => {
        const p1 = newPwd.value;
        const p2 = confirmPwd.value;
        const strength = updateStrength();
        let valid = true;

        if (p1.length < 8 || p1.length > 64) {
            errNew.textContent = "Password must be between 8 and 64 characters.";
            valid = false;
        } else if (strength === "Weak") {
            errNew.textContent = "Weak password is not accepted.";
            valid = false;
        }

        if (p1 !== p2) {
            errConfirm.textContent = "Mismatch Password.";
            valid = false;
        }

        if (!valid) e.preventDefault();
    });
});