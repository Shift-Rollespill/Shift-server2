import { Checkbox } from '@mantine/core';

const CustomCheckbox: React.FC<{ checked: boolean }> = ({ checked }) => {
  return (
    <Checkbox
      checked={checked}
      size="md"
      styles={(theme) => ({
        root: { display: 'flex', alignItems: 'center' },
        input: {
          backgroundColor: theme.other.panelSolid,
          borderColor: theme.other.border,
          borderRadius: 7,
          '&:checked': {
            backgroundColor: theme.other.accent,
            borderColor: theme.other.accent,
          },
        },
        icon: {
          color: theme.other.panelSolid,
        },
      })}
    />
  );
};

export default CustomCheckbox;
