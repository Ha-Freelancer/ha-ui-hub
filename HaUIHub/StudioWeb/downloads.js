(() => {
  const config = window.HA_CHECKOUT;
  const status = document.querySelector("#download-status");
  const emailForm = document.querySelector("#email-form");
  const otpForm = document.querySelector("#otp-form");
  const getDownload = document.querySelector("#get-download");
  const link = document.querySelector("#download-link");
  let email = "", accessToken = "", expireTimer;
  if (!config?.downloadsEnabled || location.protocol !== "https:" ||
      location.origin !== config.siteOrigin) return;

  const message = (value) => { status.textContent = value; };
  const clearLink = () => {
    clearTimeout(expireTimer);
    link.hidden = true;
    link.removeAttribute("href");
  };
  const request = async (path, body, token) => {
    const headers = { apikey: config.publishableKey, "Content-Type": "application/json" };
    if (token) headers.Authorization = "Bearer " + token;
    const response = await fetch(config.supabaseUrl + path, {
      method: "POST", headers, body: JSON.stringify(body), cache: "no-store",
    });
    const data = await response.json().catch(() => ({}));
    return { ok: response.ok, code: response.status, data };
  };
  emailForm.hidden = false;
  message("Enter the email you used at Stripe checkout.");
  emailForm.addEventListener("submit", async (event) => {
    event.preventDefault();
    const submit = emailForm.querySelector("button[type=submit]");
    submit.disabled = true;
    email = document.querySelector("#checkout-email").value.trim();
    try {
      const result = await request("/auth/v1/otp", { email, create_user: true });
      if (!result.ok) throw new Error();
      emailForm.hidden = true;
      otpForm.hidden = false;
      message("Check your email for the verification code.");
      document.querySelector("#checkout-otp").focus();
    } catch { message("Unable to send the code. Please wait and try again."); }
    finally { submit.disabled = false; }
  });
  document.querySelector("#change-email").addEventListener("click", () => {
    accessToken = "";
    clearLink();
    otpForm.reset();
    otpForm.hidden = true;
    emailForm.hidden = false;
    getDownload.hidden = true;
  });
  otpForm.addEventListener("submit", async (event) => {
    event.preventDefault();
    const submit = otpForm.querySelector("button[type=submit]");
    submit.disabled = true;
    try {
      const result = await request("/auth/v1/verify", {
        email, token: document.querySelector("#checkout-otp").value.trim(), type: "email",
      });
      if (!result.ok || typeof result.data.access_token !== "string") throw new Error();
      accessToken = result.data.access_token;
      otpForm.reset();
      otpForm.hidden = true;
      getDownload.hidden = false;
      message("Email verified. Check your payment to unlock the download.");
      getDownload.focus();
    } catch { message("That verification code could not be confirmed. Try again."); }
    finally { submit.disabled = false; }
  });
  getDownload.addEventListener("click", async () => {
    clearLink();
    getDownload.disabled = true;
    message("Checking your sandbox payment…");
    try {
      const result = await request("/functions/v1/secure-download", {}, accessToken);
      if (result.code === 401) {
        accessToken = "";
        emailForm.hidden = false;
        getDownload.hidden = true;
        message("Your verification expired. Please verify your email again.");
        return;
      }
      if (result.code === 404) {
        message("No eligible paid order found. If you just paid, wait a moment and try again.");
        return;
      }
      if (!result.ok || typeof result.data.url !== "string") {
        message("Secure download is not available yet. Try again later.");
        return;
      }
      const url = new URL(result.data.url);
      if (url.origin !== new URL(config.supabaseUrl).origin ||
          !url.pathname.startsWith("/storage/v1/object/sign/ha-ui-starter-private/")) throw new Error();
      link.href = url.href;
      link.hidden = false;
      message("Payment verified successfully. Your sandbox ZIP is ready for five minutes.");
      expireTimer = setTimeout(() => {
        clearLink();
        message("Your download link expired. Check payment again for a new link.");
      }, 300000);
    } catch { message("Unable to verify payment right now. Please try again."); }
    finally { getDownload.disabled = false; }
  });
  window.addEventListener("pagehide", () => { accessToken = ""; clearLink(); });
})();
