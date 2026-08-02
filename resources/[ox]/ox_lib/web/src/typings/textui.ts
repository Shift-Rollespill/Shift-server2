import { IconProp } from '@fortawesome/fontawesome-svg-core';
import React from 'react';
import { IconAnimation } from '../components/LibIcon';

export type TextUiPosition = 'right-center' | 'left-center' | 'top-center' | 'bottom-center';

export interface TextUiProps {
  text: string;
  position?: TextUiPosition;
  icon?: IconProp;
  iconColor?: string;
  iconAnimation?: IconAnimation;
  style?: React.CSSProperties;
  alignIcon?: 'top' | 'center';
  // Set by the client when `coords` was passed to lib.showTextUI — anchors
  // the prompt to a live-updating 3D world position (via textUiWorldPosition
  // messages) instead of a fixed screen edge.
  world?: boolean;
}

export interface TextUiWorldPosition {
  onScreen: boolean;
  x: number;
  y: number;
}
