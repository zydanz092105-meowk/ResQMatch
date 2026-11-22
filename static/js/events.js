document.addEventListener("DOMContentLoaded", () => {
    const now = new Date();
    now.setMinutes(now.getMinutes() - now.getTimezoneOffset());
    const minDateTime = now.toISOString().slice(0, 16);

    document.querySelectorAll(".future-date-only").forEach(input => {
        input.min = minDateTime;
    });

    const createStart = document.getElementById("createStartInput");
    const createEnd = document.getElementById("createEndInput");
    const createDeadline = document.getElementById("createDeadlineInput");

    if (createStart) {
        createStart.addEventListener("change", () => {
            if (createStart.value) {
                if (createEnd) createEnd.min = createStart.value;
                if (createDeadline) createDeadline.max = createStart.value;
            }
        });
    }

    const createToggle = document.getElementById("createMultiDayToggle");
    if (createToggle) {
        createToggle.addEventListener("change", () => {
            const startLabel = document.getElementById("createStartLabel");
            const endWrapper = document.getElementById("createEndWrapper");
            if (createToggle.checked) {
                startLabel.innerHTML = 'From (Start Date & Time)<span class="text-danger">*</span>';
                endWrapper.classList.remove("d-none");
                if (createEnd) createEnd.required = true;
            } else {
                startLabel.innerHTML = 'Event Date & Time<span class="text-danger">*</span>';
                endWrapper.classList.add("d-none");
                if (createEnd) {
                    createEnd.required = false;
                    createEnd.value = "";
                }
            }
        });
    }

    document.querySelectorAll(".edit-multiday-toggle").forEach(toggle => {
        toggle.addEventListener("change", () => {
            const evId = toggle.dataset.eventId;
            const startLabel = document.getElementById("editStartLabel" + evId);
            const endWrapper = document.getElementById("editEndWrapper" + evId);
            const endInput = document.getElementById("editEndInput" + evId);

            if (toggle.checked) {
                startLabel.textContent = "From (Start Date & Time)";
                endWrapper.classList.remove("d-none");
                if (endInput) endInput.required = true;
            } else {
                startLabel.textContent = "Event Date & Time";
                endWrapper.classList.add("d-none");
                if (endInput) {
                    endInput.required = false;
                    endInput.value = "";
                }
            }
        });
    });

    document.querySelectorAll(".delete-event-form").forEach(form => {
        form.addEventListener("submit", (e) => {
            if (!confirm("⚠️ Are you sure you want to completely delete this event? This action cannot be undone.")) {
                e.preventDefault();
            }
        });
    });
});