import { StatusNotifyProps } from '../../../typings';
import { debugData } from '../../../utils/debugData';

export const debugStatusNotify = () => {
  debugData<StatusNotifyProps>([
    {
      action: 'statusNotify',
      data: {
        text: 'Seatbelt ON',
      },
    },
  ]);
};
