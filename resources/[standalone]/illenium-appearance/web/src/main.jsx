import "./oxTheme";
import {allowedItem, itemPrice, totalPrice} from "./commerce.js";
import { NativeMouseIcon, useNativeHints } from "./NativeHints.jsx";
import Heritage from "./Heritage.jsx";
import { eyeColors } from "./heritage.js";
import React, { useState, useEffect, useRef } from "react";
import { createRoot } from "react-dom/client";
import {
  Shirt,
  Hand,
  Watch,
  Glasses,
  Gem,
  Footprints,
  Scissors,
  UserRound,
  ScanFace,
  Paintbrush,
  Search,
  SlidersHorizontal,
  ChevronLeft,
  ChevronDown,
  ChevronUp,
  Check,
  Landmark,
  Mouse,
  Move,
  RotateCw,
  ZoomIn,
  Focus,
  CircleSlash,
  Eye,
  UsersRound,
  Dna,
  Backpack,
} from "lucide-react";
import {
  tabs,
  apparel,
  components,
  props,
  faceGroups,
  overlayKeys,
  zones,
  availableTabs,
  allowedSlot,
  range,
  cycleTab,
  photoCandidates,
  slotState,
} from "./catalog";
import { translator } from "./locales";
import { nui, preview } from "./nui";
import "./style.css";
if (preview) await import("./preview");

const clone = (v) => structuredClone(v);
const iconMap = {
  bodyType: UserRound, presets: UsersRound, heritage: ScanFace, eyeColor: Eye, skin: ScanFace, variation: Dna,
  outfits: Shirt,
  clothing: Shirt,
  upperAccessories: Gem,
  handAccessories: Hand,
  headAccessories: Glasses,
  jackets: Shirt,
  shirts: Shirt,
  lowerBody: UserRound,
  shoes: Footprints,
  bags: Backpack,
  upperBody: Hand,
  watches: Watch,
  bracelets: Gem,
  hats: UserRound,
  glasses: Glasses,
  ear: Gem,
  masks: ScanFace,
};
function Icon({ name, ...rest }) {
  const C =
    iconMap[name] ??
    (overlayKeys.includes(name)
      ? Paintbrush
      : name === "hair"
        ? Scissors
        : UserRound);
  return <C {...rest} />;
}
function Photo({ sources, label, none, t }) {
  const [index, setIndex] = useState(0),
    [loaded, setLoaded] = useState(false),
    signature = sources.join("|");
  useEffect(() => {
    setIndex(0);
    setLoaded(false);
  }, [signature]);
  return none ? (
    <CircleSlash className="empty-icon" />
  ) : index < sources.length ? (
    <img
      src={sources[index]}
      alt={label}
      style={{ opacity: loaded ? 1 : 0 }}
      loading="lazy"
      draggable="false"
      onLoad={() => setLoaded(true)}
      onError={() => {
        setLoaded(false);
        setIndex((i) => i + 1);
      }}
    />
  ) : (
    <span className="photo-missing">{t("photoMissing")}</span>
  );
}
function Tile({
  label,
  sources = [],
  selected,
  onClick,
  none,
  badge,
  t,
  disabled,
}) {
  return (
    <button
      type="button"
      data-tile
      className={`tile ${selected ? "selected" : ""}`}
      aria-pressed={!!selected}
      title={label}
      onClick={onClick}
      disabled={disabled}
    >
      <Photo sources={sources} label={label} none={none} t={t} />
      {badge > 1 && <b className="variant-count">{badge}</b>}
      <span className="tile-bottom">
        <span>{label}</span>
        {selected && <Check />}
      </span>
    </button>
  );
}
function Accordion({ label, children, initial = true }) {
  const [open, setOpen] = useState(initial);
  return (
    <section className="accordion">
      <button
        className={open ? "expanded" : ""}
        aria-expanded={open}
        onClick={() => setOpen(!open)}
      >
        {label}
        {open ? <ChevronUp /> : <ChevronDown />}
      </button>
      {open && children}
    </section>
  );
}
function Slider({
  label,
  value = 0,
  settings = { min: 0, max: 1, factor: 0.01 },
  onChange,
  percentage = false,
}) {
  const min = settings.min ?? 0,
    max = settings.max ?? 1,
    step = settings.factor ?? 1;
  return (
    <label className="slider-row">
      <span>
        {label}
        <output>{percentage ? `${Math.round(value * 100)}%` : Number(value).toFixed(step < 1 ? 2 : 0)}</output>
      </span>
      <div>
        <button
          aria-label={`${label} −`}
          onClick={() => onChange(Math.max(min, +(value - step).toFixed(2)))}
        >
          −
        </button>
        <input
          aria-label={label}
          type="range"
          min={min}
          max={max}
          step={step}
          value={value}
          onChange={(e) => onChange(+e.target.value)}
        />
        <button
          aria-label={`${label} +`}
          onClick={() => onChange(Math.min(max, +(value + step).toFixed(2)))}
        >
          +
        </button>
      </div>
    </label>
  );
}
function Swatches({ label, items = [], value, onChange }) {
  return (
    <Accordion label={label}>
      <div className="swatches">
        {items.map((rgb, i) => (
          <button
            key={i}
            style={{ backgroundColor: `rgb(${rgb.join(",")})` }}
            className={value === i ? "selected" : ""}
            aria-label={`${label} ${i}`}
            aria-pressed={value === i}
            onClick={() => onChange(i)}
          >
            {value === i && <Check />}
          </button>
        ))}
      </div>
    </Accordion>
  );
}

