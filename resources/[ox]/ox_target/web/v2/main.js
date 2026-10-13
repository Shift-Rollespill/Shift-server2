import { fetchNui } from "../js/fetchNui.js";

const NEAR_RADIUS = 55; // px, distance from the reticle (screen center) at which a marker's "E" prompt shows

function screenCenter() {
  return { x: window.innerWidth / 2, y: window.innerHeight / 2 };
}

// "Retikkel" - plain white dot, fixed at true screen center. Only shown
// while holding the target key - no color states any more.
const reticle = document.getElementById("reticle-dot");

// Markers (ring+dot) are sent continuously regardless of targeting mode
// ("vises hele tiden") - only the "E <label>" swap requires it, tracked
// here from the same "visible" event that gates the retikkel.
let targetingActive = false;

// One key per option, in the order Lua sends them - keep in sync with
// MAX_PROMPT_OPTIONS in client/main.lua.
const PROMPT_KEYS = ["E", "G", "H", "J", "K"];

const container = document.getElementById("markers");
const markers = new Map(); // id -> { el, promptEl, labels, labelsKey, x, y, isNear }
let activeMarkerId = null;

// promptOnly options have no ring. Their prompt uses the world vector sent
// by Lua, just like a regular marker.
function createMarker(id, promptOnly) {
  const el = document.createElement("div");
  el.className = "marker";
  if (!promptOnly) el.innerHTML = '<div class="marker-ring"><span class="marker-dot"></span></div>';

  const promptEl = document.createElement("div");
  promptEl.className = "marker-prompt";
  container.appendChild(el);
  container.appendChild(promptEl);

  const marker = { el, promptEl, labels: [], keys: [], labelsKey: null, x: 0, y: 0, isNear: false, promptOnly };
  markers.set(id, marker);
  return marker;
}

// One "[key] label" row per option. Only rebuilt when the labels actually
// change, not on every position update.
// Options may ask for a fixed key (Lua `promptKey`); the rest take the
// remaining keys in PROMPT_KEYS order.
function resolveKeys(count, fixed) {
  const keys = [];
  const used = new Set();
  for (let i = 0; i < count; i++) {
    const k = fixed && typeof fixed[i] === "string" ? fixed[i].toUpperCase() : null;
    if (k && PROMPT_KEYS.includes(k) && !used.has(k)) { keys[i] = k; used.add(k); }
  }
  let next = 0;
  for (let i = 0; i < count; i++) {
    if (keys[i]) continue;
    while (used.has(PROMPT_KEYS[next])) next++;
    keys[i] = PROMPT_KEYS[next];
    used.add(PROMPT_KEYS[next]);
  }
  return keys;
}

function setLabels(marker, labels, fixedKeys) {
  const list = (labels || []).slice(0, PROMPT_KEYS.length);
  const keys = resolveKeys(list.length, fixedKeys);
  const key = list.map((l, i) => keys[i] + ":" + l).join("\n");
  if (key === marker.labelsKey) return;

  marker.labels = list;
  marker.keys = keys;
  marker.labelsKey = key;
  marker.promptEl.replaceChildren(
    ...list.map((label, index) => {
      const row = document.createElement("div");
      row.className = "prompt-row";

      const keyCap = document.createElement("span");
      keyCap.className = "key-cap";
      keyCap.textContent = keys[index];

      const labelEl = document.createElement("p");
      labelEl.className = "prompt-label";
      labelEl.textContent = label;

      row.append(keyCap, labelEl);
      return row;
    })
  );
}

function removeMarker(id) {
  const marker = markers.get(id);
  if (!marker) return;

  marker.el.remove();
  marker.promptEl.remove();
  markers.delete(id);
  if (activeMarkerId === id) activeMarkerId = null;
}

