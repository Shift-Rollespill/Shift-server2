import React, { Fragment, useState, useRef } from "react";
import { Icon, spinner } from "./icons.jsx";

export const Key = ({ children, dark }) => (
  <span className={`key ${dark ? "dark" : ""}`}>{children}</span>
);

export function TabBar({ tabs, active, onSelect, t, showKeys }) {
  return (
    <nav className="tabbar" aria-label={t("categories")}>
      {showKeys && (
        <span className="key-box">
          <Key>Q</Key>
        </span>
      )}
      {tabs.map((k) => (
        <button
          key={k}
          className={`tab ${k === active ? "active" : ""}`}
          aria-pressed={k === active}
          onClick={() => onSelect(k)}
        >
          {t(k)}
        </button>
      ))}
      {showKeys && (
        <span className="key-box">
          <Key>E</Key>
        </span>
      )}
    </nav>
  );
}

// [KEY] TEXT / [KEY] TEXT / …
export function KeyStrip({ items }) {
  return (
    <div className="keystrip">
      {items.map(([key, text], i) => (
        <Fragment key={key}>
          {i > 0 && <span className="slash">/</span>}
          <span className="hint">
            <Key>{key}</Key>
            {text}
          </span>
        </Fragment>
      ))}
    </div>
  );
}

// Open hint out in the world (Figma 88:2): bottom right, grows to the left.
export function OpenHint({ items }) {
  return (
    <div className="open-hint" role="status">
      {items.map(([key, text], i) => (
        <Fragment key={key}>
          {i > 0 && <span className="slash">/</span>}
          <span className="hint">
            <span className="key">{key}</span>
            {text}
          </span>
        </Fragment>
      ))}
    </div>
  );
}

export function MenuTitle({ title, sub, onBack, t }) {
  return (
    <div className="menu-title">
      {onBack && (
        <button className="back" aria-label={t("back")} onClick={onBack}>
          <Icon name="left" size={18} />
        </button>
      )}
      <div className="name">
        <h1>{title}</h1>
        {sub && (
          <>
            <span className="slash">/</span>
            <span className="sub">{sub}</span>
          </>
        )}
      </div>
    </div>
  );
}

// The allowed value closest to a typed number (blacklisted / unsold items are skipped).
export function nearest(values, target) {
  if (!values.length || !Number.isFinite(target)) return undefined;
  return values.reduce((best, v) => (Math.abs(v - target) < Math.abs(best - target) ? v : best), values[0]);
}

// ‹ value › — arrows are clickable on every row, not only the marked one.
// With onEnter, a double-click on the number opens a field: Enter/leaving it chooses, Esc cancels.
export function Stepper({ value, onPrev, onNext, onEnter, label, t }) {
  const [editing, setEditing] = useState(null);
  const done = useRef(false);
  function finish(commit) {
    if (done.current) return;
    done.current = true;
    const n = parseInt(editing, 10);
    setEditing(null);
    if (commit && Number.isFinite(n)) onEnter(n);
  }
  return (
    <div className="stepper">
      <button
        aria-label={`${label} ${t("previous")}`}
        onClick={(e) => {
          e.stopPropagation();
          onPrev();
        }}
      >
        <Icon name="left" size={18} />
      </button>
      {editing != null ? (
        <input
          className="value-input"
          aria-label={`${label} ${t("typeNumber")}`}
          inputMode="numeric"
          autoFocus
          value={editing}
          onFocus={(e) => e.target.select()}
          onChange={(e) => setEditing(e.target.value.replace(/[^0-9]/g, "").slice(0, 4))}
          onKeyDown={(e) => {
            e.stopPropagation();
            if (e.key === "Enter" || e.key === "Tab") {
              e.preventDefault();
              finish(true);
            } else if (e.key === "Escape") {
              e.preventDefault();
              finish(false);
            }
          }}
          onBlur={() => finish(true)}
          onPointerDown={(e) => e.stopPropagation()}
        />
      ) : (
        <span
          className={`value ${onEnter ? "editable" : ""}`}
          title={onEnter ? t("doubleClickNumber") : undefined}
          // Clicking the number does not mark the row: marking can close a colour field
          // above and move the row away between the two clicks. onEnter marks it instead.
          onPointerDown={onEnter ? (e) => e.stopPropagation() : undefined}
          onDoubleClick={
            onEnter
              ? (e) => {
                  e.stopPropagation();
                  done.current = false;
                  setEditing(String(value).split("/")[0].trim());
                }
              : undefined
          }
        >
          {value}
        </span>
      )}
      <button
        aria-label={`${label} ${t("next")}`}
        onClick={(e) => {
          e.stopPropagation();
          onNext();
        }}
      >
        <Icon name="right" size={18} />
      </button>
    </div>
  );
}

