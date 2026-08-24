import { debugData } from '../../../utils/debugData';
import { CircleProgressbarProps, ProgressbarProps } from '../../../typings';

export const debugProgressbar = () => {
  debugData<ProgressbarProps>([
    {
      action: 'progress',
      data: {
        label: 'Searching for the car keys...',
        duration: 8000,
        canCancel: true,
      },
    },
  ]);
};

export const debugCircleProgressbar = () => {
  debugData<CircleProgressbarProps>([
    {
      action: 'circleProgress',
      data: {
        duration: 8000,
        label: 'Using Armour',
        icon: 'shield-halved',
      },
    },
  ]);
};
