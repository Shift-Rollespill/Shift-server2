import { TextUiProps, TextUiWorldPosition } from '../../../typings';
import { debugData } from '../../../utils/debugData';

export const debugTextUI = () => {
  debugData<TextUiProps>([
    {
      action: 'textUi',
      data: {
        text: '[E] - Access locker inventory  \n [G] - Do something else',
        position: 'right-center',
        icon: 'door-open',
      },
    },
  ]);
};

// Simulates what textui.lua does for lib.showTextUI(text, { coords = ... }):
// an initial textUi payload flagged world=true, followed by a stream of
// textUiWorldPosition ticks (normally driven by GetScreenCoordFromWorldCoord
// every frame) — here we just animate a small circular path so the dynamic
// positioning code path is visible without a real 3D scene.
export const debugTextUIWorld = () => {
  debugData<TextUiProps>([
    {
      action: 'textUi',
      data: {
        text: '[E] - Open trunk',
        icon: 'car',
        world: true,
      },
    },
  ]);

  const start = Date.now();
  const tick = window.setInterval(() => {
    const elapsed = (Date.now() - start) / 1000;
    const x = 0.5 + Math.sin(elapsed) * 0.15;
    const y = 0.5 + Math.cos(elapsed) * 0.15;

    window.dispatchEvent(
      new MessageEvent('message', {
        data: {
          action: 'textUiWorldPosition',
          data: { onScreen: true, x, y } as TextUiWorldPosition,
        },
      })
    );
  }, 16);

  window.setTimeout(() => {
    clearInterval(tick);
    window.dispatchEvent(new MessageEvent('message', { data: { action: 'textUiHide', data: null } }));
  }, 8000);
};
