export const preview =
  !window.GetParentResourceName &&
  new URLSearchParams(location.search).has("preview");
export async function nui(event, data = {}) {
  if (!window.GetParentResourceName) {
    if (preview) return window.appearanceMock?.(event, data) ?? 1;
    throw new Error("Not connected to FiveM");
  }
  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 30000);
  try {
    const response = await fetch(
      `https://${window.GetParentResourceName()}/${event}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(data),
        signal: controller.signal,
      },
    );
    if (!response.ok) throw new Error(`${event}: ${response.status}`);
    return await response.json();
  } finally {
    clearTimeout(timeout);
  }
}
