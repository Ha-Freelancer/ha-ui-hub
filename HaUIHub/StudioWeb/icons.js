let catalog;
const iconBrowser = document.querySelector(".icon-browser");
const loading = document.querySelector("#icon-loading");
const controls = document.querySelector("#icon-controls");
const setButtons = [...document.querySelectorAll("[data-set]")];
const query = document.querySelector("#icon-query");
const category = document.querySelector("#icon-category");
const grid = document.querySelector("#icon-results");
const count = document.querySelector("#icon-count");
const status = document.querySelector("#icon-status");
const instruction = document.querySelector("#icon-instruction");
const more = document.querySelector("#icon-more");
const pageSize = 48;
let activeSet = "interface";
let visibleCount = 0;
let results = [];

function matches(item, search) {
  if (!search) return true;
  if (item.glyph?.includes(search)) return true;
  const fields = [item.name, item.name.replaceAll("-", " "), item.group, ...(item.aliases ?? [])]
    .map((field) => field.toLocaleLowerCase());
  return search.toLocaleLowerCase().split(/\s+/).every((word) => fields.some((field) => field.includes(word)));
}

async function copy(value) {
  try {
    if (navigator.clipboard) {
      await navigator.clipboard.writeText(value);
      return true;
    }
  } catch {
    // Some local browsers provide clipboard access only through a selected field.
  }

  const field = document.createElement("textarea");
  const previousFocus = document.activeElement;
  field.value = value;
  field.readOnly = true;
  field.style.cssText = "position:fixed;opacity:0";
  document.body.append(field);
  try {
    field.select();
    return document.execCommand("copy");
  } catch {
    return false;
  } finally {
    field.remove();
    previousFocus?.focus({ preventScroll: true });
  }
}

function iconCard(item) {
  const row = document.createElement("li");
  const button = document.createElement("button");
  button.type = "button";
  button.className = "icon-card";
  button.setAttribute("aria-label", item.name);

  if (item.glyph) {
    const glyph = document.createElement("span");
    glyph.className = "icon-glyph";
    glyph.textContent = item.glyph;
    glyph.setAttribute("aria-hidden", "true");
    button.append(glyph);
  } else if (item.sprite) {
    const sprite = document.createElement("span");
    sprite.className = "icon-sprite";
    sprite.setAttribute("aria-hidden", "true");
    sprite.style.backgroundImage = `url("icon-assets/${item.sprite.file}")`;
    sprite.style.backgroundPosition = `${item.sprite.column * -32}px ${item.sprite.row * -32}px`;
    button.append(sprite);
  } else {
    const image = document.createElement("img");
    image.src = "icon-assets/" + item.image;
    image.alt = "";
    image.loading = "lazy";
    button.append(image);
  }

  const label = document.createElement("span");
  label.className = "icon-name";
  label.textContent = item.name;
  button.append(label);
  button.addEventListener("click", async () => {
    const value = item.glyph ?? item.name;
    status.textContent = await copy(value) ? `Copied ${item.name}.` : `Copy manually: ${value}`;
  });
  row.append(button);
  return row;
}

function appendPage() {
  const end = Math.min(visibleCount + pageSize, results.length);
  grid.append(...results.slice(visibleCount, end).map(iconCard));
  visibleCount = end;
  const format = new Intl.NumberFormat();
  count.textContent = results.length
    ? `Showing ${format.format(visibleCount)} of ${format.format(results.length)}`
    : "No matching icons or emoji.";
  more.hidden = end >= results.length;
}

function filterCatalog() {
  const search = query.value.trim();
  results = catalog[activeSet].filter((item) => (!category.value || item.group === category.value) && matches(item, search));
  visibleCount = 0;
  grid.replaceChildren();
  status.textContent = "";
  appendPage();
}

function changeSet(set) {
  activeSet = set;
  const groups = [...new Set(catalog[set].map((item) => item.group))];
  category.replaceChildren(new Option("All categories", ""), ...groups.map((group) => new Option(group, group)));
  setButtons.forEach((button) => button.setAttribute("aria-pressed", String(button.dataset.set === set)));
  instruction.textContent = set === "emoji"
    ? "Select an emoji to copy it. Appearance depends on your device’s emoji font."
    : "Select an icon to copy its name.";
  filterCatalog();
}

const loader = document.createElement("script");
loader.src = "icon-assets/catalog-data.js";
loader.addEventListener("load", () => {
  catalog = window.haIconCatalog;
  if (!catalog) {
    showLoadError();
    return;
  }
  setButtons.forEach((button) => button.addEventListener("click", () => changeSet(button.dataset.set)));
  query.addEventListener("input", filterCatalog);
  category.addEventListener("change", filterCatalog);
  more.addEventListener("click", appendPage);
  changeSet(activeSet);
  controls.hidden = false;
  loading.hidden = true;
  iconBrowser.setAttribute("aria-busy", "false");
}, { once: true });
loader.addEventListener("error", showLoadError, { once: true });
document.head.append(loader);

function showLoadError() {
  loading.textContent = "The bundled icon catalogue could not be loaded.";
  iconBrowser.setAttribute("aria-busy", "false");
}
