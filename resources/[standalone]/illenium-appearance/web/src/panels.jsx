// v5 category panels: Ansikt og kropp, Ansiktsjusteringer, Detaljer, Hår, Tatoveringer.
// Klær and Annet live in Clothing.jsx. Every panel fills `nav` so the keyboard works
// the same everywhere: ↑/↓ marks the next item, ←/→ steps it, Enter toggles.
import React, { useState } from "react";
import { range, faceGroups } from "./catalog";
import { eyeColors, fathers, mothers, parentPortrait } from "./heritage.js";
import {
  SelectRow,
  Stepper,
  ColorPicker,
  RangeSlider,
  ABSlider,
  CheckRow,
  HeadTile,
  TitleStrip,
  nearest,
} from "./ui.jsx";

const rgb = (c) => (Array.isArray(c) ? `rgb(${c.join(",")})` : undefined);
const percent = (v) => `${Math.round((v ?? 0) * 100)} %`;
const round = (v) => Math.round(v * 100) / 100;
export function cycle(values, current, dir) {
  if (!values.length) return current;
  const i = values.indexOf(current);
  if (i < 0) return values[dir > 0 ? 0 : values.length - 1];
  return values[(i + dir + values.length) % values.length];
}
const clamp = (v, s) => Math.min(s?.max ?? 1, Math.max(s?.min ?? 0, round(v)));

// Sub-categories (icon row) per tab, in Figma order.
export function subTabsFor(tab, config, freemode) {
  if (tab === "faceBody")
    return [
      ...(config.ped ? [{ id: "bodyType", icon: "person" }, { id: "presets", icon: "users" }] : []),
      ...(config.headBlend && freemode
        ? [
            { id: "heritage", icon: "face" },
            { id: "eyeColor", icon: "eye" },
            { id: "skin", icon: "skin" },
            { id: "variation", icon: "dna" },
          ]
        : []),
    ];
  if (tab === "faceAdjustments")
    return Object.keys(faceGroups).map((id) => ({
      id,
      icon: { nose: "nose", brows: "brow", cheeks: "cheeks", eyes: "eye", lips: "lips", jaw: "jaw", chin: "chin", neck: "neck" }[id],
    }));
  if (tab === "hair")
    return [
      { id: "hairstyle", icon: "hair" },
      { id: "eyebrows", icon: "eyebrow" },
      { id: "beard", icon: "beard" },
      { id: "chestHair", icon: "person" },
    ];
  return [];
}

// ---------- Ansikt og kropp ----------
const freemodeModels = ["mp_m_freemode_01", "mp_f_freemode_01"];
const heritageModes = {
  heritage: { fields: ["shapeFirst", "shapeSecond"], mix: "shapeMix", title: "faceResemblance", grid: "parentFaces", cards: ["parentA", "parentB"] },
  skin: { fields: ["skinFirst", "skinSecond"], mix: "skinMix", title: "skinResemblance", grid: "parentSkin", cards: ["parentA", "parentB"] },
  variation: { fields: ["shapeThird", "skinThird"], mix: "thirdMix", title: "geneticVariation", grid: "variationHeads", cards: ["shape", "skin"] },
};
const parentIds = [...fathers, ...mothers].sort((a, b) => a - b);

function Heritage({ mode, data, settings, t, set, nav, marked, mark }) {
  const m = heritageModes[mode];
  const [active, setActive] = useState(m.fields[0]);
  const value = data.headBlend || {};
  const s = settings.headBlend || {};
  const ids = parentIds.filter((id) => id >= (s[active]?.min ?? 0) && id <= (s[active]?.max ?? 45));
  nav.items = [...m.fields, m.mix];
  nav.step = (id, dir) => {
    if (id === m.mix) set("headBlend", m.mix, clamp((value[m.mix] ?? 0.5) + dir * 0.05, s[m.mix]));
    else {
      setActive(id);
      set("headBlend", id, cycle(ids, value[id] ?? 0, dir));
    }
  };
  nav.onMark = (id) => m.fields.includes(id) && setActive(id);
  return (
    <>
      <TitleStrip title={t(m.title)} />
      <div className="parent-cards" data-row={m.fields[0]}>
        {m.fields.map((field, i) => (
          <HeadTile
            key={field}
            large
            id={value[field] ?? 0}
            image={parentPortrait(value[field] ?? 0)}
            caption={t(m.cards[i])}
            selected={active === field}
            onClick={() => {
              setActive(field);
              mark(field);
            }}
          />
        ))}
      </div>
      {mode === "variation" ? (
        <RangeSlider
          id={m.mix}
          title={t("influence")}
          counter={percent(value[m.mix])}
          low={t("weak")}
          high={t("strong")}
          value={value[m.mix] ?? 0}
          min={s[m.mix]?.min ?? 0}
          max={s[m.mix]?.max ?? 1}
          step={0.01}
          marked={marked === m.mix}
          onMark={() => mark(m.mix)}
          onChange={(v) => set("headBlend", m.mix, v)}
        />
      ) : (
        <ABSlider
          id={m.mix}
          label={t(m.title)}
          value={value[m.mix] ?? 0.5}
          marked={marked === m.mix}
          onMark={() => mark(m.mix)}
          onChange={(v) => set("headBlend", m.mix, v)}
        />
      )}
      <div className="spacer" />
      <TitleStrip title={t(m.grid)} counter={`${value[active] ?? 0} / ${s[active]?.max ?? 45}`} />
      <div className="head-grid">
        {ids.map((id) => (
          <HeadTile
            key={id}
            id={id}
            image={parentPortrait(id)}
            selected={value[active] === id}
            onClick={() => set("headBlend", active, id)}
          />
        ))}
      </div>
    </>
  );
}

