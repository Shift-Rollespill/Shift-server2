import { CancelNotifyProps } from '../../../typings';
import { debugData } from '../../../utils/debugData';

export const debugCancelNotify = () => {
  debugData<CancelNotifyProps>([
    {
      action: 'cancelNotify',
      data: {
        text: 'Seat is occupied',
      },
    },
  ]);
};
