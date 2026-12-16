"use strict";

// This is a publishable client key, not a secret or service-role key.
const authOrigin = "https://acqhgdnzzjnhqupvdbad.supabase.co";
const publishableKey = "sb_publishable_f08TU7nAgJQtqvgK7N_rLA_7kv3jPb-";
const callbackUrl = "https://ha-freelancer.github.io/ha-ui-hub/verify-email.html";

const form = document.getElementById("verify-form");
const heading = document.getElementById("verify-heading");
const intro = document.getElementById("verify-intro");
const status = document.getElementById("verify-status");
const emailInput = document.getElementById("verify-email");
const send = document.getElementById("verify-send");

function message(text, kind = "") {
  status.textContent = text;
  status.className = kind === "error" ? "field-message" : kind === "success" ? "account-result" : "account-intro";
}

async function authRequest(path, options = {}) {
  const response = await fetch(authOrigin + "/auth/v1" + path, {
    ...options,
    headers: { apikey: publishableKey, ...options.headers },
    credentials: "omit",
    cache: "no-store",
    referrerPolicy: "no-referrer"
  });
  if (!response.ok) {
    const error = new Error("Authentication request failed.");
    error.status = response.status;
    throw error;
  }
  return response;
}

async function verifyReturnedLink() {
  const fragment = new URLSearchParams(location.hash.slice(1));
  const query = new URLSearchParams(location.search);
  const token = fragment.get("access_token");
  const hasError = fragment.has("error") || fragment.has("error_code") || query.has("error") || query.has("error_code");
  // Remove authentication credentials from the visible address immediately; never store or log them.
  if (location.hash || location.search) history.replaceState(null, "", location.pathname);
  if (hasError || (fragment.has("type") && !token) || query.has("code")) {
    message("This verification link is invalid or expired. Request a new link.", "error");
    return;
  }
  if (!token) return;
  send.disabled = true;
  message("Checking your verification link…");
  try {
    const res = await authRequest("/user", { headers: { Authorization: "Bearer " + token } });
    const user = await res.json();
    if (!user.id || !user.email || !user.email_confirmed_at || !Number.isFinite(Date.parse(user.email_confirmed_at))) {
      message("Your email address has not been confirmed. Request a new verification link.", "error");
      return;
    }
    heading.textContent = "Email verified";
    intro.hidden = true;
    form.hidden = true;
    message("Your email address is confirmed successfully. ✅", "success");
  } catch {
    message("This verification link could not be confirmed. Request a new link.", "error");
  } finally {
    send.disabled = false;
  }
}

form.addEventListener("submit", async (event) => {
  event.preventDefault();
  if (send.disabled || !form.reportValidity()) return;
  send.disabled = true;
  message("Requesting your verification link…");
  try {
    await authRequest("/otp?redirect_to=" + encodeURIComponent(callbackUrl), {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ email: emailInput.value.trim(), create_user: true })
    });
    message("If delivery is available, check your inbox and spam folder for your verification link.", "success");
  } catch (error) {
    message(error.status === 429
      ? "Please wait before requesting another link."
      : "Unable to request a verification email. Please try again or contact support.", "error");
  } finally {
    send.disabled = false;
  }
});

// Do not send real emails from an offline/native demo, cloning host or unapproved origin.
if (location.origin + location.pathname !== callbackUrl) {
  message("Email verification is available only on the published Ha UI Hub website.", "error");
} else {
  send.disabled = false;
  void verifyReturnedLink();
}
