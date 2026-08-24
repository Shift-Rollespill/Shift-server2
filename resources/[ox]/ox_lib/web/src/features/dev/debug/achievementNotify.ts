import { AchievementNotifyProps } from '../../../typings';
import { debugData } from '../../../utils/debugData';

export const debugAchievementNotify = () => {
  debugData<AchievementNotifyProps>([
    {
      action: 'achievementNotify',
      data: {
        text: 'You broke out of the cuffs',
      },
    },
  ]);
};
