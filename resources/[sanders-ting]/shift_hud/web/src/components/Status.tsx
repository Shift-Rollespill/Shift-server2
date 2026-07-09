import { Box, Flex, Text } from '@mantine/core';
import { useState } from 'react';
import { FaHeart, FaMicrophone, FaBurger } from 'react-icons/fa6';
import { FaBottleWater } from 'react-icons/fa6';
import { useNuiEvent } from '../hooks/useNuiEvent';
import { colors } from '../theme';

type StatusState = {
  talking?: boolean;
  health?: number;
  hunger?: number;
  thirst?: number;
};

function StatRow({
  label,
  value,
  color,
  Icon,
  active = true,
}: {
  label: string;
  value: number;
  color: string;
  Icon: typeof FaHeart;
  active?: boolean;
}) {
  return (
    <Flex align="center" gap={10}>
      <Box
        style={{
          width: 34,
          height: 34,
          borderRadius: 12,
          border: `1px solid ${colors.border}`,
          display: 'grid',
          placeItems: 'center',
          background: 'rgba(255,255,255,0.04)',
        }}
      >
        <Icon color={active ? color : colors.muted} size={15} />
      </Box>

      <Box style={{ flex: 1 }}>
        <Flex justify="space-between" align="center" mb={4}>
          <Text c={colors.white} fw={700} fz={12}>
            {label}
          </Text>
          <Text c={colors.white} fw={800} fz={12}>
            {Math.round(value)}%
          </Text>
        </Flex>
        <Box
          style={{
            height: 8,
            borderRadius: 999,
            overflow: 'hidden',
            background: '#101010',
            border: `1px solid ${colors.border}`,
          }}
        >
          <Box
            style={{
              width: `${Math.max(0, Math.min(value, 100))}%`,
              height: '100%',
              background: color,
              transition: 'width 0.2s ease',
            }}
          />
        </Box>
      </Box>
    </Flex>
  );
}

export default function Status() {
  const [talking, setTalking] = useState(false);
  const [health, setHealth] = useState(100);
  const [hunger, setHunger] = useState(100);
  const [thirst, setThirst] = useState(100);

  useNuiEvent<StatusState>('updateStatus', (data) => {
    if (data.talking !== undefined) setTalking(data.talking);
    if (data.health !== undefined) setHealth(data.health);
    if (data.hunger !== undefined) setHunger(data.hunger);
    if (data.thirst !== undefined) setThirst(data.thirst);
  });

  return (
    <Box
      style={{
        border: `1px solid ${colors.border}`,
        borderRadius: 18,
        background: colors.panel,
        padding: 14,
        boxShadow: '0 18px 40px rgba(0,0,0,0.25)',
      }}
    >
      <Flex justify="space-between" align="center" mb={10}>
        <Text c={colors.white} fw={800} fz={12} tt="uppercase" style={{ letterSpacing: 1.4 }}>
          Status
        </Text>
        <Flex align="center" gap={8}>
          <Box
            style={{
              width: 8,
              height: 8,
              borderRadius: '50%',
              background: talking ? colors.green : colors.muted,
              boxShadow: talking ? `0 0 0 4px rgba(6, 206, 107, 0.18)` : 'none',
              animation: talking ? 'shiftPulse 0.9s ease-in-out infinite' : 'none',
            }}
          />
          <Text c={colors.white} fw={700} fz={12}>
            {talking ? 'Speaking' : 'Silent'}
          </Text>
        </Flex>
      </Flex>

      <Flex direction="column" gap={10}>
        <StatRow label="Snakking" value={talking ? 100 : 0} color={colors.green} Icon={FaMicrophone} active={talking} />
        <StatRow label="Health" value={health} color={colors.red} Icon={FaHeart} />
        <StatRow label="Mat" value={hunger} color={colors.orange} Icon={FaBurger} />
        <StatRow label="Drikke" value={thirst} color={colors.blue} Icon={FaBottleWater} />
      </Flex>

      <style>{`
        @keyframes shiftPulse {
          0% { transform: scale(1); opacity: 1; }
          50% { transform: scale(1.35); opacity: 0.7; }
          100% { transform: scale(1); opacity: 1; }
        }
      `}</style>
    </Box>
  );
}
