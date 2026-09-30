import { debugData } from '../../../utils/debugData';
import type { RadialMenuItem } from '../../../typings';

// Same six items as the Figma "Radial Menu / Antall=6".
export const debugRadial = () => {
  debugData<{ items: RadialMenuItem[]; sub?: boolean }>([
    {
      action: 'openRadialMenu',
      data: {
        items: [
          { icon: 'car', label: 'Kjøretøy' },
          { icon: 'sliders', label: 'Innstillinger' },
          { icon: 'user', label: 'Spiller' },
          { icon: 'heart-pulse', label: 'Helse' },
          { icon: 'bolt', label: 'Hurtighandling' },
          { icon: 'house', label: 'Hjem' },
        ],
      },
    },
  ]);
};
