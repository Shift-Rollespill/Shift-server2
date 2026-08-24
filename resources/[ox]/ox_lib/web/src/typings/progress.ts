import { IconProp } from '@fortawesome/fontawesome-svg-core';

export interface CircleProgressbarProps {
  label?: string;
  duration: number;
  position?: 'middle' | 'bottom';
  percent?: boolean;
  icon?: IconProp;
  iconColor?: string;
}

export interface ProgressbarProps {
  label: string;
  duration: number;
  icon?: IconProp;
  iconColor?: string;
  canCancel?: boolean;
  cancelKey?: string;
}
