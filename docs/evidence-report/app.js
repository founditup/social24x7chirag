const filters = [...document.querySelectorAll("[data-filter]")];
const rows = [...document.querySelectorAll(".table-row[data-status]")];
const result = document.querySelector("#filter-result");

function applyFilter(filter) {
  let visible = 0;
  rows.forEach((row) => {
    const show = filter === "all" || row.dataset.status === filter;
    row.hidden = !show;
    if (show) visible += 1;
  });
  filters.forEach((button) => {
    const active = button.dataset.filter === filter;
    button.classList.toggle("is-active", active);
    button.setAttribute("aria-pressed", String(active));
  });
  result.textContent = filter === "all"
    ? `Showing all ${visible} evidence items.`
    : `Showing ${visible} ${filter.replace("pending", "migration-pending")} evidence item${visible === 1 ? "" : "s"}.`;
}

filters.forEach((button) => button.addEventListener("click", () => applyFilter(button.dataset.filter)));
document.querySelector("#all-count").textContent = String(rows.length);

const dialog = document.querySelector("#lightbox");
const dialogImage = document.querySelector("#lightbox-image");
const dialogCaption = document.querySelector("#lightbox-caption");

document.querySelectorAll("[data-lightbox]").forEach((button) => {
  button.addEventListener("click", () => {
    dialogImage.src = button.dataset.lightbox;
    dialogImage.alt = button.querySelector("img")?.alt || "Evidence exhibit";
    dialogCaption.textContent = button.dataset.caption || "Evidence exhibit";
    dialog.showModal();
  });
});

document.querySelector("#close-lightbox").addEventListener("click", () => dialog.close());
dialog.addEventListener("click", (event) => {
  if (event.target === dialog) dialog.close();
});
document.addEventListener("keydown", (event) => {
  if (event.key === "Escape" && dialog.open) dialog.close();
});

document.querySelector("#print-report").addEventListener("click", () => window.print());
