import { ToastPosition } from 'react-hot-toast';
import { IconProp } from '@fortawesome/fontawesome-svg-core';
import { Sx } from '@mantine/core';
import { IconAnimation } from '../components/LibIcon';

export interface NotificationProps {
  style?: Sx;
  description?: string;
  title?: string;
  duration?: number;
  showDuration?: boolean;
  icon?: IconProp;
  iconColor?: string;
  iconAnimation?: IconAnimation;
  position?: ToastPosition | 'top' | 'bottom';
  id?: number | string;
  type?: string;
  alignIcon?: 'top' | 'center';
}

// A second, separate notify style — always slides up from the bottom, fixed
// neutral look (status toggles like "Seatbelt ON/OFF"), rather than the full
// NotificationProps color/position range above.
export interface StatusNotifyProps {
  id?: number | string;
  text: string;
  icon?: IconProp;
  iconAnimation?: IconAnimation;
  duration?: number;
}

// A third, separate notify style — same shape/engine as StatusNotify
// (AchievementNotify.tsx is its own full copy, not a shared component),
// recolored gold with a checkmark for achievement/success toasts.
export interface AchievementNotifyProps {
  id?: number | string;
  text: string;
  icon?: IconProp;
  iconAnimation?: IconAnimation;
  duration?: number;
}

// A fourth, separate notify style — same shape/engine as StatusNotify
// (CancelNotify.tsx is its own full copy, not a shared component), recolored
// red with an X for blocked/denied toasts.
export interface CancelNotifyProps {
  id?: number | string;
  text: string;
  icon?: IconProp;
  iconAnimation?: IconAnimation;
  duration?: number;
}