export function FaceBody({ sub, data, settings, t, set, changeModel, nav, marked, mark }) {
  if (sub === "bodyType" || sub === "presets") {
    const models = sub === "bodyType" ? freemodeModels : settings.ped?.model?.items || [];
    const i = models.indexOf(data.model);
    const label = (m) => (m === freemodeModels[0] ? t("male") : m === freemodeModels[1] ? t("female") : m);
    nav.items = ["model"];
    nav.step = (_, dir) => changeModel(cycle(models, data.model, dir));
    return (
      <>
        {sub === "presets" && <TitleStrip title={t("model")} counter={label(data.model)} />}
        <SelectRow id="model" icon={sub === "bodyType" ? "person" : "users"} label={t(sub === "bodyType" ? "bodyType" : "model")} marked onMark={() => mark("model")}>
          <Stepper
            t={t}
            label={t(sub)}
            value={sub === "bodyType" ? label(data.model) : `${i + 1} / ${models.length}`}
            onPrev={() => changeModel(cycle(models, data.model, -1))}
            onNext={() => changeModel(cycle(models, data.model, 1))}
            onEnter={sub === "bodyType" ? undefined : (n) => changeModel(models[Math.min(models.length, Math.max(1, n)) - 1])}
          />
        </SelectRow>
      </>
    );
  }
  if (sub === "eyeColor") {
    const max = settings.eyeColor?.max ?? 30;
    const items = eyeColors.slice(0, max + 1).map((color, id) => ({ id, color, number: id + 1 }));
    nav.items = ["eyeColor"];
    nav.step = (_, dir) => set("eyeColor", null, cycle(items.map((x) => x.id), data.eyeColor, dir));
    return <ColorPicker t={t} title={t("eyeColor")} items={items} value={data.eyeColor} onChange={(v) => set("eyeColor", null, v)} />;
  }
  return <Heritage key={sub} mode={sub} data={data} settings={settings} t={t} set={set} nav={nav} marked={marked} mark={mark} />;
}

// ---------- Ansiktsjusteringer ----------
export function FaceAdjust({ sub, data, settings, t, set, nav, marked, mark }) {
  const keys = faceGroups[sub] || [];
  nav.items = keys;
  nav.step = (k, dir) => {
    const s = settings.faceFeatures?.[k];
    set("faceFeatures", k, clamp((data.faceFeatures?.[k] ?? 0) + dir * (s?.factor ?? 0.1), s));
  };
  return keys.map((k, i) => {
    const s = settings.faceFeatures?.[k] || { min: -1, max: 1, factor: 0.1 };
    const [title, low, high] = t(`f_${k}`).split("|");
    return (
      <React.Fragment key={k}>
        {i > 0 && <div className="spacer" />}
        <RangeSlider
          id={k}
          title={title}
          low={low}
          high={high}
          value={data.faceFeatures?.[k] ?? 0}
          min={s.min}
          max={s.max}
          step={s.factor ?? 0.1}
          marked={marked === k}
          onMark={() => mark(k)}
          onChange={(v) => set("faceFeatures", k, v)}
        />
      </React.Fragment>
    );
  });
}

// ---------- Detaljer (and the overlay parts of Hår) ----------
export const detailRows = [
  ["makeUp", "eye"],
  ["blush", "cheeks"],
  ["lipstick", "lips"],
  ["ageing", "dna"],
  ["complexion", "skin"],
  ["moleAndFreckles", "face"],
  ["blemishes", "face"],
  ["sunDamage", "skin"],
  ["bodyBlemishes", "person"],
];

