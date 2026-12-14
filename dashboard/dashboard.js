// The example list (page 2) and the cut-off you can drag (page 4).
// Both read JSON blocks that dashboard.qmd embeds from dashboard/data/, written by dashboard/build_data.R.
document.addEventListener("DOMContentLoaded", () => {
  const data = id => JSON.parse(document.getElementById(id).textContent);
  listTable(data("list-data"));
  cutoffSlider(data("curve-data"));
  pageButtons();
});

// Previous and Next buttons at the foot of each page; the first and last pages lead out to Home and Team Notebooks
function pageButtons() {
  const pages = [...document.querySelectorAll(".dashboard-page")];
  const ends = { prev: ["index.html", "Home"], next: ["notebooks.html", "Team Notebooks"] };
  const button = (dir, page) => {
    const a = document.createElement("a");
    a.className = "page-btn " + dir;
    if (page) {
      const tab = document.getElementById("tab-" + page.id);
      a.href = "#" + page.id;
      a.textContent = tab.textContent.trim();
      a.addEventListener("click", e => { e.preventDefault(); tab.click(); window.scrollTo(0, 0); });
    } else {
      [a.href, a.textContent] = ends[dir];
    }
    // A no-break space keeps the arrow with its page name when the label wraps
    a.textContent = dir === "prev" ? "←\u00a0" + a.textContent : a.textContent + "\u00a0→";
    return a;
  };
  pages.forEach((page, i) => {
    const nav = document.createElement("nav");
    nav.className = "page-buttons";
    nav.setAttribute("aria-label", "Previous and next page");
    nav.append(button("prev", pages[i - 1]), button("next", pages[i + 1]));
    page.append(nav);
  });
}

const fmt = n => Number(n).toLocaleString("en-US");

function listTable(rows) {
  const box = document.getElementById("list-table");
  const search = document.getElementById("list-search");
  const info = document.getElementById("list-info");
  const prev = document.getElementById("list-prev");
  const next = document.getElementById("list-next");
  const cut = Number(box.dataset.cutoff);
  const maxAdds = Math.max(...rows.map(r => r.adds));
  const perPage = 25;
  let page = 0;
  let shown = rows;

  function draw() {
    const pages = Math.max(1, Math.ceil(shown.length / perPage));
    page = Math.min(Math.max(page, 0), pages - 1);
    const part = shown.slice(page * perPage, (page + 1) * perPage);
    let html = "";
    for (const r of part) {
      const mark = r.next_year === "Call" ? '<span class="mark-call">Call</span>' : r.next_year;
      html += `<tr class="${r.rank > cut ? "below" : ""}"><td>${r.rank}</td><td class="l">${r.id}</td><td class="l">${r.level}</td>` +
        `<td>${r.p0.toFixed(1)}%</td><td>${r.p1.toFixed(1)}%</td>` +
        `<td class="l"><div class="adds"><div class="bar" style="width:${(5 * r.adds / maxAdds).toFixed(2)}rem"></div>${r.adds.toFixed(1)} pts</div></td>` +
        `<td class="l">${mark}</td></tr>`;
      if (r.rank === cut) html += `<tr class="line"><td colspan="7">${box.dataset.line}</td></tr>`;
    }
    if (!part.length) html = '<tr><td colspan="7" class="l">No donor matches.</td></tr>';
    box.querySelector("tbody").innerHTML = html;
    info.textContent = part.length ? `Rows ${fmt(page * perPage + 1)} to ${fmt(page * perPage + part.length)} of ${fmt(shown.length)}` : "";
    prev.disabled = page === 0;
    next.disabled = page >= pages - 1;
  }

  search.addEventListener("input", () => {
    const q = search.value.trim().toUpperCase();
    shown = q ? rows.filter(r => r.id.includes(q)) : rows;
    page = 0;
    draw();
  });
  prev.addEventListener("click", () => { page--; draw(); });
  next.addEventListener("click", () => { page++; draw(); });
  draw();
}

