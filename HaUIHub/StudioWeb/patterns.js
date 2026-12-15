const catalog = window.patternCatalog;
const page = document.body.dataset.pattern;
const main = document.querySelector("#pattern-content");

function node(tag, className = "", content = "") {
  const element = document.createElement(tag);
  if (className) element.className = className;
  if (content) element.textContent = content;
  return element;
}

function selector(label, choices, chosen, change) {
  const control = node("label", "pattern-control", label);
  const select = document.createElement("select");
  select.setAttribute("aria-label", label);
  choices.forEach((value) => select.add(new Option(value, value)));
  select.value = chosen;
  select.addEventListener("change", () => change(select.value));
  control.append(select);
  return control;
}

function checkbox(label, change) {
  const control = node("label", "pattern-check");
  const input = document.createElement("input");
  input.type = "checkbox";
  input.addEventListener("change", () => change(input.checked));
  control.append(input, label);
  return control;
}

function art(name) {
  const wrapper = node("span", "pattern-icon");
  const icon = document.createElement("img");
  icon.src = "icon-assets/interface/" + name + ".png";
  icon.alt = "";
  wrapper.append(icon);
  return wrapper;
}

const topicIcons = { cards: "layers", errors: "octagon-alert", images: "image", layout: "layout-template", grids: "grid-3x3", breakpoints: "monitor-smartphone", shadows: "panels-top-left" };
function overview() {
  const grid = node("div", "pattern-grid");
  catalog.topics.forEach(topic => {
    const link = node("a", "pattern-card pattern-tile");
    link.href = "pattern-" + topic.id + ".html";
    link.append(art(topicIcons[topic.id]), node("h2", "", topic.title), node("p", "", topic.detail));
    grid.append(link);
  });
  main.append(grid);
}

const cardIcons = ["octagon-alert", "circle-x", "credit-card", "wifi-off", "lock-keyhole", "triangle-alert", "wrench", "shield-alert", "circle-check", "circle-arrow-up", "badge-check", "info", "inbox", "loader-circle", "cloud-off", "circle-user", "users", "package", "newspaper", "calendar-days", "chart-no-axes-column", "circle-arrow-down", "wallet-cards", "banknote"];
function cards(errorsOnly = false) {
  const grid = node("div", "pattern-grid");
  catalog.cards.forEach((card, index) => {
    if (errorsOnly && card.tone !== "error" && card.id !== "offline") return;
    const sample = node("article", "pattern-card");
    sample.dataset.tone = card.tone;
    sample.dataset.variant = card.id;
    const header = node("div", "card-header");
    const copy = node("div", "card-copy");
    copy.append(node("h2", "", card.title));
    if (card.value) copy.append(node("strong", "card-value", card.value));
    copy.append(node("p", "", card.detail));
    header.append(art(cardIcons[index]), copy);
    sample.append(header);
    if (card.action) {
      const button = node("button", "pattern-button", card.action);
      button.type = "button";
      const result = node("p", "card-result");
      result.setAttribute("role", "status");
      const complete = (message) => {
        result.textContent = message;
        button.disabled = false;
        button.textContent = "Reset example";
      };
      button.addEventListener("click", () => {
        if (result.textContent) {
          result.textContent = "";
          button.textContent = card.action;
        } else if (card.action === "Retry") {
          button.disabled = true;
          button.textContent = "Retrying…";
          setTimeout(() => complete("Retry succeeded in this demo."), 550);
        } else {
          complete(card.action === "Dismiss" ? "Message dismissed in this demo." : card.action + " selected in this demo.");
        }
      });
      sample.append(button, result);
    }
    grid.append(sample);
  });
  main.append(grid);
}

function portrait(profile, avatar = false) {
  const image = node("div", avatar ? "portrait avatar" : "portrait");
  image.dataset.person = profile.id;
  return image;
}

function images() {
  const note = node("div", "pattern-panel image-note");
  note.append(node("p", "", "Fictional profiles illustrating employee cards. Company names are context for the examples."));
  const grid = node("div", "pattern-grid");

  catalog.profiles.forEach(profile => {
    const card = node("article", "pattern-card image-card");
    const caption = node("div", "portrait-caption");
    caption.append(node("h2", "", profile.name), node("p", "", profile.role + " · " + profile.company));
    card.append(node("p", "image-style", profile.style));
    const image = portrait(profile, profile.id === "jun");
    if (profile.id === "andre") {
      image.classList.add("portrait-overlay");
      image.append(caption);
      card.append(image);
    } else if (profile.id === "priya") {
      const row = node("div", "portrait-row");
      row.append(image, caption);
      card.append(row);
    } else {
      card.append(image, caption);
    }
    grid.append(card);
  });

  const avatars = node("div", "pattern-panel avatar-group");
  avatars.append(node("h2", "", "Avatar group"), ...catalog.profiles.map(profile => portrait(profile, true)));
  main.append(note, grid, avatars);
}