function overlayState(k, data, settings) {
  const value = data.headOverlays?.[k];
  const s = settings.headOverlays?.[k];
  if (!value || !s) return null;
  const current = value.opacity === 0 ? -1 : value.style;
  return { value, s, current, values: [-1, ...range(s.style)] };
}
function overlayStep(k, data, settings, dir, set) {
  const o = overlayState(k, data, settings);
  if (!o) return;
  const next = cycle(o.values, o.current, dir);
  set("headOverlays", k, { ...o.value, style: Math.max(0, next), opacity: next < 0 ? 0 : o.value.opacity || 1 });
}

function OverlayRow({ k, icon, data, settings, t, set, marked, mark }) {
  const o = overlayState(k, data, settings);
  if (!o) return null;
  const label = t(`o_${k}`);
  const update = (patch) => set("headOverlays", k, { ...o.value, ...patch });
  return (
    <>
      <SelectRow id={k} icon={icon} label={label} marked={marked} onMark={() => mark(k)}>
        <Stepper
          t={t}
          label={label}
          value={`${o.current + 1} / ${(o.s.style?.max ?? 0) + 1}`}
          onPrev={() => {
            mark(k);
            overlayStep(k, data, settings, -1, set);
          }}
          onNext={() => {
            mark(k);
            overlayStep(k, data, settings, 1, set);
          }}
          onEnter={(n) => {
            mark(k);
            const next = nearest(o.values, n - 1);
            if (next === undefined || next === o.current) return;
            set("headOverlays", k, { ...o.value, style: Math.max(0, next), opacity: next < 0 ? 0 : o.value.opacity || 1 });
          }}
        />
      </SelectRow>
      {marked && o.s.color?.items && (
        <ColorPicker
          t={t}
          title={t("color")}
         
          value={o.value.color}
          items={o.s.color.items.map((c, id) => ({ id, color: rgb(c), number: id + 1 }))}
          onChange={(v) => update({ color: v })}
        />
      )}
      {marked && (
        <RangeSlider
          id={`${k}:opacity`}
          title={t("strength")}
          counter={percent(o.value.opacity)}
          low={t("weak")}
          high={t("strong")}
          value={o.value.opacity ?? 0}
          min={o.s.opacity?.min ?? 0}
          max={o.s.opacity?.max ?? 1}
          step={o.s.opacity?.factor ?? 0.1}
          onChange={(v) => update({ opacity: v })}
        />
      )}
    </>
  );
}

export function Details({ data, settings, t, set, nav, marked, mark }) {
  const rows = detailRows.filter(([k]) => overlayState(k, data, settings));
  nav.items = rows.map(([k]) => k);
  nav.step = (k, dir) => overlayStep(k, data, settings, dir, set);
  return rows.map(([k, icon]) => (
    <OverlayRow key={k} k={k} icon={icon} data={data} settings={settings} t={t} set={set} marked={marked === k} mark={mark} />
  ));
}

// ---------- Hår ----------
export function Hair({ sub, data, settings, t, set, changeHair, nav, mark }) {
  if (sub !== "hairstyle") {
    const icon = { eyebrows: "eyebrow", beard: "beard", chestHair: "person" }[sub];
    nav.items = [sub];
    nav.step = (k, dir) => overlayStep(k, data, settings, dir, set);
    return <OverlayRow k={sub} icon={icon} data={data} settings={settings} t={t} set={set} marked mark={mark} />;
  }
  const hs = settings.hair || {};
  const styles = range(hs.style, hs.blacklist?.drawables || []);
  const textures = range(hs.texture, hs.blacklist?.textures || []);
  const colors = (items) => (items || []).map((c, id) => ({ id, color: rgb(c), number: id + 1 }));
  nav.items = ["hairstyle", ...(textures.length > 1 ? ["hairTexture"] : [])];
  nav.step = (k, dir) =>
    k === "hairstyle"
      ? changeHair({ style: cycle(styles, data.hair.style, dir), texture: 0 })
      : changeHair({ texture: cycle(textures, data.hair.texture, dir) });
  return (
    <>
      <SelectRow id="hairstyle" icon="hair" label={t("hairstyle")} marked onMark={() => mark("hairstyle")}>
        <Stepper
          t={t}
          label={t("hairstyle")}
          value={`${data.hair.style} / ${hs.style?.max ?? 0}`}
          onPrev={() => changeHair({ style: cycle(styles, data.hair.style, -1), texture: 0 })}
          onNext={() => changeHair({ style: cycle(styles, data.hair.style, 1), texture: 0 })}
          onEnter={(n) => {
            const style = nearest(styles, n);
            if (style !== undefined && style !== data.hair.style) changeHair({ style, texture: 0 });
          }}
        />
      </SelectRow>
      <ColorPicker t={t} title={t("hairColor")} items={colors(hs.color?.items)} value={data.hair.color} onChange={(v) => set("hair", "color", v)} />
      <ColorPicker t={t} title={t("highlight")} items={colors(hs.highlight?.items)} value={data.hair.highlight} onChange={(v) => set("hair", "highlight", v)} />
      {textures.length > 1 && (
        <SelectRow id="hairTexture" icon="hair" label={t("variant")} marked={false} onMark={() => mark("hairTexture")}>
          <Stepper
            t={t}
            label={t("variant")}
            value={`${textures.indexOf(data.hair.texture) + 1} / ${textures.length}`}
            onPrev={() => changeHair({ texture: cycle(textures, data.hair.texture, -1) })}
            onNext={() => changeHair({ texture: cycle(textures, data.hair.texture, 1) })}
            onEnter={(n) => changeHair({ texture: textures[Math.min(textures.length, Math.max(1, n)) - 1] })}
          />
        </SelectRow>
      )}
    </>
  );
}