function App() {
  const [entering, setEntering] = useState(true);
  const [closing, setClosing] = useState(false);
  const entranceTimer = useRef(null);
  const [visible, setVisible] = useState(preview),
    [loading, setLoading] = useState(true),
    [error, setError] = useState("");
  const [data, setData] = useState(null),
    [settings, setSettings] = useState({}),
    [config, setConfig] = useState({}),
    [context, setContext] = useState({});
  const [tab, setTab] = useState("apparel"),
    [group, setGroup] = useState(null),
    [leaf, setLeaf] = useState(null),
    [rightTab, setRightTab] = useState("styles");
  const [search, setSearch] = useState(""),
    [selectedOnly, setSelectedOnly] = useState(false),
    [modal, setModal] = useState(null),
    [busy, setBusy] = useState(false),
    [tattoo, setTattoo] = useState(null);
  const [outfits, setOutfits] = useState([]),
    [outfitName, setOutfitName] = useState(""),
    [metadata, setMetadata] = useState({});
  const latest = useRef(null),
    lock = useRef(false),
    session = useRef(0),
    drag = useRef(null),
    cameraTick = useRef(0),
    pendingField = useRef(null);
  const freemode =
    !data || ["mp_m_freemode_01", "mp_f_freemode_01"].includes(data.model);
  const t = translator(context.locale || "nb"),
    enabled = availableTabs({
      ...config,
      headBlend: config.headBlend && freemode,
      faceFeatures: config.faceFeatures && freemode,
      headOverlays: config.headOverlays && freemode,
      tattoos: config.tattoos && freemode,
    });
  const gender = data?.model === "mp_f_freemode_01" ? "female" : "male";
  const base = context.photoBase || "https://cfx-nui-uz_AutoShot/shots";
  const photo = (kind, id, draw, texture = 0) =>
    context.photoIndex
      ? photoCandidates('', gender, kind, id, draw, texture).map(key => context.photoIndex[key.slice(1)]).filter(Boolean)
      : photoCandidates(base, gender, kind, id, draw, texture);
  const name = (kind, id, d, texture) =>
    metadata[
      `${gender}/${kind}/${id}/${d}${texture == null ? "" : `/${texture}`}`
    ]?.[context.locale === "nb" ? "labelNb" : "label"] ??
    (d === -1
      ? t("none")
      : `${t(texture != null ? "texture" : kind === "component" ? ({2:"hairItem",4:"bottomItem",6:"shoeItem",8:"topItem",11:"topItem"}[id] || "accessoryItem") : "accessoryItem")} #${texture ?? d}`);
  useEffect(() => {
    latest.current = data;
  }, [data]);
  useNativeHints(visible, entering, loading, closing, leaf || group);
  useEffect(() => () => clearTimeout(entranceTimer.current), []);
  async function load() {
    setClosing(false);
    setEntering(true);
    clearTimeout(entranceTimer.current);
    entranceTimer.current = setTimeout(() => setEntering(false), 650);
    const generation = ++session.current;
    lock.current = false;
    setBusy(false);
    setOutfitName("");
    setLoading(true);
    setError("");
    setModal(null);
    setGroup(null);
    setLeaf(null);
    setSearch("");
    setTattoo(null);
    try {
      const [a, b, c] = await Promise.all([
        nui("appearance_get_data"),
        nui("appearance_get_settings"),
        nui("appearance_get_context"),
      ]);
      if (generation !== session.current) return;
      a.appearanceData.tattoos = Array.isArray(a.appearanceData.tattoos)
        ? {}
        : a.appearanceData.tattoos || {};
      latest.current = a.appearanceData;
      setData(a.appearanceData);
      setSettings(b.appearanceSettings);
      setConfig(a.config);
      setContext(c);
      const available = availableTabs(a.config);
      setTab(
        available.includes("apparel") ? "apparel" : available[0] || "faceBody",
      );
      if (a.config.components || a.config.props) {
        const saved = await nui("appearance_get_outfits");
        if (generation === session.current)
          setOutfits(Array.isArray(saved) ? saved : []);
      }
    } catch (e) {
      if (generation === session.current) setError(t("error"));
      console.error(e);
    } finally {
      if (generation === session.current) setLoading(false);
    }
  }
  useEffect(() => {
    fetch("./catalog.json")
      .then((r) => (r.ok ? r.json() : {}))
      .then(setMetadata)
      .catch(() => {});
    const message = (e) => {
      if (e.data?.type === "appearance_native_hints") document.documentElement.classList.toggle("native-hints-ready",!!e.data.ready);
      if (e.data?.type === "appearance_display") {
        setVisible(true);
        load();
      }
      if (e.data?.type === "appearance_closing") { setEntering(false); setClosing(true); setModal(null); }
      if (e.data?.type === "appearance_hide") {
        ++session.current;
        setVisible(false);
        setModal(null);
        setData(null);
        latest.current = null;
      }
    };
    window.addEventListener("message", message);
    if (preview) load();
    return () => window.removeEventListener("message", message);
  }, []);
  async function action(fn) {
    if (lock.current) return;
    lock.current = true;
    setBusy(true);
    setError("");
    const generation = session.current;
    try {
      await fn();
    } catch (e) {
      if (generation === session.current) setError(t("error"));
      console.error(e);
    } finally {
      if (generation === session.current) {
        lock.current = false;
        setBusy(false);
      }
    }
  }
  function commit(next) {
    next.tattoos = Array.isArray(next.tattoos) ? {} : next.tattoos || {};
    latest.current = next;
    setData(next);
  }
  async function field(field, key, value, event) {
    pendingField.current = {
      field,
      key,
      value,
      event,
      generation: session.current,
    };
    if (lock.current) return;
    await action(async () => {
      while (pendingField.current) {
        const update = pendingField.current;
        pendingField.current = null;
        if (update.generation !== session.current || !latest.current) return;
        const next = clone(latest.current);
        if (update.key == null) next[update.field] = update.value;
        else next[update.field][update.key] = update.value;
        await nui(update.event, next[update.field]);
        if (update.generation === session.current) commit(next);
      }
    });
  }
  async function chooseSlot(key, drawable, texture = 0) {
    if (!allowedSlot(key, config)) return;
    await action(async () => {
      const next = clone(latest.current),
        s = slotState(key, next, settings);
      if (!s.settings || s.settings.blacklist?.drawables?.includes(drawable))
        return;
      const item = { [s.idKey]: s.id, drawable, texture };
      const refreshed = await nui(`appearance_change_${s.kind}`, item);
      const textures = range(
        refreshed.texture,
        refreshed.blacklist?.textures || [],
      );
      if (drawable >= 0 && !textures.includes(texture) && textures.length) {
        item.texture = textures[0];
        await nui(`appearance_change_${s.kind}`, item);
      }
      next[s.field] = [
        ...(next[s.field] || []).filter((x) => x[s.idKey] !== s.id),
        item,
      ];
      commit(next);
      setSettings((prev) => ({
        ...prev,
        [s.field]: prev[s.field].map((x) =>
          x[s.idKey] === s.id ? refreshed : x,
        ),
      }));
    });
  }
  function camera(key) {
    nui("appearance_set_camera", key).catch(console.error);
  }
  function clearTattooPreview() {
    if (tattoo)
      nui("appearance_delete_tattoo", latest.current?.tattoos || {}).catch(
        console.error,
      );
    setTattoo(null);
  }
  function changeTab(next) {
    if (busy || !next) return;
    clearTattooPreview();
    setTab(next);
    setGroup(null);
    setLeaf(null);
    setSearch("");
    setSelectedOnly(false);
    camera(next === "apparel" ? "default" : "head");
  }
  function openLeaf(key) {
    if (busy) return;
    clearTattooPreview();
    setLeaf(key);
    setSearch("");
    setSelectedOnly(false);
    setRightTab("styles");
    camera(
      ["hats","glasses","ear","masks"].includes(key) ? "head" : key === "shoes"
        ? "feet"
        : ["watches", "bracelets", "upperBody"].includes(key)
          ? "hands"
          : ["lowerBody", "ZONE_LEFT_LEG", "ZONE_RIGHT_LEG"].includes(key)
            ? "bottom"
            : tab === "apparel" || key === "ZONE_TORSO" || key?.includes("_ARM")
              ? "body"
              : "head",
    );
  }
  function back() {
    if (busy) return;
    if (modal) {
      setModal(null);
      return;
    }
    if (leaf) {
      setLeaf(null);
      clearTattooPreview();
      setSearch("");
    } else if (group) setGroup(null);
    else if (config.enableExit !== false) setModal("exit");
  }
  useEffect(() => {
    if (modal) document.querySelector(".modal-actions [data-modal-confirm]")?.focus();
  }, [modal]);
  useEffect(() => {
    if (!visible) return;
    const keydown = (e) => {
      const typing =
        ["INPUT", "TEXTAREA", "SELECT"].includes(e.target.tagName) ||
        e.target.isContentEditable;
      if (e.key === "Escape") {
        e.preventDefault();
        if (typing) e.target.blur();
        else back();
        return;
      }
      if (typing || loading || busy) return;
      if (modal) {
        if (e.key === "Tab") {
          e.preventDefault();
          const buttons = [
            ...document.querySelectorAll(
              ".modal-actions button:not(:disabled)",
            ),
          ];
          const current = buttons.indexOf(document.activeElement);
          buttons[
            (current + (e.shiftKey ? -1 : 1) + buttons.length) % buttons.length
          ]?.focus();
        }
        return;
      }
      if (e.code === "KeyQ" || e.code === "KeyE") {
        e.preventDefault();
        if (!e.repeat)
          changeTab(cycleTab(tab, e.code === "KeyQ" ? -1 : 1, enabled));
      }
      if (e.key === "Tab") {
        e.preventDefault();
        setModal("save");
      }
      if (e.key.startsWith("Arrow")) {
        e.preventDefault();
        const buttons = [
          ...document.querySelectorAll(
            ".left-panel button[data-nav]:not(:disabled), .left-panel [data-tile]:not(:disabled)",
          ),
        ];
        const i = buttons.indexOf(document.activeElement);
        const step =
          e.key === "ArrowDown"
            ? leaf
              ? 3
              : 1
            : e.key === "ArrowUp"
              ? leaf
                ? -3
                : -1
              : e.key === "ArrowLeft"
                ? -1
                : 1;
        buttons[
          Math.max(0, Math.min(buttons.length - 1, i < 0 ? 0 : i + step))
        ]?.focus();
      }
    };
    window.addEventListener("keydown", keydown);
    return () => window.removeEventListener("keydown", keydown);
  }, [
    visible,
    tab,
    enabled.join(","),
    leaf,
    group,
    modal,
    busy,
    loading,
    config.enableExit,
  ]);
  function cameraInput(value) {
    if (closing) return;
    if (value.mode !== "focus" && performance.now() - cameraTick.current < 16)
      return;
    cameraTick.current = performance.now();
    nui("appearance_camera_input", value).catch(console.error);
  }
  function slotGrid(key, textureMode = false, filter = false) {
    const s = slotState(key, data, settings);
    if (!s.settings) return <p className="empty-message">{t("noResults")}</p>;
    const values = range(
      textureMode ? s.settings.texture : s.settings.drawable,
      s.settings.blacklist?.[textureMode ? "textures" : "drawables"] || [],
    ).filter(d => textureMode || d === s.value.drawable || allowedItem(context,s.field,s.id,d));
    return (
      <div className="tile-grid" data-empty={t("noResults")}>
        {values
          .filter(
            (d) =>
              !filter ||
              ((!selectedOnly || d === s.value.drawable) &&
                `${name(s.kind, s.id, d)} ${d}`
                  .toLowerCase()
                  .includes(search.toLowerCase())),
          )
          .map((d) => (
            <Tile
              key={d}
              t={t}
              disabled={busy}
              none={(textureMode ? s.value.drawable : d) < 0}
              label={
                textureMode
                  ? name(s.kind, s.id, s.value.drawable, d)
                  : name(s.kind, s.id, d)+(context.pricing ? ` · ${itemPrice(context,s.field,s.id,d)}` : "")
              }
              sources={photo(
                s.kind,
                s.id,
                textureMode ? s.value.drawable : d,
                textureMode ? d : 0,
              )}
              selected={
                d === (textureMode ? s.value.texture : s.value.drawable)
              }
              onClick={() =>
                chooseSlot(
                  key,
                  textureMode ? s.value.drawable : d,
                  textureMode ? d : 0,
                )
              }
            />
          ))}
      </div>
    );
  }
  function overlayControls(key) {
    const value = data.headOverlays?.[key],
      s = settings.headOverlays?.[key];
    if (!value || !s) return null;
    const change = (k, v) =>
      field(
        "headOverlays",
        key,
        { ...latest.current.headOverlays[key], [k]: v },
        "appearance_change_head_overlay",
      );
    return (
      <>
        <Slider
          label={t("opacity")}
          value={value.opacity}
          settings={s.opacity}
          onChange={(v) => change("opacity", v)}
        />
        {s.color && (
          <>
            <Swatches
              label={t("color")}
              items={s.color.items}
              value={value.color}
              onChange={(v) => change("color", v)}
            />
            <Swatches
              label={t("secondColor")}
              items={s.color.items}
              value={value.secondColor}
              onChange={(v) => change("secondColor", v)}
            />
          </>
        )}
      </>
    );
  }
  function overlayGrid(key) {
    const value = data.headOverlays?.[key], setting = settings.headOverlays?.[key];
    if (!value || !setting) return null;
    return <div className="tile-grid" data-empty={t("noResults")}>
      {[-1,...range(setting.style)].filter(id=>(!selectedOnly||id===(value.opacity===0?-1:value.style))&&(t(key)+" "+id).toLowerCase().includes(search.toLowerCase())).map(id=><Tile key={id} t={t} disabled={busy} none={id<0} label={id<0?t("none"):t(key)+" #"+id} sources={photo("overlay",overlayKeys.indexOf(key),id)} selected={id===(value.opacity===0?-1:value.style)} onClick={()=>field("headOverlays",key,{...latest.current.headOverlays[key],style:Math.max(0,id),opacity:id<0?0:(value.opacity||1)},"appearance_change_head_overlay")}/>)}
    </div>;
  }

  function hairGrid() {
    return (
      <div className="tile-grid" data-empty={t("noResults")}>
        {range(settings.hair?.style, settings.hair?.blacklist?.drawables)
          .filter(
            (i) =>
              (!selectedOnly || i === data.hair.style) &&
              `${name("component",2,i)} ${i}`.toLowerCase().includes(search.toLowerCase()),
          )
          .map((i) => (
            <Tile
              key={i}
              t={t}
              label={name("component",2,i)}
              sources={photo("component", 2, i)}
              selected={data.hair.style === i}
              disabled={busy}
              onClick={() =>
                action(async () => {
                  const next = clone(latest.current);
                  next.hair.style = i;
                  next.hair.texture = 0;
                  const s = await nui("appearance_change_hair", next.hair);
                  commit(next);
                  setSettings((p) => ({ ...p, hair: s }));
                })
              }
            />
          ))}
      </div>
    );
  }
  function menuRows(keys, onClick) {
    return (
      <div className="menu-list">
        {keys.map((key, i) => (
          <button
            key={key}
            data-nav
            className={i === 0 ? "first" : ""}
            onClick={() => onClick(key)}
          >
            <Icon name={key} />
            <span>{t(key)}</span>
          </button>
        ))}
      </div>
    );
  }
  function groupKeys() {
    if (tab === "apparel")
      return Object.keys(apparel).filter((g) =>
        apparel[g].some((k) => allowedSlot(k, config)),
      );
    if (tab === "faceBody")
      return [
        ...(config.ped ? ["bodyType", "presets"] : []),
        ...(config.headBlend && freemode ? ["heritage", "eyeColor", "skin", "variation"] : []),
      ];
    if (tab === "faceAdjustments") return Object.keys(faceGroups);
    if (tab === "overlays")
      return overlayKeys.filter(
        (k) => !["beard", "eyebrows", "chestHair"].includes(k),
      );
    if (tab === "hair")
      return [
        "hairstyle",
        "beard",
        "eyebrows",
        "chestHair",
      ];
    return zones;
  }
  async function selectOutfit(outfit) {
    await action(async () => {
      const result = await nui("appearance_preview_outfit", outfit.id);
      if (!result?.appearanceData) throw new Error("Outfit unavailable");
      commit({
        ...latest.current,
        components: result.appearanceData.components,
        props: result.appearanceData.props,
      });
      setSettings(result.appearanceSettings);
    });
  }
  async function previewTattoo(item) {
    await action(async () => {
      await nui("appearance_preview_tattoo", {
        data: latest.current.tattoos || {},
        tattoo: item,
      });
      setTattoo({ ...item, opacity: item.opacity || 1 });
    });
  }
  async function tattooAction(remove = false) {
    await action(async () => {
      const next = clone(latest.current),
        zone = tattoo.zone;
      next.tattoos = next.tattoos || {};
      const existing = Array.isArray(next.tattoos[zone])
        ? next.tattoos[zone]
        : [];
      next.tattoos[zone] = existing.filter((x) => x.name !== tattoo.name);
      if (!remove) next.tattoos[zone].push(tattoo);
      const ok = await nui(
        remove ? "appearance_delete_tattoo" : "appearance_apply_tattoo",
        remove ? next.tattoos : { tattoo, updatedTattoos: next.tattoos },
      );
      if (ok !== true && ok !== 1 && ok?.ok !== true) {
        setError(t(ok?.error === 'funds' || ok === false ? 'tattooFunds' : 'tattooPaymentUnavailable'));
        return;
      }
      commit(next);
      setModal(null);
      setContext(await nui("appearance_get_context"));
    });
  }
  function contents() {
    if (!leaf)
      return menuRows(
        tab === "apparel" && group
          ? apparel[group].filter((k) => allowedSlot(k, config))
          : groupKeys(),
        (key) => (tab === "apparel" && !group ? setGroup(key) : openLeaf(key)),
      );
    if (tab === "apparel")
      return leaf === "savedOutfits" ? (
        <div className="outfit-list">
          {outfits
            .filter((o) => o.model === data.model)
            .map((o) => (
              <button key={o.id} data-nav onClick={() => selectOutfit(o)}>
                <Shirt />
                {o.name}
              </button>
            ))}
          {!outfits.some((o) => o.model === data.model) && (
            <p className="empty-message">{t("noOutfits")}</p>
          )}
        </div>
      ) : (
        slotGrid(leaf, false, true)
      );
    if (tab === "faceBody") {
      if (leaf === "eyeColor") return <div className="tile-grid">{range(settings.eyeColor).map(id=><Tile key={id} t={t} disabled={busy} label={t("eyeItem")+" #"+id} sources={[base+"/"+gender+"/eyes/"+id+".png"]} selected={data.eyeColor===id} onClick={()=>field("eyeColor",null,id,"appearance_change_eye_color")}/>)}</div>;
      if (leaf === "bodyType" || leaf === "presets") return <div className="model-list tile-grid">{(settings.ped?.model?.items||[]).filter(model=>leaf!=="bodyType"||["mp_m_freemode_01","mp_f_freemode_01"].includes(model)).map(model=><button data-tile key={model} className={"model-card "+(model===data.model?"selected":"")} disabled={busy} aria-pressed={model===data.model} onClick={()=>action(async()=>{const result=await nui("appearance_change_model",model);commit(result.appearanceData);setSettings(result.appearanceSettings);})}><strong>{model==="mp_m_freemode_01"?t("male"):model==="mp_f_freemode_01"?t("female"):model}</strong><span>{model===data.model&&<Check/>}</span></button>)}</div>;
      return <Heritage key={leaf} mode={leaf} value={data.headBlend} settings={settings.headBlend} t={t} Slider={Slider} busy={busy} onChange={(key,value)=>field("headBlend",key,value,"appearance_change_head_blend")}/>;
    }
    if (tab === "faceAdjustments")
      return (
        <div className="controls">
          {faceGroups[leaf]?.map((k) => (
            <Slider
              key={k}
              label={t(k)}
              value={data.faceFeatures?.[k]}
              settings={settings.faceFeatures?.[k]}
              onChange={(v) =>
                field("faceFeatures", k, v, "appearance_change_face_feature")
              }
            />
          ))}
          {leaf === "eyes" && (
            <div>
              <h2>{t("eyeColor")}</h2>
              <div className="swatches eye-swatches">
                {eyeColors
                  .slice(0, (settings.eyeColor?.max ?? 30) + 1)
                  .map((color, id) => (
                    <button
                      key={id}
                      style={{ backgroundColor: color }}
                      className={data.eyeColor === id ? "selected" : ""}
                      aria-label={t("eyeColor") + " " + id}
                      aria-pressed={data.eyeColor === id}
                      onClick={() =>
                        field(
                          "eyeColor",
                          null,
                          id,
                          "appearance_change_eye_color",
                        )
                      }
                    >
                      {data.eyeColor === id && <Check />}
                    </button>
                  ))}
              </div>
            </div>
          )}
        </div>
      );
    if (tab === "overlays" || overlayKeys.includes(leaf))
      return overlayGrid(leaf);
    if (tab === "hair") return hairGrid();
    if (tab === "tattoos")
      return (
        <div className="tile-grid" data-empty={t("noResults")}>
          {(settings.tattoos?.items?.[leaf] || [])
            .filter(
              (x) =>
                (!selectedOnly || x.name === tattoo?.name) &&
                x.label.toLowerCase().includes(search.toLowerCase()),
            )
            .map((item) => (
              <Tile
                key={item.name}
                t={t}
                label={item.label}
                sources={photo("tattoo", leaf, item.name)}
                selected={tattoo?.name === item.name}
                disabled={busy}
                onClick={() => previewTattoo(item)}
              />
            ))}
        </div>
      );
  }
  function rightContents() {
    if (tab === "apparel" && leaf && leaf !== "savedOutfits") {
      const related =
        leaf === "jackets"
          ? [
              "styles",
              ...(allowedSlot("shirts", config) ? ["shirts"] : []),
              ...(allowedSlot("scarfAndChains", config)
                ? ["scarfAndChains"]
                : []),
            ]
          : ["styles"];
      const key = rightTab === "styles" ? leaf : rightTab;
      const s = slotState(key, data, settings),
        meta = metadata[`${gender}/${s.kind}/${s.id}/${s.value?.drawable}`];
      return (
        <>
          <div className="custom-tabs">
            {related.map((k) => (
              <button
                key={k}
                className={rightTab === k ? "active" : ""}
                onClick={() => setRightTab(k)}
              >
                {t(k)}
              </button>
            ))}
          </div>
          {rightTab !== "styles" && (
            <Accordion key={key} label={t(key)}>
              {slotGrid(key)}
            </Accordion>
          )}
          <Accordion key={`${key}-textures`} label={t("textures")}>
            {slotGrid(key, true)}
          </Accordion>
          {meta?.variants?.length > 0 && (
            <Accordion label={t("variants")}>
              <div className="tile-grid" data-empty={t("noResults")}>
                {meta.variants
                  .filter((d) =>
                    range(
                      s.settings.drawable,
                      s.settings.blacklist?.drawables,
                    ).includes(d) && allowedItem(context,s.field,s.id,d),
                  )
                  .map((d) => (
                    <Tile
                      key={d}
                      t={t}
                      label={name(s.kind, s.id, d)}
                      sources={photo(s.kind, s.id, d)}
                      selected={d === s.value.drawable}
                      onClick={() => chooseSlot(key, d)}
                    />
                  ))}
              </div>
            </Accordion>
          )}
        </>
      );
    }
    if (overlayKeys.includes(leaf)) return overlayControls(leaf);
    if (tab === "hair" && leaf === "hairstyle")
      return (
        <>
          <Swatches
            label={t("hairColor")}
            items={settings.hair.color.items}
            value={data.hair.color}
            onChange={(v) =>
              field("hair", "color", v, "appearance_change_hair")
            }
          />
          <Swatches
            label={t("highlight")}
            items={settings.hair.highlight.items}
            value={data.hair.highlight}
            onChange={(v) =>
              field("hair", "highlight", v, "appearance_change_hair")
            }
          />
          <Slider
            label={t("texture")}
            value={data.hair.texture}
            settings={settings.hair.texture}
            onChange={(v) =>
              field("hair", "texture", v, "appearance_change_hair")
            }
          />
        </>
      );
    if (tab === "tattoos" && tattoo) {
      const owned = data.tattoos?.[tattoo.zone]?.some(
        (x) => x.name === tattoo.name,
      );
      return (
        <>
          <div className="tattoo-title">{tattoo.label}</div>
          <Slider
            label={t("opacity")}
            value={tattoo.opacity}
            settings={settings.tattoos.opacity}
            onChange={(v) => previewTattoo({ ...tattoo, opacity: v })}
          />
          <button
            className="white-action"
            disabled={busy}
            onClick={() => (owned ? tattooAction(true) : setModal("tattoo"))}
          >
            {t(owned ? "remove" : "apply")}
            {!owned &&
              context.chargePerTattoo &&
              ` · $${tattoo.cost ?? context.tattooCost}`}
          </button>
        </>
      );
    }
    return null;
  }
  if (!visible) return null;
  const hasGrid =
    !!leaf &&
    ((tab === "apparel" && leaf !== "savedOutfits") ||
      tab === "tattoos" ||
      (tab === "hair" && leaf === "hairstyle") || overlayKeys.includes(leaf) || (tab === "faceBody" && leaf === "eyeColor"));
  const right = data && leaf ? rightContents() : null;
  const money = (n) =>
    n === 0 ? t("free") : n == null ? "—" : `$${Number(n).toLocaleString("en-US")}`;
  return (
    <main
      className={`appearance ${entering ? "opening" : ""} ${closing ? "closing" : ""}`}
      aria-busy={busy || loading}
    >
      <div
        className="camera-surface"
        onContextMenu={(e) => e.preventDefault()}
        onPointerDown={(e) => {
          if (![0, 1, 2].includes(e.button)) return;
          e.preventDefault();
          e.currentTarget.setPointerCapture(e.pointerId);
          drag.current = {
            x: e.clientX,
            y: e.clientY,
            startX: e.clientX,
            startY: e.clientY,
            button: e.button,
          };
        }}
        onPointerMove={(e) => {
          if (!drag.current) return;
          const dx = e.clientX - drag.current.x,
            dy = e.clientY - drag.current.y;
          if (drag.current.button !== 0)
            cameraInput({
              mode: drag.current.button === 1 ? "pan" : "rotate",
              x: dx,
              y: dy,
            });
          drag.current = { ...drag.current, x: e.clientX, y: e.clientY };
        }}
        onPointerUp={(e) => {
          if (
            drag.current?.button === 0 &&
            Math.hypot(
              e.clientX - drag.current.startX,
              e.clientY - drag.current.startY,
            ) < 5
          )
            cameraInput({
              mode: "focus",
              x: e.clientX / window.innerWidth,
              y: e.clientY / window.innerHeight,
            });
          drag.current = null;
          if (e.currentTarget.hasPointerCapture(e.pointerId))
            e.currentTarget.releasePointerCapture(e.pointerId);
        }}
        onPointerCancel={() => (drag.current = null)}
        onLostPointerCapture={() => (drag.current = null)}
        onWheel={(e) => cameraInput({ mode: "zoom", y: e.deltaY })}
      />
      <nav className="top-nav" aria-label="Appearance categories">
        <span className="key-hint" title={t("previousCategory")}>
          <kbd>Q</kbd>
        </span>
        {tabs.map((k) => (
          <button
            key={k}
            className={tab === k ? "active" : ""}
            disabled={!enabled.includes(k) || busy || loading}
            onClick={() => changeTab(k)}
          >
            {t(k)}
          </button>
        ))}
        <span className="key-hint" title={t("nextCategory")}>
          <kbd>E</kbd>
        </span>
      </nav>
      <div className="breadcrumb">
        {(group || leaf) && (
          <button aria-label={t("back")} onClick={back}>
            <ChevronLeft />
          </button>
        )}
        <h1>{t(tab)}</h1>
        {group && <span>{t(group)}</span>}
        {leaf && <span>{t(leaf)}</span>}
      </div>
      <section
        className={`left-panel ${group || leaf ? "nested" : ""} ${hasGrid ? "with-grid" : ""}`}
      >
        {(group || leaf) && (
          <aside className="icon-rail">
            {groupKeys().map((k) => (
              <button
                key={k}
                title={t(k)}
                aria-label={t(k)}
                className={
                  (tab === "apparel" ? group : leaf) === k ? "active" : ""
                }
                onClick={() => {
                  if (tab === "apparel") {
                    setGroup(k);
                    setLeaf(null);
                  } else openLeaf(k);
                }}
              >
                <Icon name={k} />
              </button>
            ))}
          </aside>
        )}
        {hasGrid && tab === "apparel" && (
          <aside className="icon-rail second">
            {(apparel[group] || [])
              .filter((k) => allowedSlot(k, config))
              .map((k) => (
                <button
                  key={k}
                  title={t(k)}
                  aria-label={t(k)}
                  className={leaf === k ? "active" : ""}
                  onClick={() => openLeaf(k)}
                >
                  <Icon name={k} />
                </button>
              ))}
          </aside>
        )}
        <div className="panel-content">
          {hasGrid && (
            <div className="search">
              <Search />
              <input
                aria-label={t("search")}
                placeholder={t("search")}
                value={search}
                onChange={(e) => setSearch(e.target.value)}
              />
              <button
                title={t("selectedOnly")}
                aria-label={t("selectedOnly")}
                aria-pressed={selectedOnly}
                className={selectedOnly ? "active" : ""}
                onClick={() => setSelectedOnly(!selectedOnly)}
              >
                <SlidersHorizontal />
              </button>
            </div>
          )}
          <div className="scroll-content" key={`${tab}/${group}/${leaf}`}>
            {loading ? (
              <p className="empty-message">{t("loading")}</p>
            ) : data ? (
              contents()
            ) : (
              <button className="white-action" onClick={load}>
                {t("retry")}
              </button>
            )}
          </div>
        </div>
      </section>
      {right && (
        <section className="right-panel">
          <h1>{t("customization")}</h1>
          <div className="right-scroll">{right}</div>
        </section>
      )}
      <section className="checkout">
        <div className="cost">
          <span>{t("totalCost")}</span>
          <strong>{money(totalPrice(context,data))}</strong>
        </div>
        <button
          disabled={busy || loading || !data}
          onClick={() => setModal("save")}
        >
          {t("confirm")}
        </button>
      </section>
      <footer
        className={`help ${window.GetParentResourceName ? "native-help" : ""}`}
      >
        <div>
          <span>
            <NativeMouseIcon control={348} label={t("moveCamera")} />
            {t("moveCamera")}
          </span>
          <span>
            <NativeMouseIcon control={238} label={t("rotate")} />
            {t("rotate")}
          </span>
          <span>
            <NativeMouseIcon control={241} label={t("zoom")} />
            {t("zoom")}
          </span>
          <span>
            <NativeMouseIcon control={237} label={t("focus")} />
            {t("focus")}
          </span>
        </div>
        <div>
          <span>
            <Move />
            {t("move")}
          </span>
          <span>
            <kbd>↵</kbd>
            {t("select")}
          </span>
          <span>
            <kbd>ESC</kbd>
            {t(group || leaf ? "back" : "exit")}
          </span>
          <span>
            <kbd>TAB</kbd>
            {t("checkout")}
          </span>
        </div>
      </footer>
      {busy && modal && <div className="processing-screen" role="status"><span className="processing-spinner"/><strong>{t("processing")}</strong></div>}
      {error && (
        <div role="alert" className="error">
          {error}
          <button onClick={() => setError("")}>×</button>
        </div>
      )}
      {modal && (
        <div className="modal-backdrop">
          <section
            className="modal"
            role="dialog"
            aria-modal="true"
            aria-labelledby="dialog-title"
          >
            <h2 id="dialog-title">
              {t(
                modal === "exit"
                  ? "exitTitle"
                  : modal === "tattoo"
                    ? "tattoos"
                    : "saveTitle",
              )}
            </h2>
            <p>
              {t(
                modal === "exit"
                  ? "exitDescription"
                  : modal === "tattoo"
                    ? "purchaseTattoo"
                    : "saveDescription",
              )}
            </p>
            {modal === "save" && (
              <div className="cost">
                <span>{t("shopFee")}</span>
                <strong>{money(totalPrice(context,data))}</strong>
              </div>
            )}
            {modal === "save" && config.reactCheckout && config.components && (
              <label className="outfit-name">
                <span>{t("outfitName")}</span>
                <input
                  value={outfitName}
                  maxLength={64}
                  disabled={busy}
                  onChange={(event) => setOutfitName(event.target.value)}
                  placeholder={t("outfitNamePlaceholder")}
                />
              </label>
            )}
            <div className="modal-actions">
              <button disabled={busy} onClick={() => setModal(null)}>
                {t("cancel")}
              </button>
              <button
                data-modal-confirm
                className="active"
                disabled={busy}
                onClick={() =>
                  modal === "tattoo"
                    ? tattooAction()
                    : action(async () => {
                        const result = await nui(
                          modal === "exit"
                            ? "appearance_exit"
                            : "appearance_save",
                          modal === "exit"
                            ? {}
                            : {
                                appearance: latest.current,
                                outfitName: outfitName.trim() || undefined,
                              },
                        );
                        if (result !== 1 && result?.ok !== true) {
                          setError(
                            t(
                              result?.error === "funds"
                                ? "insufficientFunds"
                                : result?.error === "duplicateOutfit"
                                  ? "duplicateOutfit"
                                  : "error",
                            ),
                          );
                          return;
                        }
                        setModal(null);
                        if (preview) { setEntering(false); setClosing(true); await new Promise(resolve=>setTimeout(resolve,600)); setVisible(false); }
                      })
                }
              >
                {t(
                  modal === "exit"
                    ? "discard"
                    : modal === "tattoo"
                      ? "apply"
                      : "confirm",
                )}
              </button>
            </div>
          </section>
        </div>
      )}
    </main>
  );
}
createRoot(document.getElementById("root")).render(<App />);
