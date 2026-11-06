// ============================================================================
// Shift: riktige belønninger i områdekortet + fremdriftslinje i infoboksen
// ----------------------------------------------------------------------------
// Bundelen viser alltid «NOK 1000» og «500 Erfaring», uansett valgt
// vanskelighetsgrad. Dette skriptet bytter teksten etter valget, med
// verdiene fra config/builder.lua (rewards.money / rewards.experience).
// Endres belønningene i configen, oppdater tabellen under.
// ============================================================================
(function () {
  const REWARDS = {
    // etikett i menyen (locales/no.json ui.difficulty_*) : belønning
    "lett":      { money: "2\u00a0500–5\u00a0000", exp: "100–200" },
    "middels":   { money: "4\u00a0000–7\u00a0000", exp: "200–400" },
    "vanskelig": { money: "6\u00a0000–10\u00a0000", exp: "300–600" },
  };

  function update() {
    const diffEl = document.querySelector(".relative.z-10.p-4 span.text-xs.font-medium.text-info");
    if (!diffEl) return;
    const r = REWARDS[diffEl.textContent.trim().toLowerCase()];
    if (!r) return;

    const moneyEl = document.querySelector(".py-1.px-6.bg-success\\/10 span");
    const expEl = document.querySelector(".py-1.px-6.bg-info\\/10 span");
    const money = `NOK\u00a0${r.money}`;
    const exp = `${r.exp}\u00a0Erfaring`;
    if (moneyEl && moneyEl.textContent !== money) moneyEl.textContent = money;
    if (expEl && expEl.textContent !== exp) expEl.textContent = exp;
  }

  // Fremdriftslinje i infoboksen («0/3» -> linje), se shift-theme.css
  function updateInfoBox() {
    const box = document.querySelector(".fixed.z-0.select-none.bg-contain.bg-no-repeat");
    if (!box) return;
    const header = box.querySelector(".flex.gap-2.w-full.items-center");
    const countEl = header && header.querySelector(".bg-white\\/10 h1");
    if (!header || !countEl) return;
    let track = box.querySelector(".shift-ib-track");
    if (!track) {
      track = document.createElement("div");
      track.className = "shift-ib-track";
      track.innerHTML = '<div class="shift-ib-fill"></div>';
      header.insertAdjacentElement("afterend", track);
    }
    const m = countEl.textContent.match(/(\d+)\s*\/\s*(\d+)/);
    const pct = m && Number(m[2]) > 0 ? Math.min(100, (Number(m[1]) / Number(m[2])) * 100) : 0;
    const fill = track.firstElementChild;
    if (fill.style.width !== pct + "%") fill.style.width = pct + "%";
  }

  const observer = new MutationObserver(() => { update(); updateInfoBox(); });
  function start() {
    observer.observe(document.body, { childList: true, subtree: true, characterData: true });
    update();
  }
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", start);
  else start();
})();
