import React, { useState, useEffect, useRef } from "react";
import { createRoot } from "react-dom/client";
import { totalPrice } from "./commerce.js";
import {
  tabs,
  availableTabs,
  allowedSlot,
  range,
  cycleTab,
  slotState,
  cameraArea,
  rowsForTab,
} from "./catalog";
import { translator } from "./locales";
import v5 from "./locales/v5.js";
import { nui, preview } from "./nui";
import {
  TabBar,
  KeyStrip,
  MenuTitle,
  Bottom,
  ConfirmBand,
  WaitBand,
  MessageBand,
  OpenHint,
  SubTabs,
  FieldBand,
} from "./ui.jsx";
import Clothing, { slotValues, step, visibleRows } from "./Clothing.jsx";
import { FaceBody, FaceAdjust, Details, Hair, Tattoos, subTabsFor, tattooGroups } from "./panels.jsx";
import { OutfitRow, UniformList } from "./Outfits.jsx";
import "./style.css";
if (preview) await import("./preview");

const clone = (v) => structuredClone(v);
const WAIT_DELAY = 600; // show the waiting band only when it takes longer than normal
const WAIT_LIMIT = 10000; // then give up and hand control back
const later = (ms) => new Promise((r) => setTimeout(r, ms));
// Open hints per place: [key, text key]. Sent by client/hints.lua.
const hintKinds = {
  clothing: [["E", "hint_openClothing"], ["G", "hint_outfits"]],
  wardrobe: [["E", "hint_openWardrobe"], ["G", "hint_outfits"]],
  barber: [["E", "hint_openBarber"], ["G", "hint_hairstyles"]],
  tattoo: [["E", "hint_openTattoo"]],
  surgeon: [["E", "hint_openSurgeon"]],
  jobCivil: [["E", "hint_customiseJob"], ["G", "hint_toJob"]],
  jobWorking: [["E", "hint_customiseJob"], ["G", "hint_toCivil"]],
  job: [["E", "hint_uniforms"], ["G", "hint_outfits"]],
};
const changeEvents = {
  headBlend: "appearance_change_head_blend",
  faceFeatures: "appearance_change_face_feature",
  headOverlays: "appearance_change_head_overlay",
  hair: "appearance_change_hair",
  eyeColor: "appearance_change_eye_color",
};
const garmentTab = (k) => k === "apparel" || k === "other";

// Scale every anchored layer with the viewport height (1.0 at 1080p, 1.33 at 1440p).
function useScale() {
  useEffect(() => {
    const apply = () =>
      document.documentElement.style.setProperty("--s", String(window.innerHeight / 1080));
    apply();
    window.addEventListener("resize", apply);
    return () => window.removeEventListener("resize", apply);
  }, []);
}