function layout() {
  const section = node("section", "pattern-panel");
  const controls = node("div", "layout-controls");
  const stage = node("div", "layout-stage");
  const demo = node("div", "layout-demo");
  stage.append(demo);
  demo.dataset.flow = "Row";
  demo.append(...["Title", "Body", "Action"].map(value => node("span", "layout-block", value)));
  controls.append(
    selector("Arrangement", ["Row", "Stack", "Adaptive"], "Row", value => { demo.dataset.flow = value; }),
    selector("Alignment", ["Leading", "Center", "Trailing"], "Leading", value => {
      const alignments = { Leading: "flex-start", Center: "center", Trailing: "flex-end" };
      demo.style.setProperty("--align", alignments[value]);
      demo.style.justifyItems = { Leading: "start", Center: "center", Trailing: "end" }[value];
      stage.style.justifyContent = alignments[value];
    })
  );

  for (const [name, property, target, initial] of [
    ["Padding", "--padding", demo, 16],
    ["Outer margin", "--margin", stage, 24],
    ["Item gap", "--gap", demo, 12]
  ]) {
    controls.append(selector(name, catalog.spacing, initial, value => target.style.setProperty(property, value + "px")));
  }
  section.append(controls, stage, node("p", "layout-note", "Lavender shows inner padding. Brass shows the outer margin."));
  main.append(section);
}

function breakpoint(width) {
  return catalog.breakpoints.findLast(item => width >= item.minimum);
}

function grids() {
  const section = node("section", "pattern-panel");
  const controls = node("div", "layout-controls");
  const info = node("p", "grid-info");
  info.setAttribute("role", "status");
  const stage = node("div", "grid-stage");
  const preview = node("div", "grid-preview");
  stage.append(preview);

  let device = catalog.devices.find(candidate => candidate.name === "iPhone 15 / 16");
  let style = "Responsive columns";
  let rotated = false;
  function draw() {
    const width = rotated ? device.height : device.width;
    const preset = breakpoint(width);
    info.textContent = width + " logical units · " + preset.name + " · " + preset.columns + " columns";
    stage.style.setProperty("--device-preview", Math.round(width * 0.65) + "px");
    stage.style.setProperty("--grid-margin", preset.margin / 2 + "px");
    preview.style.setProperty("--columns", preset.columns);
    preview.dataset.style = style;
    const names = style === "Responsive columns" ? Array(preset.columns).fill("")
      : style === "Editorial split" ? ["Lead", "Aside", "One", "Two", "Three"] : ["1", "2", "3", "4", "5", "6"];
    preview.replaceChildren(...names.map(name => node("div", name ? "grid-block" : "grid-block grid-column", name)));
  }
  controls.append(
    selector("Device viewport", catalog.devices.map(item => item.name), device.name, value => {
      device = catalog.devices.find(item => item.name === value);
      draw();
    }),
    selector("Grid style", ["Responsive columns", "Fixed cards", "Adaptive cards", "Editorial split"], style, value => {
      style = value;
      draw();
    }),
    checkbox("Swap width and height", value => { rotated = value; draw(); })
  );
  section.append(controls, info, stage);
  main.append(section);
  draw();
}

function breakpoints() {
  const ranges = node("section", "pattern-panel");
  const rangeList = node("ul", "breakpoint-list");
  catalog.breakpoints.forEach((item, index) => {
    const end = catalog.breakpoints[index + 1]?.minimum;
    const row = document.createElement("li");
    const widthRange = end ? item.minimum + "–" + (end - 1) : item.minimum + "+";
    row.append(node("strong", "", item.name + " · " + widthRange), node("span", "", item.columns + " columns · " + item.margin + " margin"));
    rangeList.append(row);
  });
  ranges.append(node("h2", "", "Breakpoint ranges"), rangeList);

  const devices = node("section", "pattern-panel");
  const controls = node("div", "layout-controls");
  const list = node("ul", "device-list");
  let platform = "All";
  let rotated = false;
  function draw() {
    const rows = catalog.devices.filter(item => platform === "All" || item.family === platform).map(device => {
      const row = document.createElement("li");
      const width = rotated ? device.height : device.width;
      const height = rotated ? device.width : device.height;
      row.append(node("strong", "", device.name), node("span", "", device.family + " · " + width + " × " + height + " · " + breakpoint(width).name));
      return row;
    });
    list.replaceChildren(...rows);
  }
  controls.append(
    selector("Platform", ["All", ...new Set(catalog.devices.map(item => item.family))], platform, value => { platform = value; draw(); }),
    checkbox("Swap width and height", value => { rotated = value; draw(); })
  );
  devices.append(controls, node("p", "device-note", "Reference viewport sizes in logical units. Actual app and browser widths vary with scaling, zoom, and window size."), list);
  main.append(ranges, devices);
  draw();
}

function shadows() {
  const section = node("section", "pattern-panel");
  const controls = node("div", "layout-controls");
  const stage = node("div", "shadow-stage");
  const surface = node("div", "shadow-surface", "Raised");
  surface.dataset.effect = "Raised";
  controls.append(selector("Shadow style", ["Flat", "Resting", "Raised", "Floating", "Inset", "Accent glow", "Liquid Glass"], "Raised", value => {
    surface.dataset.effect = value;
    surface.textContent = value;
  }));
  stage.append(surface);
  section.append(controls, stage, node("p", "layout-note", "The Liquid Glass example uses backdrop blur in the browser."));
  main.append(section);
}

const sections = { patterns: overview, "pattern-cards": cards, "pattern-errors": () => cards(true), "pattern-images": images, "pattern-layout": layout, "pattern-grids": grids, "pattern-breakpoints": breakpoints, "pattern-shadows": shadows };
if (catalog) sections[page]?.();
