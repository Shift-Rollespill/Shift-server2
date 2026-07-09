export async function fetchNui<T = unknown>(event: string, data?: unknown): Promise<T> {
  const resource = window.GetParentResourceName?.() ?? 'shift_hud';

  const response = await fetch(`https://${resource}/${event}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: JSON.stringify(data ?? {}),
  });

  return response.json() as Promise<T>;
}
