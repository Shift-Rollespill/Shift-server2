import React from "react";
// Exported from Figma (DgsPnJAG5xk2JUsTT7mz5D). Stroke colour is applied via
// CSS mask, so the files are used unchanged.
import hat from "./icons/figma/hat.svg";
import mask from "./icons/figma/mask.svg";
import glasses from "./icons/figma/glasses.svg";
import shirt from "./icons/figma/shirt.svg";
import tank from "./icons/figma/tank.svg";
import pants from "./icons/figma/pants.svg";
import shoe from "./icons/figma/shoe.svg";
import watch from "./icons/figma/watch.svg";
import bag from "./icons/figma/bag.svg";
import arrowLeft from "./icons/figma/arrow-left.svg";
import arrowRight from "./icons/figma/arrow-right.svg";
import confirmRight from "./icons/figma/confirm-right.svg";
import spinner from "./icons/figma/spinner.svg";
import ic_person from "./icons/figma/person.svg";
import ic_users from "./icons/figma/users.svg";
import ic_face from "./icons/figma/face.svg";
import ic_eye from "./icons/figma/eye.svg";
import ic_skin from "./icons/figma/skin.svg";
import ic_dna from "./icons/figma/dna.svg";
import ic_nose from "./icons/figma/nose.svg";
import ic_brow from "./icons/figma/brow.svg";
import ic_cheeks from "./icons/figma/cheeks.svg";
import ic_lips from "./icons/figma/lips.svg";
import ic_jaw from "./icons/figma/jaw.svg";
import ic_chin from "./icons/figma/chin.svg";
import ic_neck from "./icons/figma/neck.svg";
import ic_hair from "./icons/figma/hair.svg";
import ic_eyebrow from "./icons/figma/eyebrow.svg";
import ic_beard from "./icons/figma/beard.svg";
import ic_pin from "./icons/figma/pin.svg";
import ic_check from "./icons/figma/check.svg";
import ic_outfit from "./icons/figma/outfit.svg";
import ic_plus from "./icons/figma/plus.svg";
// Not in the Figma file (slots Figma does not show); drawn in the same style.
import ear from "./icons/custom/ear.svg";
import arms from "./icons/custom/arms.svg";
import vest from "./icons/custom/vest.svg";
import decals from "./icons/custom/decals.svg";
import bracelets from "./icons/custom/bracelets.svg";
import chains from "./icons/custom/chains.svg";

const sources = {
  hats: hat,
  masks: mask,
  glasses,
  ear,
  jackets: shirt,
  shirts: tank,
  upperBody: arms,
  bodyArmor: vest,
  lowerBody: pants,
  shoes: shoe,
  scarfAndChains: chains,
  bags: bag,
  watches: watch,
  bracelets,
  decals,
  left: arrowLeft,
  right: arrowRight,
  confirm: confirmRight,
  person: ic_person,
  users: ic_users,
  face: ic_face,
  eye: ic_eye,
  skin: ic_skin,
  dna: ic_dna,
  nose: ic_nose,
  brow: ic_brow,
  cheeks: ic_cheeks,
  lips: ic_lips,
  jaw: ic_jaw,
  chin: ic_chin,
  neck: ic_neck,
  hair: ic_hair,
  eyebrow: ic_eyebrow,
  beard: ic_beard,
  pin: ic_pin,
  check: ic_check,
  outfit: ic_outfit,
  plus: ic_plus,
};
export function Icon({ name, size = 22 }) {
  return (
    <span
      className="icon"
      aria-hidden="true"
      style={{ "--icon": `url("${sources[name]}")`, width: size, height: size }}
    />
  );
}
export { spinner };