export function SelectRow({ id, icon, label, marked, onMark, children }) {
  return (
    <div
      className={`row ${marked ? "marked" : ""}`}
      data-row={id}
      aria-current={marked || undefined}
      onPointerDown={onMark}
    >
      <span className="edge" />
      <Icon name={icon} />
      <span className="label">{label}</span>
      {children}
    </div>
  );
}

export const TitleStrip = ({ title, counter }) => (
  <div className="strip">
    <span>{title}</span>
    {counter != null && <span className="value">{counter}</span>}
  </div>
);

// One colour component for hair, make-up and clothing.
// items: [{ id, color? , number? }] — color is a CSS colour, number is shown when no colour is known.
export function ColorPicker({ title, items, value, onChange, t }) {
  const index = items.findIndex((x) => x.id === value);
  return (
    <div className="colors">
      <TitleStrip
        title={title}
        counter={`${index < 0 ? "–" : index + 1} / ${items.length}`}
      />
      <div className="swatches">
        {items.map((item) => (
          <button
            key={item.id}
            className={`swatch ${item.id === value ? "selected" : ""}`}
            aria-pressed={item.id === value}
            aria-label={`${title} ${item.number ?? item.id}`}
            onClick={() => onChange(item.id)}
          >
            <span
              className={`chip ${item.color ? "" : "numbered"}`}
              style={item.color ? { background: item.color } : undefined}
            >
              {!item.color && item.number}
            </span>
          </button>
        ))}
      </div>
    </div>
  );
}

export function Bottom({ price, onConfirm, t, disabled }) {
  return (
    <div className="bottom">
      <div className="price">
        <span>{t("totalPrice")}</span>
        <strong>{price}</strong>
      </div>
      <button className="confirm" disabled={disabled} onClick={onConfirm}>
        {t("confirm")}
        <Icon name="confirm" size={20} />
      </button>
    </div>
  );
}

// Lines in from both edges → meet → band opens → content. `instant` skips the line intro.
export function Band({ height = 260, accent = true, instant, contentClass = "", children }) {
  return (
    <div className="band-layer" role="dialog" aria-modal="true">
      {!instant && <span className="band-line left" />}
      {!instant && <span className="band-line right" />}
      <div className={`band ${instant ? "instant" : ""}`} style={{ "--band": `${height}px` }}>
        {accent && <span className="accent" />}
        <div className={`band-content ${contentClass}`}>{children}</div>
      </div>
    </div>
  );
}

export function ConfirmBand({ title, text, error, primary, secondary, busy }) {
  return (
    <Band>
      <h2>{title}</h2>
      <p className={error ? "error" : ""}>{error || text}</p>
      <div className="band-buttons">
        <button className="primary" data-band-primary disabled={busy} onClick={primary.onClick}>
          {primary.label}
          <Key dark>{primary.key}</Key>
        </button>
        <button className="secondary" disabled={busy} onClick={secondary.onClick}>
          {secondary.label}
          <Key>{secondary.key}</Key>
        </button>
      </div>
    </Band>
  );
}

// Short message in the band, no buttons (used before handing the player back).
export function MessageBand({ title, text }) {
  return (
    <Band height={150} accent={false} instant>
      <h2 className="small">{title}</h2>
      <p className="error">{text}</p>
    </Band>
  );
}

export function WaitBand({ title }) {
  return (
    <Band height={150} accent={false} instant contentClass="wait-content">
      <h2>{title}</h2>
      <img className="spinner" src={spinner} alt="" draggable="false" />
    </Band>
  );
}

