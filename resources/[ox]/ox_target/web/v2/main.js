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

const container = document.getElementById("markers");
const markers = new Map(); // id -> { el, promptEl, labelEl, x, y, isNear }
let activeMarkerId = null;

// promptOnly options have no ring. Their prompt uses the world vector sent
// by Lua, just like a regular marker.
function createMarker(id, promptOnly) {
  const el = document.createElement("div");
  el.className = "marker";
  if (!promptOnly) el.innerHTML = '<div class="marker-ring"><span class="marker-dot"></span></div>';

  const promptEl = document.createElement("div");
  promptEl.className = "marker-prompt";
  promptEl.innerHTML = `
    <span class="key-cap">E</span>
    <p class="prompt-label"></p>
  `;
  container.appendChild(el);
  container.appendChild(promptEl);

  const marker = { el, promptEl, labelEl: promptEl.querySelector(".prompt-label"), x: 0, y: 0, isNear: false, promptOnly };
  markers.set(id, marker);
  return marker;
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
      if (!marker.promptOnly && dist > NEAR_RADIUS) continue;

      // A raycast-only vehicle action takes priority over nearby world rings.
      const score = dist + (marker.promptOnly ? -window.innerWidth : 0);
      if (score < bestScore) {
        bestScore = score;
        bestId = id;
      }
    }
  }

  activeMarkerId = bestId;

  for (const [id, marker] of markers) {
    const near = id === bestId;
    if (near === marker.isNear) continue;

    marker.isNear = near;
    marker.el.classList.toggle("near", near);
    marker.promptEl.classList.toggle("near", near);

  }
}

function nearestNearMarkerId() {
  return targetingActive ? activeMarkerId : null;
}

function confirmNearest() {
  const id = nearestNearMarkerId();
  if (!id) return;

  fetchNui("selectMarker", id);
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
    marker.labelEl.textContent = data.label;
  }

  for (const id of [...markers.keys()]) {
    if (!seen.has(id)) removeMarker(id);
  }

  refreshAllProximity();
}

window.addEventListener("keydown", (event) => {
  if (event.repeat) return;
  if (event.key !== "e" && event.key !== "E") return;

  confirmNearest();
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

    // list of {id, x, y, label} for nearby zones/props - a full replace
    // each time, sent continuously regardless of targeting mode (only the
    // "E" swap itself requires targetingActive).
    case "markers": {
      syncMarkers(event.data.markers);
      return;
    }
  }
});