function refreshAllProximity() {
  const center = screenCenter();
  let bestId = null;
  let bestScore = Infinity;

  if (targetingActive) {
    for (const [id, marker] of markers) {
      const dist = Math.hypot(marker.x - center.x, marker.y - center.y);
      // Hysteresis: the marker already showing its prompt keeps it until the
      // aim moves clearly away, so small camera movements don't flip it back
      // and forth between ring and prompt.
      const radius = id === activeMarkerId ? NEAR_RADIUS * 2 : NEAR_RADIUS;
      if (!marker.promptOnly && dist > radius) continue;

      // A raycast-only vehicle action takes priority over nearby world rings.
      const score = dist + (marker.promptOnly ? -window.innerWidth : 0);
      if (score < bestScore) {
        bestScore = score;
        bestId = id;
      }
    }
  }

  activeMarkerId = bestId;
  reportActiveMarker();

  for (const [id, marker] of markers) {
    const near = id === bestId;
    if (near === marker.isNear) continue;

    marker.isNear = near;
    marker.el.classList.toggle("near", near);
    marker.promptEl.classList.toggle("near", near);

  }
}

// The ring/prompt visuals are drawn in-game by client/main.lua (locked to
// the world point); tell it which marker shows its prompt and with which
// rows. Only sent when that actually changes.
let lastReportedKey = null;
// NUI callbacks are async and can arrive out of order; Lua keeps only the
// newest report, so a stale "nothing active" can't hide a current prompt.
let reportSeq = 0;

function reportActiveMarker() {
  const marker = activeMarkerId ? markers.get(activeMarkerId) : null;
  const key = marker ? activeMarkerId + "|" + marker.labelsKey : "";
  if (key === lastReportedKey) return;
  lastReportedKey = key;

  fetchNui(
    "activeMarker",
    marker
      ? { seq: ++reportSeq, id: activeMarkerId, rows: marker.labels.map((label, i) => ({ key: marker.keys[i], label })) }
      : { seq: ++reportSeq }
  ).catch(() => {});
}

function nearestNearMarkerId() {
  return targetingActive ? activeMarkerId : null;
}

function confirmNearest(pressedKey) {
  const id = nearestNearMarkerId();
  if (!id) return;

  const marker = markers.get(id);
  if (!marker) return;

  const index = marker.keys.indexOf(pressedKey);
  if (index === -1 || index >= marker.labels.length) return;

  // Lua option lists are 1-based.
  fetchNui("selectMarker", { id, index: index + 1 });
}

function syncMarkers(list) {
  const seen = new Set();

  for (const data of list) {
    seen.add(data.id);

    let marker = markers.get(data.id);
    if (!marker) marker = createMarker(data.id, data.promptOnly);

    marker.x = data.x * window.innerWidth;
    marker.y = data.y * window.innerHeight;
    marker.el.style.transform = `translate(${marker.x}px, ${marker.y}px)`;
    marker.promptEl.style.left = `${marker.x}px`;
    marker.promptEl.style.top = `${marker.y}px`;
    setLabels(marker, data.labels, data.keys);
  }

  for (const id of [...markers.keys()]) {
    if (!seen.has(id)) removeMarker(id);
  }

  refreshAllProximity();
}

window.addEventListener("keydown", (event) => {
  if (event.repeat || typeof event.key !== "string") return;

  const pressed = event.key.toUpperCase();
  if (!PROMPT_KEYS.includes(pressed)) return;

  confirmNearest(pressed);
});

window.addEventListener("resize", refreshAllProximity);

window.addEventListener("message", (event) => {
  switch (event.data.event) {
    case "visible": {
      targetingActive = event.data.state;
      reticle.classList.toggle("visible", targetingActive);
      refreshAllProximity(); // drop any lingering "near" state on leaving targeting mode
      return;
    }

    // list of {id, x, y, labels, promptOnly} for nearby zones/props and the
    // raycast-hit entity - a full replace each time, sent continuously
    // regardless of targeting mode (only the prompt swap itself requires
    // targetingActive).
    case "markers": {
      syncMarkers(event.data.markers);
      return;
    }
  }
});