// Icon row under the heading (DESIGN.md «Underkategorier»). Active = white with black icon.
export function SubTabs({ items, active, onSelect }) {
  return (
    <div className="subtabs">
      {items.map((item) => (
        <button
          key={item.id}
          className={item.id === active ? "active" : ""}
          aria-pressed={item.id === active}
          aria-label={item.label}
          title={item.label}
          onClick={() => onSelect(item.id)}
        >
          <Icon name={item.icon} />
        </button>
      ))}
    </div>
  );
}

// Strip + field with a word at each end (DESIGN.md «Slider»).
export function RangeSlider({ id, title, counter, low, high, value = 0, min = 0, max = 1, step = 0.01, onChange, marked, onMark }) {
  const pct = max > min ? ((value - min) / (max - min)) * 100 : 0;
  return (
    <div className={`slider ${marked ? "marked" : ""}`} data-row={id} onPointerDown={onMark}>
      <TitleStrip title={title} counter={counter} />
      <div className="slider-field">
        <span>{low}</span>
        <input
          type="range"
          aria-label={title}
          min={min}
          max={max}
          step={step}
          value={value}
          style={{ "--pct": `${pct}%` }}
          onChange={(e) => onChange(+e.target.value)}
        />
        <span>{high}</span>
      </div>
    </div>
  );
}

// A–B slider with a percentage bubble over the knob (DESIGN.md «A–B-slider»).
export function ABSlider({ id, value = 0.5, onChange, label, marked, onMark }) {
  const pct = Math.round(value * 100);
  return (
    <div className={`ab-slider ${marked ? "marked" : ""}`} data-row={id} onPointerDown={onMark}>
      <span>A</span>
      <div className="ab-track">
        <span className="bubble" style={{ left: `${pct}%` }}>{pct} %</span>
        <input
          type="range"
          aria-label={label}
          min={0}
          max={1}
          step={0.01}
          value={value}
          style={{ "--pct": `${pct}%` }}
          onChange={(e) => onChange(+e.target.value)}
        />
      </div>
      <span>B</span>
    </div>
  );
}

// Row with a 26 px tick box on the right (DESIGN.md «Avkrysningsrad»).
export function CheckRow({ id, label, price, checked, marked, onMark, onToggle }) {
  return (
    <div className={`row check-row ${marked ? "marked" : ""}`} data-row={id} onPointerDown={onMark}>
      <span className="edge" />
      <span className="label">{label}</span>
      {price && <span className="row-price">{price}</span>}
      <button
        className={`tick ${checked ? "checked" : ""}`}
        aria-pressed={!!checked}
        aria-label={label}
        onPointerDown={(e) => e.stopPropagation()}
        onClick={onToggle}
      >
        {checked && <Icon name="check" size={16} />}
      </button>
    </div>
  );
}

// GTA head portrait with its number (DESIGN.md «Hoderute»).
export function HeadTile({ id, image, selected, onClick, large, caption }) {
  return (
    <button className={`head-tile ${large ? "large" : ""} ${selected ? "selected" : ""}`} aria-pressed={!!selected} onClick={onClick}>
      <span className="head-main">
        {image && <img src={image} alt="" draggable="false" />}
        <span className="head-number">{id}</span>
      </span>
      {caption && <span className="head-caption">{caption}</span>}
    </button>
  );
}

// Band with a code field or a text input (Figma 82:62 / 82:88, also used for names).
export function FieldBand({ title, text, error, value, onChange, placeholder, readOnly, primary, secondary, busy }) {
  return (
    <Band height={330}>
      <h2>{title}</h2>
      <p className={error ? "error" : ""}>{error || text}</p>
      <label className={`band-field ${readOnly ? "read-only" : ""}`}>
        {readOnly ? (
          <span className="code">{value}</span>
        ) : (
          <input
            autoFocus
            value={value}
            maxLength={50}
            placeholder={placeholder}
            onChange={(e) => onChange(e.target.value)}
          />
        )}
      </label>
      <div className="band-buttons">
        <button className="primary" data-band-primary disabled={busy} onClick={primary.onClick}>
          {primary.label}
          <Key dark>{primary.key}</Key>
        </button>
        <button className="secondary" disabled={busy} onClick={secondary.onClick}>
          {secondary.label}
          <Key>{secondary.key}</Key>
        </button>
      </div>
    </Band>
  );
}
