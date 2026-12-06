const tracks = [...document.querySelectorAll("[data-track]")];
const steps = [...document.querySelectorAll(".publish-step")];
const progressInputs = [...document.querySelectorAll("[data-progress]")];
const toast = document.querySelector("#toast");
const storageKey = "social24x7-publishing-guide-progress-v1";

function selectTrack(track) {
  tracks.forEach((button) => {
    const active = button.dataset.track === track;
    button.classList.toggle("active", active);
    button.setAttribute("aria-pressed", String(active));
  });
  steps.forEach((step) => {
    const supported = step.dataset.tracks.split(" ");
    step.hidden = track !== "all" && !supported.includes(track);
  });
}

tracks.forEach((button) => button.addEventListener("click", () => selectTrack(button.dataset.track)));

function showToast(message) {
  toast.textContent = message;
  toast.classList.add("show");
  window.clearTimeout(showToast.timer);
  showToast.timer = window.setTimeout(() => toast.classList.remove("show"), 1800);
}

async function copyText(value) {
  try {
    await navigator.clipboard.writeText(value);
  } catch {
    const area = document.createElement("textarea");
    area.value = value;
    area.style.position = "fixed";
    area.style.opacity = "0";
    document.body.append(area);
    area.select();
    document.execCommand("copy");
    area.remove();
  }
  showToast("Command copied");
}

document.querySelectorAll("[data-copy]").forEach((button) => {
  button.addEventListener("click", () => copyText(button.dataset.copy));
});

function readProgress() {
  try { return JSON.parse(localStorage.getItem(storageKey) || "{}"); }
  catch { return {}; }
}

function renderProgress() {
  const complete = progressInputs.filter((input) => input.checked).length;
  const total = progressInputs.length;
  document.querySelector("#progress-bar").style.width = `${Math.round((complete / total) * 100)}%`;
  document.querySelector("#progress-copy").textContent = `${complete} of ${total} guide checks complete`;
}

const saved = readProgress();
progressInputs.forEach((input) => {
  input.checked = Boolean(saved[input.dataset.progress]);
  input.addEventListener("change", () => {
    const next = readProgress();
    next[input.dataset.progress] = input.checked;
    localStorage.setItem(storageKey, JSON.stringify(next));
    renderProgress();
  });
});

document.querySelector("#reset-progress").addEventListener("click", () => {
  localStorage.removeItem(storageKey);
  progressInputs.forEach((input) => { input.checked = false; });
  renderProgress();
  showToast("Progress reset");
});

document.querySelector("#print-guide").addEventListener("click", () => window.print());
renderProgress();
