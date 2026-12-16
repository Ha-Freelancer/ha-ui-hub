// Only hosted HTTPS websites show the Stripe sandbox storefront.
const hostedCheckout = window.location.protocol === "https:";
const starterSection = document.querySelector("#starter");
if (hostedCheckout) {
  starterSection.hidden = false;
  if (window.HA_CHECKOUT?.downloadsEnabled === true &&
      window.location.origin === window.HA_CHECKOUT.siteOrigin) {
    document.querySelector("#starter-notice").textContent =
      "Use your checkout email to access your verified sandbox download.";
  }
} else {
  document.querySelector("#payment-options").hidden = false;
}

const review = document.querySelector(".plan-review");
const title = document.querySelector("#review-title");
const price = review.querySelector(".review-price");
const description = review.querySelector(".review-description");
const downloads = document.querySelector("#review-downloads");
const reviewPayment = document.querySelector("#review-payment");
let checkoutPlan = "";

const files = {
  trial: [
    ["Download HTML file", "ha-ui-hub-trial.html"],
    ["Download Free Trial ZIP", "ha-ui-hub-free-trial.zip"],
  ],
  pro: [["Download Pro sample files", "ha-ui-hub-pro-tailwind.zip"]],
  max: [["Download Max design files", "ha-ui-hub-max-design.zip"]],
};

for (const button of document.querySelectorAll("[data-review]")) {
  button.addEventListener("click", () => {
    const card = button.closest("[data-plan]");
    const plan = card.dataset.plan;
    const name = card.querySelector("h2").textContent;
    title.textContent = plan === "trial" ? "Free Trial files" : "Review " + name;
    price.textContent = card.querySelector(".plan-price").textContent;
    description.textContent = plan === "trial" ? "Choose a file to save." : "Demo checkout. No payment has been taken.";
    checkoutPlan = name + " · " + price.textContent;
    reviewPayment.hidden = plan === "trial" || hostedCheckout;
    downloads.replaceChildren(...files[plan].map(([label, file]) => {
      const link = document.createElement("a");
      link.href = "downloads/" + file;
      link.textContent = label;
      link.download = file;
      return link;
    }));
    review.showModal();
  });
}

const paymentHeading = document.querySelector("#payment-title");
const planSelection = document.querySelector("#selected-payment-plan");
const paymentForm = document.querySelector(".payment-form");
const methods = [...document.querySelectorAll('input[name="payment-method"]')];
const fields = [...paymentForm.querySelectorAll(".payment-field")].map((group) => ({
  group,
  input: group.querySelector("input"),
  error: group.querySelector(".payment-error"),
}));
const wallet = paymentForm.querySelector(".payment-wallet");
const paymentSubmit = paymentForm.querySelector(".payment-submit");
const paymentResult = paymentForm.querySelector(".payment-result");
const cvv = document.querySelector("#payment-cvv");
const cvvToggle = document.querySelector("#payment-cvv-toggle");

function paymentMethod() {
  return methods.find((method) => method.checked).value;
}

function showCode(visible) {
  cvv.type = visible ? "text" : "password";
  cvvToggle.setAttribute("aria-pressed", String(visible));
  cvvToggle.setAttribute("aria-label", visible ? "Hide CVV" : "Show CVV");
}

function showError(field, text) {
  field.error.textContent = text;
  field.error.hidden = !text;
  if (text) {
    field.input.setAttribute("aria-invalid", "true");
    field.input.setAttribute("aria-describedby", field.error.id);
  } else {
    field.input.removeAttribute("aria-invalid");
    field.input.removeAttribute("aria-describedby");
  }
}

function clearPaymentFields() {
  for (const field of fields) {
    field.input.value = "";
    showError(field, "");
  }
  showCode(false);
  paymentResult.hidden = true;
}

function updatePaymentMethod() {
  const method = paymentMethod();
  const usesFields = method === "Bank card" || method === "Online banking";
  clearPaymentFields();
  for (const field of fields) {
    const kind = field.group.dataset.method;
    const visible = kind === method || (kind === "any" && usesFields);
    field.group.hidden = !visible;
    field.input.disabled = !visible;
  }
  wallet.hidden = usesFields;
  wallet.textContent = usesFields ? "" : "Preview the " + method + " selection.";
  paymentSubmit.textContent = "Continue with " + method;
}

const numericFields = {
  "payment-card": [/^[0-9]{12,19}$/, "Enter a sample card number with 12 to 19 digits."],
  "payment-account": [/^[0-9]{8}$/, "Enter an 8-digit sample account number."],
  "payment-sort": [/^[0-9]{6}$/, "Enter a 6-digit sample sort code."],
  "payment-cvv": [/^[0-9]{3,4}$/, "Enter a 3- or 4-digit sample CVV."],
};

function validate(input) {
  const text = input.value.trim();
  if (!text) return input.placeholder + ".";
  const rule = numericFields[input.id];
  if (!rule) return "";
  const digits = input.id === "payment-cvv" ? text : text.replace(/[ -]/g, "");
  return rule[0].test(digits) ? "" : rule[1];
}

for (const method of methods) method.addEventListener("change", updatePaymentMethod);
for (const field of fields) {
  field.input.addEventListener("input", () => {
    showError(field, "");
    paymentResult.hidden = true;
  });
}
cvvToggle.addEventListener("click", () => showCode(cvv.type === "password"));

reviewPayment.addEventListener("click", () => {
  clearPaymentFields();
  planSelection.textContent = checkoutPlan;
  planSelection.hidden = false;
  review.close();
  paymentHeading.focus();
});

paymentForm.addEventListener("submit", (event) => {
  event.preventDefault();
  let firstError;
  for (const field of fields) {
    if (field.input.disabled) continue;
    const error = validate(field.input);
    showError(field, error);
    if (error && !firstError) firstError = field.input;
  }
  if (firstError) {
    paymentResult.hidden = true;
    firstError.focus();
  } else {
    clearPaymentFields();
    paymentResult.textContent = "Payment preview complete. No payment was taken.";
    paymentResult.hidden = false;
  }
});

window.addEventListener("pagehide", clearPaymentFields);
updatePaymentMethod();
paymentSubmit.disabled = false;
