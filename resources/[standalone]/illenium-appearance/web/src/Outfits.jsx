// Saved outfits (DESIGN.md «Lagrede antrekk», Figma 64:2): a centred row of boxes over
// a fade from the bottom. The last box «LAGRE ANTREKK» is the only place outfits are saved.
import React, { Fragment, useEffect, useRef } from "react";
import { Icon } from "./icons.jsx";
import { Key } from "./ui.jsx";

// Shift: also used for saved hairstyles at the barber (hair = true): own titles and
// icon, and no share/enter code, which only exists for outfits.
// uniform = true: ready job uniforms (G «JOBBUNIFORMER»): nothing to save, rename or delete.
export function OutfitRow({ outfits, max, selected, onSelect, onSave, t, hair = false, uniform = false, sub = "" }) {
  const row = useRef(null);
  const full = uniform || outfits.length >= max;
  useEffect(() => {
    row.current?.querySelector(".outfit-box.selected")?.scrollIntoView({ inline: "nearest", block: "nearest" });
  }, [selected]);
  return (
    <div className="outfits-screen">
      <div className="fade-bottom" />
      <div className="outfits-anchor">
        <div className="outfits-title">
          <h1>{t(uniform ? "uniforms" : hair ? "hairstyles" : "outfits")}</h1>
          <span className="slash">/</span>
          <span className="sub">{uniform ? sub : t("slots").replace("{n}", outfits.length).replace("{max}", max)}</span>
        </div>
        <div className="outfit-row" ref={row}>
          {outfits.map((outfit, i) => (
            <button
              key={outfit.id}
              className={`outfit-box ${selected === outfit.id ? "selected" : ""}`}
              aria-pressed={selected === outfit.id}
              onClick={() => onSelect(outfit.id)}
            >
              <span className="outfit-top">
                <Icon name={hair ? "hair" : uniform && outfit.civilian ? "person" : "outfit"} size={20} />
                <span className="value">{uniform && outfit.civilian ? "" : uniform ? i + 1 - (outfits[0]?.civilian ? 1 : 0) : i + 1}</span>
              </span>
              <span className="outfit-name">{uniform && outfit.civilian ? t("civilianClothes") : outfit.name}</span>
            </button>
          ))}
          {!full && (
            <button
              className={`outfit-box save-box ${selected === "save" ? "selected" : ""}`}
              onClick={() => {
                onSelect("save");
                onSave();
              }}
            >
              <Icon name="plus" size={22} />
              <span>{t(hair ? "saveHairstyle" : "saveOutfit")}</span>
            </button>
          )}
        </div>
        <div className="keystrip outfits-keys">
          {(uniform
            ? [
                ["ENTER", t("wear")],
                ["ESC", t("goBack")],
              ]
            : [
                ["ENTER", t("use")],
                ["R", t("rename")],
                ...(hair ? [] : [["C", t("shareCode")], ["V", t("enterCode")]]),
                ["DEL", t("delete")],
                ["ESC", t("goBack")],
              ]
          ).map(([key, text], i) => (
            <Fragment key={key}>
              {i > 0 && <span className="slash">/</span>}
              <span className="hint">
                <Key>{key}</Key>
                {text}
              </span>
            </Fragment>
          ))}
        </div>
      </div>
    </div>
  );
}

// Shift: ready job uniforms (E «JOBBUNIFORMER»): a list on the left, grouped by grade
// (the group names come from shared/jobuniforms.lua). «SIVILE KLÆR» is first while a
// uniform is worn. Arrows choose and show it on the character, ENTER puts it on.
export function UniformList({ outfits, selected, onSelect, onConfirm, t, sub }) {
  const list = useRef(null);
  useEffect(() => {
    list.current?.querySelector(".row.marked")?.scrollIntoView({ block: "nearest" });
  }, [selected]);
  let lastGroup = null;
  return (
    <>
      <div className="fade-left" />
      <div className="anchor top-left">
        <div className="menu uniform-menu">
          <div className="menu-title">
            <div className="name">
              <h1>{t("uniforms")}</h1>
              {sub && (
                <>
                  <span className="slash">/</span>
                  <span className="sub">{sub}</span>
                </>
              )}
            </div>
          </div>
          <div className="menu-content" ref={list}>
            {outfits.length === 0 && <div className="placeholder">{t("noUniforms")}</div>}
            {outfits.map((item) => {
              const group = item.civilian ? null : item.group || null;
              const header = group && group !== lastGroup;
              lastGroup = group;
              return (
                <Fragment key={item.id}>
                  {header && <div className="uniform-group">{group}</div>}
                  <button
                    className={`row uniform-row ${selected === item.id ? "marked" : ""} ${item.civilian ? "civilian" : ""}`}
                    aria-pressed={selected === item.id}
                    onMouseEnter={() => onSelect(item.id)}
                    onClick={() => {
                      onSelect(item.id);
                      onConfirm(item.id);
                    }}
                  >
                    <span className="edge" />
                    <Icon name={item.civilian ? "person" : "outfit"} size={20} />
                    <span className="label">{item.civilian ? t("civilianClothes") : item.name}</span>
                  </button>
                </Fragment>
              );
            })}
          </div>
        </div>
      </div>
      <div className="anchor bottom-right">
      <div className="keystrip">
        {[
          ["UPDOWN", t("choose")],
          ["ENTER", t("wear")],
          ["ESC", t("goBack")],
        ].map(([key, text], i) => (
          <Fragment key={key}>
            {i > 0 && <span className="slash">/</span>}
            <span className="hint">
              <Key>
                {key === "UPDOWN" ? (
                  <span className="key-arrows">
                    <Icon name="left" size={12} />
                    <Icon name="right" size={12} />
                  </span>
                ) : (
                  key
                )}
              </Key>
              {text}
            </span>
          </Fragment>
        ))}
      </div>
      </div>
    </>
  );
}
