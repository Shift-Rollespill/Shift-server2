import React from "react";
import { allowedSlot, range, slotState } from "./catalog";
import { allowedItem } from "./commerce.js";
import { SelectRow, Stepper, ColorPicker, nearest } from "./ui.jsx";

// Drawables a slot may step through: game range minus blacklist and, in shops,
// minus items the store does not sell (the item already worn always stays).
export function slotValues(key, data, settings, context) {
  const s = slotState(key, data, settings);
  if (!s.settings) return { s, values: [] };
  const values = range(
    s.settings.drawable,
    s.settings.blacklist?.drawables || [],
  ).filter((d) => d === s.value.drawable || allowedItem(context, s.field, s.id, d));
  return { s, values };
}
export function step(values, current, direction) {
  if (!values.length) return current;
  const i = values.indexOf(current);
  if (i < 0) return values[direction > 0 ? 0 : values.length - 1];
  return values[(i + direction + values.length) % values.length];
}
// Raw GTA ids: components show "d / max" (0 is usually "none"),
// props show "-1" (none) as 0 and shift the rest up by one.
function display(s) {
  const max = s.settings?.drawable?.max ?? 0;
  return s.kind === "prop"
    ? `${s.value.drawable + 1} / ${max + 1}`
    : `${s.value.drawable} / ${max}`;
}

// Rows of one tab (Klær or Annet) that this place allows and the game has.
export function visibleRows(list, config, settings) {
  return list.filter(
    (k) => allowedSlot(k, config) && slotState(k, { components: [], props: [] }, settings).settings,
  );
}

export default function Clothing({
  rows,
  data,
  settings,
  context,
  metadata,
  gender,
  marked,
  onMark,
  onChoose,
  t,
}) {
  return rows.map((key) => {
    const { s, values } = slotValues(key, data, settings, context);
    const isMarked = marked === key;
    const textures =
      isMarked && !(s.kind === "prop" && s.value.drawable < 0)
        ? range(s.settings.texture, s.settings.blacklist?.textures || [])
        : [];
    return (
      <React.Fragment key={key}>
        <SelectRow
          id={key}
          icon={key}
          label={t(`row_${key}`)}
          marked={isMarked}
          onMark={() => onMark(key)}
        >
          <Stepper
            label={t(`row_${key}`)}
            t={t}
            value={display(s)}
            onPrev={() => {
              onMark(key);
              onChoose(key, step(values, s.value.drawable, -1), 0);
            }}
            onNext={() => {
              onMark(key);
              onChoose(key, step(values, s.value.drawable, 1), 0);
            }}
            onEnter={(n) => {
              onMark(key);
              // Props show "none" (-1) as 0, so the typed number is one above the id.
              const drawable = nearest(values, s.kind === "prop" ? n - 1 : n);
              if (drawable !== undefined && drawable !== s.value.drawable) onChoose(key, drawable, 0);
            }}
          />
        </SelectRow>
        {textures.length > 0 && (
          <ColorPicker
            title={t("color")}
            t={t}
            value={s.value.texture}
            onChange={(texture) => onChoose(key, s.value.drawable, texture)}
            items={textures.map((id) => ({
              id,
              number: id + 1,
              color:
                metadata[`${gender}/${s.kind}/${s.id}/${s.value.drawable}/${id}`]?.color,
            }))}
          />
        )}
      </React.Fragment>
    );
  });
}