function cutoffSlider(curve) {
  const svg = document.getElementById("stop-svg");
  const slider = document.getElementById("stop-slider");
  const W = 820, H = 380, L = 50, R = 16, T = 28, B = 50;
  const n = curve.length;
  const maxY = Math.ceil(curve[n - 1].added / 20) * 20;
  const x = k => L + (k / n) * (W - L - R);
  const y = v => T + (1 - v / maxY) * (H - T - B);
  const pts = [[0, 0], ...curve.map(c => [c.k, c.added])];
  const path = p => p.map((q, i) => (i ? "L" : "M") + x(q[0]).toFixed(1) + "," + y(q[1]).toFixed(1)).join("");
  const label = (px, py, text, anchor = "middle") =>
    `<text x="${px}" y="${py}" text-anchor="${anchor}" font-size="15" fill="#5B6573">${text}</text>`;

  let grid = "";
  for (let v = 0; v <= maxY; v += 20) grid += `<line x1="${L}" x2="${W - R}" y1="${y(v)}" y2="${y(v)}" stroke="#E3E6EB"/>` + label(L - 8, y(v) + 4, v, "end");
  for (const k of [0, 250, 500, 750, 1000]) grid += label(x(k), H - B + 20, fmt(k));
  grid += label((L + W - R) / 2, H - 6, "Calls, from the top of the list") + label(L, T - 12, "Upgrades added", "start");

  svg.setAttribute("viewBox", `0 0 ${W} ${H}`);
  svg.innerHTML = grid +
    '<path id="stop-area" fill="#2E4FA0" fill-opacity="0.15"/>' +
    `<path d="${path(pts)}" fill="none" stroke="#2E4FA0" stroke-width="2"/>` +
    `<line id="stop-line" stroke="#1F2933" stroke-dasharray="4 4" y1="${T}" y2="${H - B}"/>` +
    '<circle id="stop-dot" r="5" fill="#2E4FA0" stroke="#fff" stroke-width="2"/>';
  const area = svg.querySelector("#stop-area"), line = svg.querySelector("#stop-line"), dot = svg.querySelector("#stop-dot");
  const tile = id => document.getElementById(id);
  const all = document.querySelector(".tile-grid").dataset;

  function set(k) {
    k = Math.max(1, Math.min(n, Math.round(k)));
    const c = curve[k - 1];
    area.setAttribute("d", path(pts.slice(0, k + 1)) + `L${x(k)},${y(0)}L${x(0)},${y(0)}Z`);
    line.setAttribute("x1", x(k)); line.setAttribute("x2", x(k));
    dot.setAttribute("cx", x(k)); dot.setAttribute("cy", y(c.added));
    tile("tile-calls").textContent = fmt(k);
    tile("tile-added").textContent = c.added < 10 ? c.added.toFixed(1) : fmt(Math.round(c.added));
    const share = Math.round(100 * c.added / all.all);
    tile("tile-added-bar").style.width = share + "%";
    tile("tile-share").textContent = `${share}% of the ${all.allShown} from calling all ${all.people}`;
    tile("tile-adds").innerHTML = `${c.adds.toFixed(1)} <span class="unit">points</span>`;
    tile("tile-adds-bar").style.width = Math.round(100 * c.adds / curve[0].adds) + "%";
    tile("tile-credit").textContent = "$" + fmt(c.credit);
    tile("tile-own").textContent = "$" + fmt(c.own) + " of it own money";
    slider.value = k;
  }

  slider.addEventListener("input", () => set(slider.value));
  // Pressing or dragging on the chart moves the cut-off too
  const fromPointer = e => {
    const box = svg.getBoundingClientRect();
    set(((e.clientX - box.left) / box.width * W - L) / (W - L - R) * n);
  };
  svg.addEventListener("pointerdown", e => { svg.setPointerCapture(e.pointerId); fromPointer(e); });
  svg.addEventListener("pointermove", e => { if (e.buttons) fromPointer(e); });
  set(Number(slider.value));
}
