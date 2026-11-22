// Seeded idle timeout: 8 minutes (480s). Warn 1 minute (60s) before auto-logout.
(function () {
    const TOTAL_IDLE_SECONDS = 8 * 60; // the original is 8 * 60 and the 70 is temporary for testing purposes
    const WARN_BEFORE_SECONDS = 60;
    const KEEP_ALIVE_THROTTLE_MS = 60 * 1000;

    let idleSeconds = 0;
    let warningVisible = false;
    let lastPingTime = Date.now();

    // Inject warning overlay cleanly into any authenticated page
    const overlay = document.createElement("div");
    overlay.id = "idleWarningOverlay";
    overlay.style.cssText =
        "display:none; position:fixed; inset:0; background:rgba(0,0,0,0.6); z-index:9999; align-items:center; justify-content:center;";
    overlay.innerHTML = `
        <div class="card shadow-lg border-0" style="max-width: 420px; width: 90%;">
            <div class="card-header bg-warning text-dark fw-bold">
                Session Expiring Soon
            </div>
            <div class="card-body text-center p-4">
                <p class="mb-2">You have been inactive for 7 minutes.</p>
                <p class="mb-3">You will be automatically logged out in <strong id="idleCountdown" class="text-danger fs-5">60</strong> seconds.</p>
                <div class="d-flex justify-content-center gap-2">
                    <button type="button" id="stayLoggedInBtn" class="btn btn-danger fw-semibold px-4">Stay Logged In</button>
                    <a href="/logout" class="btn btn-outline-secondary">Log Out</a>
                </div>
            </div>
        </div>
    `;
    document.body.appendChild(overlay);

    const countdownEl = document.getElementById("idleCountdown");
    const stayBtn = document.getElementById("stayLoggedInBtn");

    async function pingServer() {
        try {
            const res = await fetch("/api/keep-alive", { credentials: "same-origin" });
            if (res.status === 401) {
                window.location.href = "/login?timeout=1";
                return false;
            }
            lastPingTime = Date.now();
            return true;
        } catch (err) {
            return false;
        }
    }

    function resetActivity() {
        if (warningVisible) return; // Require explicit button click once warning appears
        idleSeconds = 0;
        if (Date.now() - lastPingTime > KEEP_ALIVE_THROTTLE_MS) {
            pingServer();
        }
    }

    stayBtn.addEventListener("click", async () => {
        const alive = await pingServer();
        if (alive) {
            idleSeconds = 0;
            warningVisible = false;
            overlay.style.display = "none";
        }
    });

    ["mousemove", "mousedown", "keydown", "scroll", "touchstart"].forEach((evt) => {
        window.addEventListener(evt, resetActivity, { passive: true });
    });

    setInterval(() => {
        idleSeconds++;
        const remaining = TOTAL_IDLE_SECONDS - idleSeconds;

        if (remaining <= WARN_BEFORE_SECONDS && remaining > 0) {
            if (!warningVisible) {
                warningVisible = true;
                overlay.style.display = "flex";
            }
            countdownEl.textContent = remaining;
        }

        if (remaining <= 0) {
            window.location.href = "/logout?timeout=1";
        }
    }, 1000);
})();