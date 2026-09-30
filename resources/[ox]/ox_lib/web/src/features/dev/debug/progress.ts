import { debugData } from '../../../utils/debugData';
import { CircleProgressbarProps, ProgressbarProps } from '../../../typings';

export const debugProgressbar = () => {
  debugData<ProgressbarProps>([
    {
      action: 'progress',
      data: {
        label: 'Reparerer kjøretøy',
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
        label: 'Drar ut person',
      },
    },
  ]);
};
