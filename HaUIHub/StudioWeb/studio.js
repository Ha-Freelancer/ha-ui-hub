const specimenInput = document.querySelector("#specimen-input");
const specimenText = document.querySelector("#specimen-text");
const defaultSpecimen = specimenText.textContent;

specimenInput.addEventListener("input", () => {
  specimenText.textContent = specimenInput.value.trim() || defaultSpecimen;
});

const copyStatus = document.querySelector("#copy-status");

function copyFallback(value) {
  const field = document.createElement("textarea");
  const previousFocus = document.activeElement;
  field.value = value;
  field.readOnly = true;
  field.style.position = "fixed";
  field.style.opacity = "0";
  document.body.append(field);
  try {
    field.select();
    return document.execCommand("copy");
  } finally {
    field.remove();
    previousFocus?.focus({ preventScroll: true });
  }
}

async function copyColour(value) {
  try {
    if (navigator.clipboard) {
      await navigator.clipboard.writeText(value);
      return true;
    }
  } catch {
    // Some local web views require copying from a selected text field.
  }
  try {
    return copyFallback(value);
  } catch {
    return false;
  }
}

document.querySelectorAll("[data-hex]").forEach((button) => {
  button.addEventListener("click", async () => {
    const value = button.dataset.hex;
    const copied = await copyColour(value);
    copyStatus.textContent = copied ? `Copied ${value}` : `Hex value: ${value}`;
  });
});

const liftToggle = document.querySelector("#lift-toggle");
const shadowSample = document.querySelector("#shadow-sample");
const shadowState = document.querySelector("#shadow-state");

liftToggle.addEventListener("click", () => {
  const lifted = liftToggle.getAttribute("aria-pressed") === "false";
  liftToggle.setAttribute("aria-pressed", String(lifted));
  shadowSample.classList.toggle("lifted", lifted);
  shadowState.textContent = lifted
    ? "Lifted · 12% opacity per layer"
    : "Resting · 6% opacity per layer";
});
