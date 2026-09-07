import en from "./en";
import nb from "./nb";
export const dictionaries = { en, nb };
export const translator = (locale) => (key) =>
  dictionaries[locale]?.[key] ?? en[key] ?? key;
