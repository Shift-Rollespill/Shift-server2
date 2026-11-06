// ============================================================================
// Shift: spillere i nærheten rett i spillerlista (som søppel-/vindusvaskerjobben)
// ----------------------------------------------------------------------------
// Erstatter «Inviter spiller» (skriv inn spiller-ID) med en liste over
// spillere som står i nærheten, med en inviter-knapp på hver. Selve
// invitasjonen sendes gjennom bundelens egen callback
// (nui:lobby:hireTeamMember), så resten av scriptet virker som før.
// Lista hentes fra core/shift/client.lua (shift:nearbyPlayers).
// Bundelen er ferdig bygget uten kildekode, så dette legges oppå DOM-en.
// ============================================================================
(function () {
  const RES = window.GetParentResourceName ? window.GetParentResourceName() : "0r-builderjob";
  const IN_GAME = !!window.invokeNative;
  const SECTION_ID = "shift-nearby";
  const ICON_PERSON = '<svg viewBox="0 0 24 24"><path fill="currentColor" d="M12 12a4.5 4.5 0 1 0 0-9 4.5 4.5 0 0 0 0 9Zm0 2c-4.4 0-8 2.2-8 5v2h16v-2c0-2.8-3.6-5-8-5Z"/></svg>';
  const ICON_ADD = '<svg viewBox="0 0 24 24"><path fill="currentColor" d="M10 12a4.5 4.5 0 1 0 0-9 4.5 4.5 0 0 0 0 9Zm0 2c-4.4 0-8 2.2-8 5v2h12.3A6 6 0 0 1 14 19c0-1.6.6-3 1.7-4.1A12 12 0 0 0 10 14Zm9 0v3h-3v2h3v3h2v-3h3v-2h-3v-3h-2Z"/></svg>';

  let players = [];
  let polling = null;
  const invited = new Map(); // source -> tidspunkt invitasjonen ble sendt

  function esc(s) {
    return String(s == null ? "" : s).replace(/[&<>"']/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
  }

  async function post(name, data) {
    if (!IN_GAME) return null;
    try {
      const r = await fetch(`https://${RES}/${name}`, {
        method: "POST",
        headers: { "Content-Type": "application/json; charset=UTF-8" },
        body: JSON.stringify(data === undefined ? {} : data),
      });
      return await r.json();
    } catch (e) {
      return null;
    }
  }

  // Navn som allerede står i spillerlista (de skal ikke vises som «i nærheten»)
  function teamNames() {
    const names = new Set();
    document.querySelectorAll(".p-2\\.5.bg-white\\/5.rounded-xl h1.text-xs.text-white").forEach(el => {
      names.add(el.textContent.trim().toLowerCase());
    });
    return names;
  }

  async function refresh() {
    let list = await post("shift:nearbyPlayers");
    if (!IN_GAME) list = window.__shiftNearbyDemo || [];
    players = Array.isArray(list) ? list : [];
    render();
  }

  function render() {
    const section = document.getElementById(SECTION_ID);
    if (!section) return;
    const listEl = section.querySelector(".shift-nearby-list");
    const team = teamNames();
    const now = Date.now();
    const visible = players.filter(p => p && p.source != null && !team.has(String(p.name || "").trim().toLowerCase()));

    if (!visible.length) {
      listEl.innerHTML = `<div class="shift-row shift-row-empty"><span class="shift-row-icon">${ICON_PERSON}</span><span class="shift-row-text"><b>Ingen spillere i nærheten</b></span></div>`;
      return;
    }

    listEl.innerHTML = visible.map(p => {
      const sent = invited.has(p.source) && now - invited.get(p.source) < 10000;
      return `<div class="shift-row">
        <span class="shift-row-icon">${ICON_PERSON}</span>
        <span class="shift-row-text"><small>I nærheten</small><b>${esc(p.name)}</b></span>
        <button class="shift-invite${sent ? " sent" : ""}" data-source="${esc(p.source)}" title="Inviter">${sent ? "Invitert" : ICON_ADD}</button>
      </div>`;
    }).join("");
  }

  function onClick(e) {
    const btn = e.target.closest(".shift-invite");
    if (!btn || btn.classList.contains("sent")) return;
    const source = Number(btn.dataset.source);
    if (!source) return;
    invited.set(source, Date.now());
    post("nui:lobby:hireTeamMember", source);
    render();
  }

  function ensureSection() {
    // «Inviter spiller»-knappen er ankeret: seksjonen settes rett etter den.
    const inviteBtn = document.querySelector("button.border-2.border-dashed");
    let section = document.getElementById(SECTION_ID);

    if (!inviteBtn) {
      if (section) section.remove();
      stopPolling();
      return;
    }

    // Knappen er deaktivert mens et oppdrag pågår - da skal lista ikke vises.
    const active = !inviteBtn.disabled;

    if (!section) {
      section = document.createElement("div");
      section.id = SECTION_ID;
      section.innerHTML = `<div class="shift-nearby-list"></div>`;
      section.addEventListener("click", onClick);
    }
    if (inviteBtn.nextElementSibling !== section) {
      inviteBtn.insertAdjacentElement("afterend", section);
      render();
    }
    section.style.display = active ? "" : "none";
    if (active) startPolling(); else stopPolling();
  }

  function startPolling() {
    if (polling) return;
    refresh();
    polling = setInterval(() => {
      // Bare når menyen faktisk vises
      const root = document.getElementById(SECTION_ID);
      if (root && root.offsetParent !== null) refresh();
    }, 2000);
  }

  function stopPolling() {
    if (polling) clearInterval(polling);
    polling = null;
  }

  const observer = new MutationObserver(() => ensureSection());
  function start() {
    observer.observe(document.body, { childList: true, subtree: true, attributes: true, attributeFilter: ["disabled"] });
    ensureSection();
  }
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", start);
  else start();
})();
