import { flattenOptions } from "./createOptions.js";
import { fetchNui } from "./fetchNui.js";

const radialOptions = document.getElementById("radial-options");
const body = document.body;
const dot = document.getElementById("target-dot");
const dotArrow = document.getElementById("dot-arrow");

const VERTICAL_OFFSET = 96; // px distance of the top/bottom boxes from the dot's center
const COLUMN_OFFSET = 190; // px distance of the left/right columns from the dot's center
const ROW_GAP = 40; // px vertical spacing between stacked boxes in a column
const ARROW_RADIUS = 22; // px distance of the arrow from the dot's center

let list = [];

// Points the little arrow from the dot straight at wherever the real cursor
// currently is - purely a "you're looking this way" indicator, not tied to
// any specific option.
function handleMouseMove(event) {
  if (list.length === 0) return;

  const dotRect = dot.getBoundingClientRect();
  const angle = (Math.atan2(event.clientY - dotRect.top, event.clientX - dotRect.left) * 180) / Math.PI;

  dotArrow.style.transform = `translate(-50%, -50%) rotate(${angle}deg) translateX(${ARROW_RADIUS}px)`;
}

window.addEventListener("mousemove", handleMouseMove);

function confirmSelection(entry) {
  dot.classList.add("confirming");
  setTimeout(() => dot.classList.remove("confirming"), 150);

  fetchNui("select", [entry.type, entry.id, entry.zoneId]);
}

// Cross layout, not an even circle: first option goes to the top, last one
// to the bottom, everything in between alternates into left/right columns
// (stacked top-to-bottom in list order) - matches the reference layout the
// user asked to match.
function assignSlots() {
  const n = list.length;

  if (n === 0) return { top: null, bottom: null, left: [], right: [] };
  if (n === 1) return { top: list[0], bottom: null, left: [], right: [] };

  const top = list[0];
  const bottom = list[n - 1];
  const left = [];
  const right = [];

  list.slice(1, n - 1).forEach((entry, i) => (i % 2 === 0 ? left : right).push(entry));

  return { top, bottom, left, right };
}

function buildBoxContent(entry) {
  return `<i class="fa-fw ${entry.data.icon} option-icon" ${
    entry.data.iconColor ? `style="color:${entry.data.iconColor}"` : ""
  }></i><p class="option-label">${entry.data.label}</p>`;
}

// direction is which edge of the box comes to a point, i.e. which way it
// points - "down"/"up" for the top/bottom slots, "right"/"left" for the
// left/right columns (always pointing back toward the dot). The point is
// part of the box's own outline (clip-path), not a separate element.
function createBox(entry, x, y, direction) {
  const el = document.createElement("div");
  el.className = "radial-option";
  el.style.transform = `translate(calc(-50% + ${x}px), calc(-50% + ${y}px))`;

  el.innerHTML = `<div class="option-box point-${direction}">${buildBoxContent(entry)}</div>`;
  el.addEventListener("click", () => confirmSelection(entry));
  radialOptions.appendChild(el);
}

// Builds the cross: a box above the dot, one below, and two stacked columns
// to either side - a visible cursor is used, plain hover highlights the box
// you're over, click selects it.
function renderBase() {
  radialOptions.innerHTML = "";

  const { top, bottom, left, right } = assignSlots();

  if (top) createBox(top, 0, -VERTICAL_OFFSET, "down");
  if (bottom) createBox(bottom, 0, VERTICAL_OFFSET, "up");

  left.forEach((entry, i) => {
    const y = (i - (left.length - 1) / 2) * ROW_GAP;
    createBox(entry, -COLUMN_OFFSET, y, "right");
  });

  right.forEach((entry, i) => {
    const y = (i - (right.length - 1) / 2) * ROW_GAP;
    createBox(entry, COLUMN_OFFSET, y, "left");
  });
}

window.addEventListener("message", (event) => {
  switch (event.data.event) {
    case "visible": {
      list = [];
      radialOptions.innerHTML = "";
      radialOptions.classList.remove("visible");
      dot.className = "idle";
      body.style.visibility = event.data.state ? "visible" : "hidden";
      return;
    }

    case "leftTarget": {
      list = [];
      radialOptions.innerHTML = "";
      radialOptions.classList.remove("visible");
      dot.className = "idle";
      return;
    }

    case "setTarget": {
      list = flattenOptions(event.data);
      dot.className = list.length ? "active" : "idle";
      renderBase();
      radialOptions.classList.toggle("visible", list.length > 0);
    }
  }
});
