const buttonResult = document.querySelector("#button-result");
document.querySelectorAll("[data-action]").forEach((button) => {
  button.addEventListener("click", () => {
    buttonResult.textContent = `${button.dataset.action} button selected.`;
  });
});

const favouriteButton = document.querySelector("#favourite-button");
favouriteButton.addEventListener("click", () => {
  const active = favouriteButton.getAttribute("aria-pressed") === "false";
  favouriteButton.setAttribute("aria-pressed", String(active));
  buttonResult.textContent = active ? "Favourite on." : "Favourite off.";
});

const loadingButton = document.querySelector("#loading-button");
loadingButton.addEventListener("click", () => {
  loadingButton.disabled = true;
  loadingButton.textContent = "Loading";
  buttonResult.textContent = "Loading example started.";
  setTimeout(() => {
    loadingButton.disabled = false;
    loadingButton.textContent = "Try loading";
    buttonResult.textContent = "Loading example finished.";
  }, 700);
});

const email = document.querySelector("#demo-email");
const emailError = document.querySelector("#email-error");
email.addEventListener("input", () => {
  const [local, domain, ...extra] = email.value.split("@");
  const invalid = email.value !== "" && (!email.validity.valid || !local || !domain?.includes(".") || extra.length > 0);
  email.setAttribute("aria-invalid", String(invalid));
  emailError.hidden = !invalid;
});

const accountResult = document.querySelector("#account-result");
document.querySelectorAll("[data-account]").forEach((button) => {
  button.addEventListener("click", () => {
    accountResult.textContent = `${button.dataset.account} demo selected.`;
  });
});

const sidebar = document.querySelector("#demo-sidebar");
const sidebarToggle = document.querySelector("#sidebar-toggle");
sidebarToggle.addEventListener("click", () => {
  sidebar.hidden = !sidebar.hidden;
  sidebarToggle.setAttribute("aria-expanded", String(!sidebar.hidden));
});

const routes = document.querySelectorAll("[data-route]");
const preview = document.querySelector("#route-preview");
routes.forEach((button) => {
  button.addEventListener("click", () => {
    const destination = button.dataset.route;
    routes.forEach((route) => {
      if (route.dataset.route === destination) {
        route.setAttribute("aria-current", "page");
      } else {
        route.removeAttribute("aria-current");
      }
    });
    const menu = button.closest("details");
    if (menu) {
      menu.open = false;
      menu.querySelector("summary").focus();
    }
    preview.textContent = `Showing ${destination}`;
  });
});

const chatForm = document.querySelector("#chat-form");
const chatLog = document.querySelector("#chat-log");
const messageInput = document.querySelector("#message-input");
const sendButton = document.querySelector("#send-button");
messageInput.addEventListener("input", () => {
  sendButton.disabled = !messageInput.value.trim();
});
chatForm.addEventListener("submit", (event) => {
  event.preventDefault();
  const text = messageInput.value.trim();
  if (!text) return;
  const item = document.createElement("li");
  item.className = "message outgoing";
  item.textContent = text;
  chatLog.append(item);
  chatLog.scrollTop = chatLog.scrollHeight;
  messageInput.value = "";
  sendButton.disabled = true;
  messageInput.focus();
});
