document.addEventListener("DOMContentLoaded", () => {
    // Coordinates for Cabadbaran, Agusan del Norte: 9.1236° N, 125.5342° E
    const WEATHER_URL = "https://api.open-meteo.com/v1/forecast?latitude=9.1236&longitude=125.5342&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max&timezone=Asia%2FManila&forecast_days=5";

    function decodeWMO(code) {
        const codes = {
            0: "Clear Sky ☀️", 1: "Mainly Clear 🌤️", 2: "Partly Cloudy ⛅", 3: "Overcast ☁️",
            45: "Foggy 🌫️", 51: "Light Drizzle 🌦️", 53: "Moderate Drizzle 🌦️", 55: "Dense Drizzle 🌧️",
            61: "Slight Rain 🌧️", 63: "Moderate Rain 🌧️", 65: "Heavy Rain ⛈️",
            80: "Rain Showers 🌦️", 81: "Mod. Showers 🌧️", 82: "Violent Showers ⛈️",
            95: "Thunderstorm ⚡", 96: "Thunderstorm & Hail ⛈️", 99: "Severe Thunderstorm ⛈️"
        };
        return codes[code] || "Variable Weather 🌤️";
    }

    fetch(WEATHER_URL)
        .then(res => {
            if (!res.ok) throw new Error("Network response blocked");
            return res.json();
        })
        .then(data => {
            const cur = data.current;
            document.getElementById("current-temp").textContent = Math.round(cur.temperature_2m) + "°C";
            document.getElementById("current-desc").textContent = decodeWMO(cur.weather_code);
            document.getElementById("current-wind").textContent = `Wind: ${cur.wind_speed_10m} km/h | Humidity: ${cur.relative_humidity_2m}%`;
            document.getElementById("weather-updated").textContent = "Live Open-Meteo Feed (9.12°N, 125.53°E)";

            const daily = data.daily;
            const container = document.getElementById("forecast-container");
            container.innerHTML = "";

            for (let i = 0; i < daily.time.length; i++) {
                const dateObj = new Date(daily.time[i]);
                const dayName = dateObj.toLocaleDateString("en-US", { weekday: "short", month: "short", day: "numeric" });
                const maxT = Math.round(daily.temperature_2m_max[i]);
                const minT = Math.round(daily.temperature_2m_min[i]);
                const rainProb = (daily.precipitation_probability_max && daily.precipitation_probability_max[i]) || 0;
                const desc = decodeWMO(daily.weather_code[i]);

                container.innerHTML += `
                    <div class="col-6 col-sm">
                        <div class="p-2 border rounded bg-light h-100">
                            <div class="fw-bold small">${dayName}</div>
                            <div class="my-1 small">${desc}</div>
                            <div class="fw-semibold text-danger">${maxT}°C <span class="text-muted fw-normal">/ ${minT}°C</span></div>
                            <div class="text-primary small">💧 ${rainProb}% rain</div>
                        </div>
                    </div>
                `;
            }
        })
        .catch(err => {
            console.error("Weather fetch failed:", err);
            document.getElementById("current-desc").textContent = "Weather offline";
            document.getElementById("weather-updated").textContent = "Connection blocked by network or extension";
            document.getElementById("forecast-container").innerHTML = '<div class="col"><div class="p-2 border rounded bg-light text-danger">Unable to load forecast data.</div></div>';
        });
});