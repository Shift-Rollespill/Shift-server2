import { useEffect } from 'react';

type NuiMessage<T> = {
  action?: string;
  data?: T;
};

export function useNuiEvent<T>(eventName: string, handler: (payload: T) => void): void {
  useEffect(() => {
    const listener = (event: MessageEvent<NuiMessage<T>>) => {
      if (event.data?.action !== eventName) return;
      handler(event.data.data as T);
    };

    window.addEventListener('message', listener);
    return () => window.removeEventListener('message', listener);
  }, [eventName, handler]);
}