function App() {
  useScale();
  const [visible, setVisible] = useState(preview && !window.previewHint),
    [entering, setEntering] = useState(true),
    [closing, setClosing] = useState(false);
  const [data, setData] = useState(null),
    [settings, setSettings] = useState({}),
    [config, setConfig] = useState({}),
    [context, setContext] = useState({}),
    [metadata, setMetadata] = useState({});
  const [tab, setTab] = useState("apparel"),
    [subs, setSubs] = useState({}),
    [marked, setMarked] = useState(null),
    [tattoo, setTattoo] = useState(null);
  // modal: null | save | discard | loadFailed | loadError | outfit bands (o_*);  waiting: null | saving | loading
  const [modal, setModal] = useState(null),
    [waiting, setWaiting] = useState(null),
    [bandError, setBandError] = useState(""),
    [bandValue, setBandValue] = useState(""),
    [toast, setToast] = useState(""),
    [busy, setBusy] = useState(false),
    [hint, setHint] = useState(null);
  const [outfits, setOutfits] = useState([]),
    [selectedOutfit, setSelectedOutfit] = useState(null);
  const latest = useRef(null),
    lock = useRef(false),
    session = useRef(0),
    drag = useRef(null),
    cameraTick = useRef(0),
    lastArea = useRef(null),
    pendingSlot = useRef(null),
    pendingField = useRef(null),
    toastTimer = useRef(null),
    undressed = useRef(false),
    nav = useRef({});

  const base = translator(context.locale || "nb");
  const t = (key) => v5[context.locale === "en" ? "en" : "nb"][key] ?? base(key);
  const freemode = !data || ["mp_m_freemode_01", "mp_f_freemode_01"].includes(data.model);
  const outfitsMode = !!config.outfitsMenu;
  const hairMode = config.outfitsMenu === "hair";
  const uniformMode = config.outfitsMenu === "uniform";
  // Klær / Annet are hidden when none of their rows exist at this place.
  const enabled = availableTabs({
    ...config,
    headBlend: config.headBlend && freemode,
    faceFeatures: config.faceFeatures && freemode,
    headOverlays: config.headOverlays && freemode,
    tattoos: config.tattoos && freemode,
    ped: config.ped,
  }).filter((k) => !garmentTab(k) || !data || visibleRows(rowsForTab(k), config, settings).length);
  const gender = data?.model === "mp_f_freemode_01" ? "female" : "male";
  const rows = garmentTab(tab) && data ? visibleRows(rowsForTab(tab), config, settings) : [];
  const subList = data ? subTabsFor(tab, config, freemode) : [];
  // Default sub-category: the face (Figma 59:2) when it exists, else the first one.
  const defaultSub = subList.find((x) => x.id === "heritage")?.id ?? subList[0]?.id;
  const sub = tab === "tattoos" ? subs.tattoos || tattooGroups[0].id : subs[tab] && subList.some((x) => x.id === subs[tab]) ? subs[tab] : defaultSub;

  function showToast(text) {
    clearTimeout(toastTimer.current);
    setToast(text);
    toastTimer.current = setTimeout(() => setToast(""), 6000);
  }
  const modelOutfits = (list) => {
    const own = (Array.isArray(list) ? list : []).filter((o) => o.model === latest.current?.model);
    // job uniforms come in the order of the config (grouped by grade)
    return own.some((o) => o.group !== undefined || o.civilian) ? own : own.sort((a, b) => a.id - b.id);
  };

  async function load() {
    const generation = ++session.current;
    setClosing(false);
    setEntering(true);
    setTimeout(() => generation === session.current && setEntering(false), 300);
    lock.current = false;
    pendingSlot.current = null;
    pendingField.current = null;
    lastArea.current = null;
    undressed.current = false;
    setBusy(false);
    setModal(null);
    setBandError("");
    setMarked(null);
    setSubs({});
    setTattoo(null);
    setToast("");
    setData(null);
    setOutfits([]);
    setSelectedOutfit(null);
    const slow = setTimeout(() => generation === session.current && setWaiting("loading"), WAIT_DELAY);
    try {
      const result = await Promise.race([
        Promise.all([
          nui("appearance_get_data"),
          nui("appearance_get_settings"),
          nui("appearance_get_context"),
        ]),
        later(WAIT_LIMIT).then(() => "timeout"),
      ]);
      if (generation !== session.current) return;
      if (result === "timeout") throw new Error("timeout");
      const [a, b, c] = result;
      a.appearanceData.tattoos = Array.isArray(a.appearanceData.tattoos)
        ? {}
        : a.appearanceData.tattoos || {};
      latest.current = a.appearanceData;
      setData(a.appearanceData);
      setSettings(b.appearanceSettings);
      setConfig(a.config);
      setContext(c);
      const available = availableTabs(a.config);
      setTab(available.includes("apparel") ? "apparel" : available[0] || "faceBody");
      if (a.config.outfitsMenu) {
        if (a.config.outfitsMenu === "hair") nui("appearance_set_camera", "head").catch(console.error);
        const saved = await nui("appearance_get_outfits");
        if (generation === session.current) setOutfits(modelOutfits(saved));
      }
    } catch (e) {
      if (generation !== session.current) return;
      console.error(e);
      // Show a short message, then hand the player back to the game.
      // A new character cannot leave the editor, so it gets a retry instead.
      clearTimeout(slow);
      setWaiting(null);
      setModal("loadError");
      await later(2500);
      if (generation !== session.current) return;
      const left = await nui("appearance_exit").catch(() => null);
      if (generation !== session.current) return;
      if (left !== 1 && left?.ok !== true) setModal("loadFailed");
    } finally {
      clearTimeout(slow);
      if (generation === session.current) setWaiting(null);
    }
  }

  useEffect(() => {
    fetch("./catalog.json")
      .then((r) => (r.ok ? r.json() : {}))
      .then((m) => setMetadata({ ...m, ...(window.previewCatalog || {}) }))
      .catch(() => {});
    const message = (e) => {
      if (e.data?.type === "appearance_hint")
        setHint(hintKinds[e.data.kind] ? { kind: e.data.kind, locale: e.data.locale } : null);
      if (e.data?.type === "appearance_display") {
        setVisible(true);
        load();
      }
      if (e.data?.type === "appearance_closing") {
        setEntering(false);
        setClosing(true);
        setModal(null);
        setWaiting(null);
      }
      if (e.data?.type === "appearance_hide") {
        ++session.current;
        setVisible(false);
        setModal(null);
        setWaiting(null);
        setData(null);
        setConfig({});
        latest.current = null;
      }
    };
    window.addEventListener("message", message);
    if (preview && !window.previewHint) load();
    return () => window.removeEventListener("message", message);
  }, []);

  // Tattoos are shown on the bare body: the ped is undressed on the tattoo tab and the
  // clothes from the editor data are put back when another tab opens (and on save, in Lua).
  const hasData = !!data;
  useEffect(() => {
    if (!hasData || outfitsMode) return;
    const bare = tab === "tattoos";
    if (bare === undressed.current) return;
    undressed.current = bare;
    const current = latest.current;
    nui("appearance_undress", bare ? { undress: true } : { components: current?.components, props: current?.props }).catch(console.error);
  }, [tab, hasData, outfitsMode]);

  async function action(fn) {
    if (lock.current) return;
    lock.current = true;
    setBusy(true);
    const generation = session.current;
    try {
      await fn();
    } catch (e) {
      if (generation === session.current) showToast(t("error"));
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
  // Same game calls as before; fast changes collapse to the latest value.
  async function set(fieldName, key, value) {
    const update = { fieldName, key, value, generation: session.current };
    pendingField.current = { ...(pendingField.current || {}), [`${fieldName}/${key}`]: update };
    if (lock.current) return;
    await action(async () => {
      while (pendingField.current) {
        const queue = Object.values(pendingField.current);
        pendingField.current = null;
        for (const u of queue) {
          if (u.generation !== session.current || !latest.current) return;
          const next = clone(latest.current);
          if (u.key == null) next[u.fieldName] = u.value;
          else next[u.fieldName] = { ...(next[u.fieldName] || {}), [u.key]: u.value };
          await nui(changeEvents[u.fieldName], next[u.fieldName]);
          if (u.generation === session.current) commit(next);
        }
      }
    });
  }
  async function chooseSlot(key, drawable, texture = 0) {
    if (!allowedSlot(key, config)) return;
    pendingSlot.current = { key, drawable, texture, generation: session.current };
    if (lock.current) return;
    await action(async () => {
      while (pendingSlot.current) {
        const p = pendingSlot.current;
        pendingSlot.current = null;
        if (p.generation !== session.current || !latest.current) return;
        const next = clone(latest.current),
          s = slotState(p.key, next, settings);
        if (!s.settings || s.settings.blacklist?.drawables?.includes(p.drawable)) continue;
        const item = { [s.idKey]: s.id, drawable: p.drawable, texture: p.texture };
        const refreshed = await nui(`appearance_change_${s.kind}`, item);
        const textures = range(refreshed.texture, refreshed.blacklist?.textures || []);
        if (p.drawable >= 0 && !textures.includes(p.texture) && textures.length) {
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
          [s.field]: prev[s.field].map((x) => (x[s.idKey] === s.id ? refreshed : x)),
        }));
      }
    });
  }
  function changeHair(patch) {
    action(async () => {
      const next = clone(latest.current);
      next.hair = { ...next.hair, ...patch };
      const s = await nui("appearance_change_hair", next.hair);
      commit(next);
      if (s && typeof s === "object") setSettings((p) => ({ ...p, hair: s }));
    });
  }
  function changeModel(model) {
    if (!model || model === latest.current?.model) return;
    action(async () => {
      const result = await nui("appearance_change_model", model);
      commit(result.appearanceData);
      setSettings(result.appearanceSettings);
    });
  }
  // Tattoos: marking a row previews it; the tick applies (paid per tattoo, as before) or removes.
  function clearTattooPreview() {
    if (tattoo) nui("appearance_delete_tattoo", latest.current?.tattoos || {}).catch(console.error);
    setTattoo(null);
  }
  function previewTattoo(item, owned) {
    if (owned) return clearTattooPreview();
    const next = { ...item, opacity: item.opacity ?? (tattoo?.name === item.name ? tattoo.opacity : 1) };
    setTattoo(next);
    nui("appearance_preview_tattoo", { data: latest.current.tattoos || {}, tattoo: next }).catch(console.error);
  }
  function toggleTattoo(item, owned) {
    action(async () => {
      const next = clone(latest.current);
      const zone = item.zone;
      next.tattoos = next.tattoos || {};
      const existing = Array.isArray(next.tattoos[zone]) ? next.tattoos[zone] : [];
      next.tattoos[zone] = existing.filter((x) => x.name !== item.name);
      const applied = { ...item, opacity: tattoo?.name === item.name ? tattoo.opacity : 1 };
      if (!owned) next.tattoos[zone].push(applied);
      const ok = await nui(
        owned ? "appearance_delete_tattoo" : "appearance_apply_tattoo",
        owned ? next.tattoos : { tattoo: applied, updatedTattoos: next.tattoos },
      );
      if (ok !== true && ok !== 1 && ok?.ok !== true) {
        showToast(t(ok?.error === "funds" || ok === false ? "tattooFunds" : "tattooPaymentUnavailable"));
        return;
      }
      setTattoo(null);
      commit(next);
      setContext(await nui("appearance_get_context"));
    });
  }

  function camera(key) {
    nui("appearance_set_camera", key).catch(console.error);
  }
  function changeTab(next) {
    if (!next || next === tab || waiting) return;
    clearTattooPreview();
    setTab(next);
    setMarked(null);
    lastArea.current = null;
    camera(garmentTab(next) ? "default" : "head");
  }
  // A sub-category is what "open subcategory" was before: same camera target.
  function setSub(id) {
    if (id === sub) return;
    clearTattooPreview();
    setSubs((p) => ({ ...p, [tab]: id }));
    setMarked(null);
    lastArea.current = null;
    camera(tab === "tattoos" ? tattooGroups.find((g) => g.id === id)?.camera || "body" : "head");
  }
  // Marking a Klær/Annet row moves the camera like opening a subcategory did, but only
  // when the row belongs to another body area than the last one.
  function markRow(key) {
    if (key === marked) return;
    setMarked(key);
    if (garmentTab(tab)) {
      const area = cameraArea(key);
      if (area !== lastArea.current) {
        lastArea.current = area;
        camera(area);
      }
    }
    nav.current.onMark?.(key);
    requestAnimationFrame(() =>
      document.querySelector(`[data-row="${CSS.escape(key)}"]`)?.scrollIntoView({ block: "nearest" }),
    );
  }
  function back() {
    if (waiting) return;
    if (modal) {
      if (!["loadFailed", "loadError"].includes(modal) && !busy) {
        setModal(null);
        setBandError("");
      }
      return;
    }
    if (outfitsMode) return leave();
    if (config.enableExit !== false) setModal("discard");
  }
  async function save() {
    if (lock.current) return;
    lock.current = true;
    setBusy(true);
    setBandError("");
    const generation = session.current;
    const slow = setTimeout(() => generation === session.current && setWaiting("saving"), WAIT_DELAY);
    try {
      clearTattooPreview();
      const result = await Promise.race([
        nui("appearance_save", { appearance: latest.current }),
        later(WAIT_LIMIT).then(() => "timeout"),
      ]);
      if (generation !== session.current) return;
      if (result === "timeout") {
        setModal(null);
        showToast(t("saveTimeout"));
        return;
      }
      if (result !== 1 && result?.ok !== true) {
        const message = t(result?.error === "funds" ? "insufficientFunds" : result?.error === "duty" ? "notOnDuty" : "error");
        if (modal) setBandError(message);
        else showToast(message);
        return;
      }
      if (preview) {
        window.postMessage({ type: "appearance_closing" });
        await later(600);
        window.postMessage({ type: "appearance_hide" });
      }
    } catch (e) {
      console.error(e);
      if (generation === session.current) setBandError(t("error"));
    } finally {
      clearTimeout(slow);
      if (generation === session.current) {
        setWaiting(null);
        lock.current = false;
        setBusy(false);
      }
    }
  }
  async function leave() {
    await action(async () => {
      clearTattooPreview();
      const result = await nui("appearance_exit");
      if (result !== 1 && result?.ok !== true) throw new Error(result?.error || "exit");
      if (preview) {
        window.postMessage({ type: "appearance_closing" });
        await later(600);
        window.postMessage({ type: "appearance_hide" });
      }
    });
  }

  // ---------- saved outfits ----------
  const outfitItems = [...outfits.map((o) => o.id), ...(!uniformMode && outfits.length < (config.maxOutfits || 8) ? ["save"] : [])];
  const selected = outfits.find((o) => o.id === selectedOutfit);
  // Job uniforms: moving fast (arrows or mouse) never drops a choice: while one preview
  // is on its way, only the newest one waits and is shown next.
  const uniformPending = useRef({ busy: false, next: null });
  async function previewUniform(id) {
    const q = uniformPending.current;
    if (q.busy) {
      q.next = id;
      return;
    }
    q.busy = true;
    try {
      const result = await nui("appearance_preview_outfit", id);
      if (result?.appearanceData)
        commit({ ...latest.current, components: result.appearanceData.components, props: result.appearanceData.props });
    } catch (e) {
      console.error(e);
    } finally {
      q.busy = false;
      if (q.next !== null && q.next !== id) {
        const next = q.next;
        q.next = null;
        previewUniform(next);
      } else q.next = null;
    }
  }
  function selectOutfit(id) {
    setSelectedOutfit(id);
    if (id === "save") return;
    if (uniformMode) return previewUniform(id);
    action(async () => {
      const result = await nui("appearance_preview_outfit", id);
      if (!result?.appearanceData) throw new Error("Outfit unavailable");
      commit(
        hairMode && !uniformMode
          ? { ...latest.current, hair: result.appearanceData.hair, headOverlays: result.appearanceData.headOverlays }
          : { ...latest.current, components: result.appearanceData.components, props: result.appearanceData.props },
      );
      setSettings(result.appearanceSettings);
    });
  }
  function openOutfitBand(kind) {
    setBandError("");
    if (kind === "o_save") {
      if (outfits.length >= (config.maxOutfits || 8)) return;
      setBandValue("");
    } else if (kind === "o_import") setBandValue("");
    else if (!selected) return;
    else if (kind === "o_rename") setBandValue(selected.name);
    else if (kind === "o_share") {
      setBandValue("");
      nui("appearance_outfits_code", { id: selected.id })
        .then((r) => (r?.ok ? setBandValue(r.code) : setBandError(t("error"))))
        .catch(() => setBandError(t("error")));
    }
    setModal(kind);
  }
  const outfitError = (e) =>
    t({ full: "outfitsFull", duplicate: hairMode ? "duplicateHairstyle" : "duplicateOutfit", name: "outfitNameInvalid", invalid: "invalidCode", own: "invalidCode" }[e] || "error");
  function submitOutfitBand() {
    action(async () => {
      let result;
      if (modal === "o_save") result = await nui("appearance_outfits_save", { name: bandValue });
      else if (modal === "o_rename") result = await nui("appearance_outfits_rename", { id: selected.id, name: bandValue });
      else if (modal === "o_delete") result = await nui("appearance_outfits_delete", { id: selected.id });
      else if (modal === "o_import") result = await nui("appearance_outfits_import", { code: bandValue });
      else if (modal === "o_share") {
        if (bandValue) await nui("appearance_outfits_copy", { code: bandValue });
        setModal(null);
        showToast(t("codeCopied"));
        return;
      }
      if (!result?.ok) return setBandError(outfitError(result?.error));
      setOutfits(modelOutfits(result.outfits));
      if (modal === "o_delete") setSelectedOutfit(null);
      setModal(null);
    });
  }

  // ---------- keyboard ----------
  useEffect(() => {
    if (!visible) return;
    const keydown = (e) => {
      const typing = ["INPUT", "TEXTAREA"].includes(e.target.tagName) && e.target.type !== "range";
      if (waiting) {
        e.preventDefault();
        return;
      }
      if (modal) {
        if (modal === "loadError") {
          e.preventDefault();
        } else if (e.key === "Enter") {
          e.preventDefault();
          document.querySelector("[data-band-primary]")?.click();
        } else if (e.key === "Escape") {
          e.preventDefault();
          if (modal === "loadFailed") document.querySelector(".band-buttons .secondary")?.click();
          else back();
        } else if (e.key === "Tab") e.preventDefault();
        return;
      }
      if (typing || !data) return;
      if (outfitsMode) {
        if (e.key === "Escape") {
          e.preventDefault();
          leave();
        } else if (e.key === "ArrowLeft" || e.key === "ArrowRight" || (uniformMode && (e.key === "ArrowUp" || e.key === "ArrowDown"))) {
          e.preventDefault();
          const i = outfitItems.indexOf(selectedOutfit);
          const forward = e.key === "ArrowRight" || e.key === "ArrowDown";
          const next = outfitItems[i < 0 ? 0 : Math.max(0, Math.min(outfitItems.length - 1, i + (forward ? 1 : -1)))];
          if (next !== undefined && next !== selectedOutfit) selectOutfit(next);
        } else if (e.key === "Enter") {
          e.preventDefault();
          if (selectedOutfit === "save") openOutfitBand("o_save");
          else if (selected) save();
        } else if (uniformMode) {
          // ready uniforms: only choose (arrows), put on (ENTER) and leave (ESC)
        } else if (e.code === "KeyR") openOutfitBand("o_rename");
        else if (e.code === "KeyC" && !hairMode) openOutfitBand("o_share");
        else if (e.code === "KeyV" && !hairMode) openOutfitBand("o_import");
        else if (e.key === "Delete" && selected) {
          setBandError("");
          setModal("o_delete");
        }
        return;
      }
      if (e.key === "Escape") {
        e.preventDefault();
        back();
      } else if (e.key === "Tab") {
        e.preventDefault();
        setModal("save");
      } else if ((e.code === "KeyQ" || e.code === "KeyE") && enabled.length > 1) {
        e.preventDefault();
        if (!e.repeat) changeTab(cycleTab(tab, e.code === "KeyQ" ? -1 : 1, enabled));
      } else if (e.key === "ArrowDown" || e.key === "ArrowUp") {
        const items = nav.current.items || [];
        if (!items.length) return;
        e.preventDefault();
        const i = items.indexOf(marked);
        const next =
          i < 0
            ? items[e.key === "ArrowDown" ? 0 : items.length - 1]
            : items[Math.max(0, Math.min(items.length - 1, i + (e.key === "ArrowDown" ? 1 : -1)))];
        markRow(next);
      } else if (e.key === "ArrowLeft" || e.key === "ArrowRight") {
        const items = nav.current.items || [];
        const target = marked ?? (items.length === 1 ? items[0] : null);
        if (target == null || !nav.current.step) return;
        e.preventDefault();
        nav.current.step(target, e.key === "ArrowRight" ? 1 : -1);
      } else if (e.key === "Enter" && marked && nav.current.toggle) {
        e.preventDefault();
        nav.current.toggle(marked);
      }
    };
    window.addEventListener("keydown", keydown);
    return () => window.removeEventListener("keydown", keydown);
  });

  function cameraInput(value) {
    if (closing) return;
    if (performance.now() - cameraTick.current < 16) return;
    cameraTick.current = performance.now();
    nui("appearance_camera_input", value).catch(console.error);
  }

  if (!visible) {
    if (!hint) return null;
    const ht = (key) => v5[hint.locale === "en" ? "en" : "nb"][key] ?? key;
    return <OpenHint items={hintKinds[hint.kind].map(([key, text]) => [key, ht(text)])} />;
  }

  // ---------- panels ----------
  nav.current = {};
  if (garmentTab(tab)) {
    nav.current.items = rows;
    nav.current.step = (key, dir) => {
      const { s, values } = slotValues(key, latest.current, settings, context);
      chooseSlot(key, step(values, s.value.drawable, dir), 0);
    };
  }
  const panelProps = { data, settings, context, config, t, set, nav: nav.current, marked, mark: markRow, sub };
  function contents() {
    if (garmentTab(tab))
      return (
        <Clothing rows={rows} data={data} settings={settings} context={context} metadata={metadata} gender={gender} marked={marked} onMark={markRow} onChoose={chooseSlot} t={t} />
      );
    if (tab === "faceBody") return <FaceBody {...panelProps} changeModel={changeModel} />;
    if (tab === "faceAdjustments") return <FaceAdjust {...panelProps} />;
    if (tab === "overlays") return <Details {...panelProps} />;
    if (tab === "hair") return <Hair {...panelProps} changeHair={changeHair} />;
    if (tab === "tattoos")
      return (
        <Tattoos {...panelProps} setSub={setSub} preview={previewTattoo} previewOpacity={tattoo?.opacity ?? 1} toggle={toggleTattoo} />
      );
    return null;
  }
  const subtitle = garmentTab(tab)
    ? marked && t(`row_${marked}`)
    : tab === "tattoos"
      ? t(`tz_${sub}`)
      : tab === "overlays"
        ? marked && t(`o_${marked}`)
        : sub && t(`sub_${sub}`);

  const price = totalPrice(context, data);
  const money =
    price === 0 ? t("free") : price == null ? "—" : `$${Number(price).toLocaleString("en-US")}`;
  const cameraSurface = (
    <div
      className="camera-surface"
      onContextMenu={(e) => e.preventDefault()}
      onPointerDown={(e) => {
        if (![0, 1, 2].includes(e.button)) return;
        e.preventDefault();
        e.currentTarget.setPointerCapture(e.pointerId);
        drag.current = { x: e.clientX, y: e.clientY };
      }}
      onPointerMove={(e) => {
        if (!drag.current) return;
        // One gesture with any mouse button: sideways turns the camera around the
        // character, up/down moves it along the body. Scroll zooms.
        cameraInput({ mode: "drag", x: e.clientX - drag.current.x, y: e.clientY - drag.current.y });
        drag.current = { x: e.clientX, y: e.clientY };
      }}
      onPointerUp={(e) => {
        drag.current = null;
        if (e.currentTarget.hasPointerCapture(e.pointerId))
          e.currentTarget.releasePointerCapture(e.pointerId);
      }}
      onPointerCancel={() => (drag.current = null)}
      onLostPointerCapture={() => (drag.current = null)}
      onWheel={(e) => cameraInput({ mode: "zoom", y: e.deltaY })}
    />
  );
  const fill = (key, values) => Object.entries(values).reduce((s, [k, v]) => s.replace(`{${k}}`, v), t(key));
  return (
    <main className={`appearance ${entering ? "opening" : ""} ${closing ? "closing" : ""}`}>
      {/* Mouse camera: drag = turn and height, scroll = zoom. */}
      {cameraSurface}
      {data && uniformMode && (
        <UniformList
          outfits={outfits}
          selected={selectedOutfit}
          onSelect={(id) => id !== selectedOutfit && selectOutfit(id)}
          onConfirm={() => {
            setBandError("");
            setModal("u_wear");
          }}
          t={t}
          sub={(config.jobLabel || "").toUpperCase()}
        />
      )}
      {data && outfitsMode && !uniformMode && (
        <OutfitRow
          outfits={outfits}
          max={config.maxOutfits || 8}
          selected={selectedOutfit}
          onSelect={selectOutfit}
          onSave={() => openOutfitBand("o_save")}
          t={t}
          hair={hairMode}
          uniform={uniformMode}
          sub={(config.jobLabel || "").toUpperCase()}
        />
      )}
      {data && !outfitsMode && (
        <>
          <div className="fade-left" />
          <div className="anchor top-right">
            <TabBar
              tabs={tabs.filter((k) => enabled.includes(k))}
              active={tab}
              onSelect={changeTab}
              showKeys={enabled.length > 1}
              t={t}
            />
          </div>
          <div className="anchor top-left">
            <section className="menu">
              <MenuTitle t={t} title={t(tab)} sub={subtitle || null} onBack={config.enableExit !== false ? back : null} />
              {subList.length > 0 && (
                <SubTabs
                  items={subList.map((x) => ({ ...x, label: t(`sub_${x.id}`) }))}
                  active={sub}
                  onSelect={setSub}
                />
              )}
              <div className="menu-content" key={`${tab}/${sub}`}>
                {contents()}
              </div>
              <Bottom t={t} price={money} onConfirm={() => setModal("save")} disabled={!!waiting} />
            </section>
          </div>
          <div className="anchor bottom-right">
            <KeyStrip
              items={[
                [t("keyDrag"), t("rotate")],
                [t("keyScroll"), t("zoom")],
                ["ESC", t("goBack")],
                ["TAB", t("confirm")],
              ]}
            />
          </div>
        </>
      )}
      {toast && (
        <div className="toast" role="alert">
          {toast}
        </div>
      )}
      {!waiting && modal === "save" && (
        <ConfirmBand
          title={t(config.jobWardrobe ? "saveJobTitle" : "saveTitle")}
          text={config.jobWardrobe ? fill("saveJobText", { job: config.jobLabel || config.jobWardrobe }) : t("saveText")}
          error={bandError}
          busy={busy}
          primary={{ label: t("save"), key: "ENTER", onClick: save }}
          secondary={{ label: t("cancel"), key: "ESC", onClick: back }}
        />
      )}
      {!waiting && modal === "discard" && (
        <ConfirmBand
          title={t("discardTitle")}
          text={t("discardText")}
          busy={busy}
          primary={{ label: t("discard"), key: "ENTER", onClick: leave }}
          secondary={{ label: t("cancel"), key: "ESC", onClick: back }}
        />
      )}
      {!waiting && modal === "loadError" && <MessageBand title={t("loadFailedTitle")} text={t("loadTimeout")} />}
      {!waiting && modal === "loadFailed" && (
        <ConfirmBand
          title={t("loadFailedTitle")}
          text={t("loadTimeout")}
          busy={busy}
          primary={{ label: t("retry"), key: "ENTER", onClick: load }}
          secondary={{ label: t("close"), key: "ESC", onClick: () => nui("appearance_exit").catch(() => {}) }}
        />
      )}
      {!waiting && (modal === "o_save" || modal === "o_rename" || modal === "o_import") && (
        <FieldBand
          title={t(modal === "o_save" ? (hairMode ? "saveHairstyleTitle" : "saveOutfitTitle") : modal === "o_rename" ? "renameTitle" : "importTitle")}
          text={
            modal === "o_save"
              ? fill(hairMode ? "saveHairstyleText" : "saveOutfitText", { n: outfits.length + 1 })
              : modal === "o_rename"
                ? t(hairMode ? "renameHairstyleText" : "renameText")
                : t("importText")
          }
          error={bandError}
          busy={busy}
          value={bandValue}
          onChange={setBandValue}
          placeholder={t(modal === "o_import" ? "codePlaceholder" : hairMode ? "hairstylePlaceholder" : "namePlaceholder")}
          primary={{ label: t(modal === "o_import" ? "import" : "save"), key: "ENTER", onClick: submitOutfitBand }}
          secondary={{ label: t("cancel"), key: "ESC", onClick: back }}
        />
      )}
      {!waiting && modal === "o_share" && selected && (
        <FieldBand
          readOnly
          title={t("shareTitle")}
          text={fill("shareText", { name: selected.name })}
          error={bandError}
          busy={busy}
          value={bandValue || "…"}
          primary={{ label: t("copy"), key: "ENTER", onClick: submitOutfitBand }}
          secondary={{ label: t("close"), key: "ESC", onClick: back }}
        />
      )}
      {!waiting && modal === "u_wear" && selected && (
        <ConfirmBand
          title={t("wearUniformTitle")}
          text={fill("wearUniformText", { name: selected.name })}
          error={bandError}
          busy={busy}
          primary={{ label: t("wear"), key: "ENTER", onClick: save }}
          secondary={{ label: t("cancel"), key: "ESC", onClick: back }}
        />
      )}
      {!waiting && modal === "o_delete" && selected && (
        <ConfirmBand
          title={t(hairMode ? "deleteHairstyleTitle" : "deleteTitle")}
          text={fill("deleteText", { name: selected.name })}
          error={bandError}
          busy={busy}
          primary={{ label: t("delete"), key: "ENTER", onClick: submitOutfitBand }}
          secondary={{ label: t("cancel"), key: "ESC", onClick: back }}
        />
      )}
      {waiting && <WaitBand title={t(waiting === "saving" ? "savingCharacter" : "loadingCharacter")} />}
    </main>
  );
}
createRoot(document.getElementById("root")).render(<App />);
