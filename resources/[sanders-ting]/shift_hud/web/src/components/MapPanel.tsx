import { Box, Flex, Text } from '@mantine/core';
import { useState } from 'react';
import { FaCompass, FaMapLocationDot } from 'react-icons/fa6';
import { useNuiEvent } from '../hooks/useNuiEvent';
import { colors } from '../theme';

type CompassState = {
  heading?: string;
  area?: string;
  street?: string;
  street2?: string;
};

export default function MapPanel() {
  const [heading, setHeading] = useState('N');
  const [area, setArea] = useState('Sone');
  const [street, setStreet] = useState('Veinavn');
  const [street2, setStreet2] = useState('');

  useNuiEvent<CompassState>('updateCompass', (data) => {
    if (data.heading !== undefined) setHeading(data.heading);
    if (data.area !== undefined) setArea(data.area);
    if (data.street !== undefined) setStreet(data.street);
    if (data.street2 !== undefined) setStreet2(data.street2);
  });

  return (
    <Box
      style={{
        border: `1px solid ${colors.border}`,
        borderRadius: 18,
        background: colors.panelStrong,
        padding: 14,
        boxShadow: '0 18px 40px rgba(0,0,0,0.28)',
      }}
    >
      <Flex justify="space-between" align="center" mb={10}>
        <Flex align="center" gap={8}>
          <FaCompass color={colors.orange} size={15} />
          <Text c={colors.white} fw={800} fz={13}>
            {heading}
          </Text>
        </Flex>
        <Flex align="center" gap={8}>
          <FaMapLocationDot color={colors.red} size={15} />
          <Text c={colors.white} fw={700} fz={13}>
            {area}
          </Text>
        </Flex>
      </Flex>

      <Box
        style={{
          height: 82,
          borderRadius: 14,
          border: `1px solid ${colors.border}`,
          background:
            'linear-gradient(135deg, rgba(6, 206, 107, 0.16), rgba(43, 120, 252, 0.12)), radial-gradient(circle at 70% 30%, rgba(255,255,255,0.08), transparent 36%)',
          position: 'relative',
          overflow: 'hidden',
        }}
      >
        <Box
          style={{
            position: 'absolute',
            inset: 0,
            backgroundImage:
              'linear-gradient(rgba(255,255,255,0.08) 1px, transparent 1px), linear-gradient(90deg, rgba(255,255,255,0.08) 1px, transparent 1px)',
            backgroundSize: '18px 18px',
            opacity: 0.45,
          }}
        />
        <Box style={{ position: 'absolute', inset: 0, padding: 12, display: 'flex', alignItems: 'flex-end' }}>
          <Text c={colors.white} fw={700} fz={12} style={{ textShadow: '0 1px 2px rgba(0,0,0,0.8)' }}>
            {street}{street2 ? ` • ${street2}` : ''}
          </Text>
        </Box>
      </Box>
    </Box>
  );
}
