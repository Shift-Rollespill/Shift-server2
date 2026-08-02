import { useRef, useState } from 'react';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import Indicator, { TARGET_RADIUS } from './indicator';
import { fetchNui } from '../../utils/fetchNui';
import { Box, createStyles } from '@mantine/core';
import type { GameDifficulty, SkillCheckProps } from '../../typings';

// Tolerance is expressed as a radius band (px, in the SVG's local 500x500
// coordinate space) around TARGET_RADIUS the shrinking ring must land in when
// the key is pressed — not an angular arc length like the old clock-needle
// version, so these numbers aren't directly comparable to the old offsets.
const difficultyTolerances = {
  easy: 18,
  medium: 12,
  hard: 7,
};

type FlashState = 'success' | 'fail' | null;

const useStyles = createStyles((theme, params: { tolerance: number; flash: FlashState }) => {
  const flashColor =
    params.flash === 'success' ? theme.other.success : params.flash === 'fail' ? theme.other.danger : theme.other.accent;

  return {
    svg: {
      position: 'absolute',
      top: '50%',
      left: '50%',
      transform: 'translate(-50%, -50%)',
      width: 500,
      height: 500,
    },
    // The fixed "goal" zone — a translucent band centered on TARGET_RADIUS,
    // as wide as the difficulty's tolerance. The shrinking ring must overlap
    // it when the key is pressed.
    targetZone: {
      fill: 'none',
      stroke: flashColor,
      strokeWidth: params.tolerance * 2,
      strokeOpacity: params.flash ? 0.85 : 0.32,
      r: TARGET_RADIUS,
      cx: 250,
      cy: 250,
      transition: 'stroke 100ms ease, stroke-opacity 100ms ease',
      '@media (min-height: 1440px)': {
        r: TARGET_RADIUS * 1.3,
        strokeWidth: params.tolerance * 2 * 1.3,
      },
    },
    // The moving reticle, closing in from START_RADIUS toward the center.
    indicator: {
      fill: 'none',
      stroke: theme.other.text,
      strokeWidth: 3,
      cx: 250,
      cy: 250,
      filter: 'drop-shadow(0 0 4px rgba(255, 255, 255, 0.55))',
      '@media (min-height: 1440px)': {
        strokeWidth: 4,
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
    tolerance: 18,
    difficulty: 'easy',
    key: 'e',
  });
  const { classes } = useStyles({ tolerance: skillCheck.tolerance, flash });

  useNuiEvent('startSkillCheck', (data: { difficulty: GameDifficulty | GameDifficulty[]; inputs?: string[] }) => {
    dataRef.current = data;
    dataIndexRef.current = 0;
    const gameData = Array.isArray(data.difficulty) ? data.difficulty[0] : data.difficulty;
    const tolerance = typeof gameData === 'object' ? gameData.areaSize : difficultyTolerances[gameData];
    const randomKey = data.inputs ? data.inputs[Math.floor(Math.random() * data.inputs.length)] : 'e';
    setSkillCheck({
      tolerance,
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
      const tolerance = typeof data === 'object' ? data.areaSize : difficultyTolerances[data];
      setSkillCheck((prev) => ({
        ...prev,
        tolerance,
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
            <circle className={classes.targetZone} />
            <Indicator
              tolerance={skillCheck.tolerance}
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
