import { useRef, useState } from 'react';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import Indicator from './indicator';
import { fetchNui } from '../../utils/fetchNui';
import { Box, createStyles } from '@mantine/core';
import type { GameDifficulty, SkillCheckProps } from '../../typings';

export const circleCircumference = 2 * 50 * Math.PI;

const getRandomAngle = (min: number, max: number) => Math.floor(Math.random() * (max - min)) + min;

const difficultyOffsets = {
  easy: 50,
  medium: 40,
  hard: 25,
};

type FlashState = 'success' | 'fail' | null;

const useStyles = createStyles((theme, params: { difficultyOffset: number; flash: FlashState }) => {
  const flashColor =
    params.flash === 'success' ? theme.other.success : params.flash === 'fail' ? theme.other.danger : theme.other.accent;
  const flashGlow =
    params.flash === 'success'
      ? 'rgba(0, 163, 121, 0.75)'
      : params.flash === 'fail'
      ? 'rgba(255, 0, 78, 0.75)'
      : 'rgba(0, 180, 200, 0.75)';

  return {
    svg: {
      position: 'absolute',
      top: '50%',
      left: '50%',
      transform: 'translate(-50%, -50%)',
      r: 50,
      width: 500,
      height: 500,
    },
    track: {
      fill: 'transparent',
      stroke: theme.other.border,
      strokeWidth: 8,
      r: 50,
      cx: 250,
      cy: 250,
      strokeDasharray: circleCircumference,
      '@media (min-height: 1440px)': {
        strokeWidth: 10,
        r: 65,
        strokeDasharray: 2 * 65 * Math.PI,
      },
    },
    skillArea: {
      fill: 'transparent',
      stroke: flashColor,
      strokeWidth: 8,
      r: 50,
      cx: 250,
      cy: 250,
      strokeDasharray: circleCircumference,
      strokeDashoffset: circleCircumference - (Math.PI * 50 * params.difficultyOffset) / 180,
      filter: `drop-shadow(0 0 6px ${flashGlow})`,
      transition: 'stroke 100ms ease, filter 100ms ease',
      '@media (min-height: 1440px)': {
        strokeWidth: 10,
        r: 65,
        strokeDasharray: 2 * 65 * Math.PI,
        strokeDashoffset: 2 * 65 * Math.PI - (Math.PI * 65 * params.difficultyOffset) / 180,
      },
    },
    indicator: {
      stroke: theme.other.danger,
      strokeWidth: 16,
      fill: 'transparent',
      r: 50,
      cx: 250,
      cy: 250,
      strokeDasharray: circleCircumference,
      strokeDashoffset: circleCircumference - 3,
      filter: 'drop-shadow(0 0 5px rgba(255, 0, 78, 0.75))',
      '@media (min-height: 1440px)': {
        strokeWidth: 18,
        r: 65,
        strokeDasharray: 2 * 65 * Math.PI,
        strokeDashoffset: 2 * 65 * Math.PI - 5,
      },
    },
    button: {
      position: 'absolute',
      left: '50%',
      top: '50%',
      transform: 'translate(-50%, -50%)',
      backgroundColor: theme.other.panelSolid,
      border: `1px solid ${theme.other.accent}`,
      boxShadow: '0 0 10px rgba(0, 180, 200, 0.5), inset 0 1px 0 rgba(255, 255, 255, 0.15)',
      color: theme.other.text,
      width: 25,
      height: 25,
      textAlign: 'center',
      borderRadius: 5,
      fontSize: 16,
      fontWeight: 700,
      display: 'flex',
      justifyContent: 'center',
      alignItems: 'center',
      '@media (min-height: 1440px)': {
        width: 30,
        height: 30,
        fontSize: 22,
      },
    },
  };
});

const SkillCheck: React.FC = () => {
  const [visible, setVisible] = useState(false);
  const [flash, setFlash] = useState<FlashState>(null);
  const dataRef = useRef<{ difficulty: GameDifficulty | GameDifficulty[]; inputs?: string[] } | null>(null);
  const dataIndexRef = useRef<number>(0);
  const [skillCheck, setSkillCheck] = useState<SkillCheckProps>({
    angle: 0,
    difficultyOffset: 50,
    difficulty: 'easy',
    key: 'e',
  });
  const { classes } = useStyles({ difficultyOffset: skillCheck.difficultyOffset, flash });

  useNuiEvent('startSkillCheck', (data: { difficulty: GameDifficulty | GameDifficulty[]; inputs?: string[] }) => {
    dataRef.current = data;
    dataIndexRef.current = 0;
    const gameData = Array.isArray(data.difficulty) ? data.difficulty[0] : data.difficulty;
    const offset = typeof gameData === 'object' ? gameData.areaSize : difficultyOffsets[gameData];
    const randomKey = data.inputs ? data.inputs[Math.floor(Math.random() * data.inputs.length)] : 'e';
    setSkillCheck({
      angle: -90 + getRandomAngle(120, 360 - offset),
      difficultyOffset: offset,
      difficulty: gameData,
      keys: data.inputs?.map((input) => input.toLowerCase()),
      key: randomKey.toLowerCase(),
    });

    setVisible(true);
  });

  useNuiEvent('skillCheckCancel', () => {
    setVisible(false);
    fetchNui('skillCheckOver', false);
  });

  const handleComplete = (success: boolean) => {
    if (!dataRef.current) return;

    setFlash(success ? 'success' : 'fail');

    window.setTimeout(() => {
      setFlash(null);
      if (!dataRef.current) return;

      if (!success || !Array.isArray(dataRef.current.difficulty)) {
        setVisible(false);
        fetchNui('skillCheckOver', success);
        return;
      }

      if (dataIndexRef.current >= dataRef.current.difficulty.length - 1) {
        setVisible(false);
        fetchNui('skillCheckOver', success);
        return;
      }

      dataIndexRef.current++;
      const data = dataRef.current.difficulty[dataIndexRef.current];
      const key = dataRef.current.inputs
        ? dataRef.current.inputs[Math.floor(Math.random() * dataRef.current.inputs.length)]
        : 'e';
      const offset = typeof data === 'object' ? data.areaSize : difficultyOffsets[data];
      setSkillCheck((prev) => ({
        ...prev,
        angle: -90 + getRandomAngle(120, 360 - offset),
        difficultyOffset: offset,
        difficulty: data,
        key: key.toLowerCase(),
      }));
    }, 150);
  };

  return (
    <>
      {visible && (
        <>
          <svg className={classes.svg}>
            {/*Circle track*/}
            <circle className={classes.track} />
            {/*SkillCheck area*/}
            <circle transform={`rotate(${skillCheck.angle}, 250, 250)`} className={classes.skillArea} />
            <Indicator
              angle={skillCheck.angle}
              offset={skillCheck.difficultyOffset}
              multiplier={
                skillCheck.difficulty === 'easy'
                  ? 1
                  : skillCheck.difficulty === 'medium'
                  ? 1.5
                  : skillCheck.difficulty === 'hard'
                  ? 1.75
                  : skillCheck.difficulty.speedMultiplier
              }
              handleComplete={handleComplete}
              className={classes.indicator}
              skillCheck={skillCheck}
            />
          </svg>
          <Box className={classes.button}>{skillCheck.key.toUpperCase()}</Box>
        </>
      )}
    </>
  );
};

export default SkillCheck;
