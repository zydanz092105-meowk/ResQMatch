document.addEventListener("DOMContentLoaded", () => {
    const refreshBtn = document.getElementById("refreshCaptchaBtn");
    const captchaImg = document.getElementById("captchaImg");
    const answer = document.getElementById("answer");
    const reAnswer = document.getElementById("re_answer");
    const errReAnswer = document.getElementById("err-re_answer");
    const form = document.getElementById("forgotForm");

    refreshBtn?.addEventListener("click", () => {
        if (captchaImg) captchaImg.src = "/captcha?t=" + new Date().getTime();
    });

    function checkAnswersMatch() {
        if (reAnswer.value && answer.value.trim().toLowerCase() !== reAnswer.value.trim().toLowerCase()) {
            errReAnswer.textContent = "Answers do not match.";
            return false;
        }
        errReAnswer.textContent = "";
        return true;
    }

    answer?.addEventListener("input", checkAnswersMatch);
    reAnswer?.addEventListener("input", checkAnswersMatch);

    form?.addEventListener("submit", (e) => {
        if (answer.value.trim().toLowerCase() !== reAnswer.value.trim().toLowerCase()) {
            errReAnswer.textContent = "Answers do not match.";
            e.preventDefault();
        }
    });
});