// ---------- Tatoveringer ----------
export const tattooGroups = [
  { id: "head", zones: ["ZONE_HEAD"], camera: "head" },
  { id: "torso", zones: ["ZONE_TORSO"], camera: "body" },
  { id: "arms", zones: ["ZONE_LEFT_ARM", "ZONE_RIGHT_ARM"], camera: "body" },
  { id: "legs", zones: ["ZONE_LEFT_LEG", "ZONE_RIGHT_LEG"], camera: "bottom" },
];

export function Tattoos({ sub, data, settings, context, t, nav, marked, mark, setSub, preview, previewOpacity, toggle }) {
  const group = tattooGroups.find((g) => g.id === sub) || tattooGroups[0];
  const owned = (zone, name) => (data.tattoos?.[zone] || []).some((x) => x.name === name);
  const price = (item) => {
    const cost = item.cost ?? context.tattooCost;
    return context.chargePerTattoo && cost > 0 ? `$${Number(cost).toLocaleString("en-US")}` : null;
  };
  const rows = group.zones.flatMap((zone) => (settings.tattoos?.items?.[zone] || []).map((item) => ({ zone, item, id: `${zone}:${item.name}` })));
  const markedRow = rows.find((r) => r.id === marked);
  const groupIds = tattooGroups.map((g) => g.id);
  nav.items = ["zone", ...rows.map((r) => r.id)];
  nav.step = (id, dir) => id === "zone" && setSub(cycle(groupIds, group.id, dir));
  nav.toggle = (id) => {
    const r = rows.find((x) => x.id === id);
    if (r) toggle(r.item, owned(r.zone, r.item.name));
  };
  nav.onMark = (id) => {
    const r = rows.find((x) => x.id === id);
    if (r) preview(r.item, owned(r.zone, r.item.name));
  };
  return (
    <>
      <SelectRow id="zone" icon="pin" label={t("zone")} marked={marked === "zone"} onMark={() => mark("zone")}>
        <Stepper
          t={t}
          label={t("zone")}
          value={t(`tz_${group.id}`)}
          onPrev={() => setSub(cycle(groupIds, group.id, -1))}
          onNext={() => setSub(cycle(groupIds, group.id, 1))}
        />
      </SelectRow>
      {group.zones.map((zone) => {
        const items = settings.tattoos?.items?.[zone] || [];
        const count = (data.tattoos?.[zone] || []).length;
        return (
          <React.Fragment key={zone}>
            <div className="spacer" />
            <TitleStrip title={t(`zone_${zone}`)} counter={t("selectedCount").replace("{n}", count)} />
            {items.map((item) => {
              const id = `${zone}:${item.name}`;
              const has = owned(zone, item.name);
              return (
                <CheckRow
                  key={id}
                  id={id}
                  label={item.label}
                  price={!has ? price(item) : null}
                  checked={has}
                  marked={marked === id}
                  onMark={() => mark(id)}
                  onToggle={() => {
                    mark(id);
                    toggle(item, has);
                  }}
                />
              );
            })}
          </React.Fragment>
        );
      })}
      {markedRow && !owned(markedRow.zone, markedRow.item.name) && (
        <>
          <div className="spacer" />
          <RangeSlider
            id="tattooOpacity"
            title={t("visibility")}
            counter={percent(previewOpacity)}
            low={t("weak")}
            high={t("full")}
            value={previewOpacity}
            min={settings.tattoos?.opacity?.min ?? 0.1}
            max={settings.tattoos?.opacity?.max ?? 1}
            step={settings.tattoos?.opacity?.factor ?? 0.1}
            onChange={(v) => preview({ ...markedRow.item, opacity: v }, false)}
          />
        </>
      )}
    </>
  );
}
