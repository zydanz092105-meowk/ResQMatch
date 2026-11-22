document.addEventListener("DOMContentLoaded", () => {
    const toggleBtn = document.getElementById("toggleLoginPwd");
    const pwdInput = document.getElementById("loginPassword");
    if (toggleBtn && pwdInput) {
        toggleBtn.addEventListener("click", () => {
            if (pwdInput.type === "password") {
                pwdInput.type = "text";
                toggleBtn.textContent = "Hide";
            } else {
                pwdInput.type = "password";
                toggleBtn.textContent = "Show";
            }
        });
    }

    const refreshBtn = document.getElementById("refreshCaptchaBtn");
    const captchaImg = document.getElementById("captchaImg");
    if (refreshBtn && captchaImg) {
        refreshBtn.addEventListener("click", () => {
            captchaImg.src = "/captcha?t=" + new Date().getTime();
        });
    }

    const loginForm = document.getElementById("loginForm");
    let timeLeft = parseInt(loginForm?.dataset.lockout || "0", 10);

    if (timeLeft > 0) {
        const timerElem = document.getElementById("lockout-timer");
        const loginBtn = document.getElementById("loginBtn");
        const registerLink = document.getElementById("registerLink");
        const inputs = document.querySelectorAll("#loginForm input:not([type='hidden'])");

        inputs.forEach(el => { el.disabled = true; });
        if (loginBtn) {
            loginBtn.disabled = true;
            loginBtn.textContent = `Locked (${timeLeft}s)`;
        }
        if (registerLink) {
            registerLink.classList.add("disabled");
            registerLink.setAttribute("aria-disabled", "true");
            registerLink.setAttribute("tabindex", "-1");
            registerLink.style.pointerEvents = "none";
        }

        const countdown = setInterval(() => {
            timeLeft--;
            if (timerElem) timerElem.textContent = timeLeft;
            if (loginBtn) loginBtn.textContent = `Locked (${timeLeft}s)`;

            if (timeLeft <= 0) {
                clearInterval(countdown);
                inputs.forEach(el => { el.disabled = false; });
                if (loginBtn) {
                    loginBtn.disabled = false;
                    loginBtn.textContent = "Log In";
                }
                if (registerLink) {
                    registerLink.classList.remove("disabled");
                    registerLink.removeAttribute("aria-disabled");
                    registerLink.removeAttribute("tabindex");
                    registerLink.style.pointerEvents = "auto";
                }
                if (timerElem) {
                    timerElem.parentElement.innerHTML = "<span class='text-success fw-bold'>Lockout expired. You may try logging in again.</span>";
                }
            }
        }, 1000);
    }
});