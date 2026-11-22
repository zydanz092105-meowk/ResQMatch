// Strict HTML escaping to prevent XSS from attacker-controlled log values
function escapeHtml(str) {
    if (str === null || str === undefined) return "";
    return String(str)
        .replace(/&/g, "&amp;")
        .replace(/</g, "&lt;")
        .replace(/>/g, "&gt;")
        .replace(/"/g, "&quot;")
        .replace(/'/g, "&#039;");
}

document.addEventListener("DOMContentLoaded", () => {
    const canvas = document.getElementById("hourlyChart");
    const initialLabels = JSON.parse(canvas.dataset.labels || "[]");
    const initialCounts = JSON.parse(canvas.dataset.counts || "[]");

    const ctx = canvas.getContext("2d");
    const hourlyChart = new Chart(ctx, {
        type: "bar",
        data: {
            labels: initialLabels,
            datasets: [{
                label: "Failed Log-ins",
                data: initialCounts,
                backgroundColor: "#dc3545",
                borderRadius: 4
            }]
        },
        options: {
            responsive: true,
            plugins: { legend: { display: false } },
            scales: {
                y: { beginAtZero: true, ticks: { precision: 0 } }
            }
        }
    });

    async function fetchMonitorData() {
        const params = new URLSearchParams();
        const df = document.getElementById("filterDateFrom").value;
        const dt = document.getElementById("filterDateTo").value;
        const et = document.getElementById("filterEventType").value;
        const un = document.getElementById("filterUsername").value.trim();
        const ip = document.getElementById("filterIp").value.trim();

        if (df) params.append("date_from", df);
        if (dt) params.append("date_to", dt);
        if (et) params.append("event_type", et);
        if (un) params.append("username", un);
        if (ip) params.append("ip", ip);

        try {
            const res = await fetch("/api/admin/monitor-data?" + params.toString());
            if (!res.ok) return;
            const data = await res.json();

            document.getElementById("statSuccess").textContent = data.stats.success;
            document.getElementById("statFailed").textContent = data.stats.failed;
            document.getElementById("statLocked").textContent = data.stats.locked;
            document.getElementById("statIpBlocked").textContent = data.stats.ip_blocked;
            document.getElementById("statOtp").textContent = `${data.stats.otp_sent} / ${data.stats.otp_failed}`;
            document.getElementById("statAlerts").textContent = data.stats.alerts;

            hourlyChart.data.labels = data.hourly_labels;
            hourlyChart.data.datasets[0].data = data.hourly_counts;
            hourlyChart.update();

            const ipBody = document.getElementById("topIpsBody");
            if (data.top_ips.length === 0) {
                ipBody.innerHTML = '<tr><td colspan="3" class="text-center text-muted py-3">No failed attempts in 24h.</td></tr>';
            } else {
                ipBody.innerHTML = data.top_ips.map(r => `
                    <tr>
                        <td class="fw-semibold">${escapeHtml(r.ip)}</td>
                        <td>${escapeHtml(r.failures)}</td>
                        <td>${r.blocked ? '<span class="badge bg-danger">BLOCKED</span>' : '<span class="text-muted">—</span>'}</td>
                    </tr>
                `).join("");
            }

            const flagsDiv = document.getElementById("flagsContainer");
            if (data.flags.length === 0) {
                flagsDiv.innerHTML = '<p class="text-muted small text-center my-4">No security flags recorded yet.</p>';
            } else {
                flagsDiv.innerHTML = data.flags.map(f => {
                    const cls = f.severity === "HIGH" ? "bg-danger" : (f.severity === "MED" ? "bg-warning text-dark" : "bg-info text-dark");
                    return `
                        <div class="p-2 border-bottom small">
                            <span class="badge ${cls} me-1">${escapeHtml(f.pattern)}</span>
                            <div class="mt-1"><strong>${escapeHtml(f.target)}</strong> — ${escapeHtml(f.details)}</div>
                            <small class="text-muted">${escapeHtml(f.time)}</small>
                        </div>
                    `;
                }).join("");
            }

            const evBody = document.getElementById("eventsTableBody");
            if (data.events.length === 0) {
                evBody.innerHTML = '<tr><td colspan="5" class="text-center text-muted py-3">No matching events found.</td></tr>';
            } else {
                evBody.innerHTML = data.events.map(e => `
                    <tr>
                        <td>${escapeHtml(e.time)}</td>
                        <td><span class="badge bg-secondary">${escapeHtml(e.event)}</span></td>
                        <td class="fw-semibold">${escapeHtml(e.username)}</td>
                        <td>${escapeHtml(e.ip)}</td>
                        <td class="text-truncate" style="max-width: 300px;">${escapeHtml(e.browser)}</td>
                    </tr>
                `).join("");
            }

            document.getElementById("lastRefreshed").textContent = new Date().toLocaleTimeString();
        } catch (err) {
            console.error("Auto-refresh failed:", err);
        }
    }

    const filterForm = document.getElementById("filterForm");
    if (filterForm) {
        filterForm.addEventListener("submit", (e) => {
            e.preventDefault();
            fetchMonitorData();
        });
    }

    setInterval(fetchMonitorData, 60000);
});