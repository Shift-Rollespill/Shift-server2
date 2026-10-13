import { useRef, useSyncExternalStore } from 'react';
import type { StoreApi } from 'zustand';

type ReadableStore<T> = Pick<StoreApi<T>, 'getState' | 'subscribe'>;

/**
 * Subscribe to a zustand store through a selector with a custom equality check.
 * The selected value keeps the same reference while `isEqual` says nothing visible
 * changed, so React skips the render entirely. (zustand's own equality-fn hook needs
 * the optional peer package use-sync-external-store; React 18 has this built in.)
 */
export function useSelectedStore<T, S>(store: ReadableStore<T>, selector: (state: T) => S, isEqual: (a: S, b: S) => boolean): S {
  const cached = useRef<{ value: S } | null>(null);
  const getSnapshot = () => {
    const next = selector(store.getState());
    if (!cached.current || !isEqual(cached.current.value, next)) cached.current = { value: next };
    return cached.current.value;
  };
  return useSyncExternalStore(store.subscribe, getSnapshot, getSnapshot);
}
