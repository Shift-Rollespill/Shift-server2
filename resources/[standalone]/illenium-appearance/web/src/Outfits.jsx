// Saved outfits (DESIGN.md «Lagrede antrekk», Figma 64:2): a centred row of boxes over
// a fade from the bottom. The last box «LAGRE ANTREKK» is the only place outfits are saved.
import React, { Fragment, useEffect, useRef } from "react";
import { Icon } from "./icons.jsx";
import { Key } from "./ui.jsx";

export function OutfitRow({ outfits, max, selected, onSelect, onSave, t }) {
  const row = useRef(null);
  const full = outfits.length >= max;
  useEffect(() => {
    row.current?.querySelector(".outfit-box.selected")?.scrollIntoView({ inline: "nearest", block: "nearest" });
  }, [selected]);
  return (
    <div className="outfits-screen">
      <div className="fade-bottom" />
      <div className="outfits-anchor">
        <div className="outfits-title">
          <h1>{t("outfits")}</h1>
          <span className="slash">/</span>
          <span className="sub">{t("slots").replace("{n}", outfits.length).replace("{max}", max)}</span>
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
                <Icon name="outfit" size={20} />
                <span className="value">{i + 1}</span>
              </span>
              <span className="outfit-name">{outfit.name}</span>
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
              <span>{t("saveOutfit")}</span>
            </button>
          )}
        </div>
        <div className="keystrip outfits-keys">
          {[
            ["ENTER", t("use")],
            ["R", t("rename")],
            ["C", t("shareCode")],
            ["V", t("enterCode")],
            ["DEL", t("delete")],
            ["ESC", t("goBack")],
          ].map(([key, text], i) => (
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
