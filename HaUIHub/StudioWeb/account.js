const form = document.querySelector(".account-form");
const submitButton = form.querySelector("button[type=submit]");
const result = form.querySelector(".account-result");
const formFields = [
  ["name", (value) => value.trim() ? "" : "Enter your full name."],
  ["email", (value) => {
    const address = value.trim();
    if (!address) return "Enter your email address.";
    return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(address) ? "" : "Enter a complete email address.";
  }],
  ["password", (value) => value ? "" : "Enter your password."],
].flatMap(([id, validate]) => {
  const input = document.querySelector("#account-" + id);
  return input ? [{ input, validate, message: document.querySelector("#" + id + "-message") }] : [];
});

function showError(field, text) {
  field.message.textContent = text;
  field.message.hidden = !text;
  if (text) {
    field.input.setAttribute("aria-invalid", "true");
    field.input.setAttribute("aria-describedby", field.message.id);
  } else {
    field.input.removeAttribute("aria-invalid");
    field.input.removeAttribute("aria-describedby");
  }
}

for (const field of formFields) {
  field.input.addEventListener("input", () => {
    showError(field, "");
    result.hidden = true;
  });
}

form.addEventListener("submit", (event) => {
  event.preventDefault();
  let firstInvalid;
  for (const field of formFields) {
    const error = field.validate(field.input.value);
    showError(field, error);
    if (error && !firstInvalid) firstInvalid = field.input;
  }

  result.hidden = Boolean(firstInvalid);
  if (firstInvalid) {
    firstInvalid.focus();
  } else {
    result.textContent = "Form validated.";
  }
});
submitButton.disabled = false;
