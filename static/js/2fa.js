document.addEventListener("DOMContentLoaded", () => {
    const resendBtn = document.getElementById("resendBtn");
    const cdSpan = document.getElementById("cooldownTimer");
    let cd = parseInt(resendBtn?.dataset.cooldown || "0", 10);

    if (cd > 0 && resendBtn) {
        const timer = setInterval(() => {
            cd--;
            if (cd <= 0) {
                clearInterval(timer);
                resendBtn.disabled = false;
                resendBtn.textContent = "Resend OTP";
            } else if (cdSpan) {
                cdSpan.textContent = cd;
            }
        }, 1000);
    }
});