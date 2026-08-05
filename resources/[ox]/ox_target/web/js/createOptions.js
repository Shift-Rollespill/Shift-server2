// Flattens the Lua-side `options`/`zones` tables into a single ordered list.
// `id` stays 1-based and `zoneId` stays 1-based-or-undefined to match the
// indices `client/main.lua`'s NUI 'select' callback expects back.
export function flattenOptions(eventData) {
  const list = [];

  if (eventData.options) {
    for (const type in eventData.options) {
      eventData.options[type].forEach((data, index) => {
        if (data.hide) return;
        list.push({ type, id: index + 1, zoneId: undefined, data });
      });
    }
  }

  if (eventData.zones) {
    eventData.zones.forEach((zoneOptions, zoneIndex) => {
      zoneOptions.forEach((data, index) => {
        if (data.hide) return;
        list.push({ type: "zones", id: index + 1, zoneId: zoneIndex + 1, data });
      });
    });
  }

  return list;
}
