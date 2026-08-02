import { Box, Slider, Text } from '@mantine/core';
import { ISlider } from '../../../../typings/dialog';
import { Control, useController } from 'react-hook-form';
import { FormValues } from '../../InputDialog';

interface Props {
  row: ISlider;
  index: number;
  control: Control<FormValues>;
}

const SliderField: React.FC<Props> = (props) => {
  const controller = useController({
    name: `test.${props.index}.value`,
    control: props.control,
    defaultValue: props.row.default ?? props.row.min ?? 0,
  });

  return (
    <Box>
      <Text sx={(theme) => ({ color: theme.other.text, fontSize: 13, fontWeight: 600, marginBottom: 4 })}>
        {props.row.label}
      </Text>
      <Slider
        mb={10}
        value={controller.field.value}
        name={controller.field.name}
        ref={controller.field.ref}
        onBlur={controller.field.onBlur}
        onChange={controller.field.onChange}
        defaultValue={props.row.default ?? props.row.min ?? 0}
        min={props.row.min}
        max={props.row.max}
        step={props.row.step}
        disabled={props.row.disabled}
        styles={(theme) => ({
          track: { backgroundColor: theme.other.border },
          bar: { backgroundColor: theme.other.accent },
          thumb: {
            backgroundColor: theme.other.panelSolid,
            borderColor: theme.other.accent,
            borderWidth: 2,
          },
          mark: { borderColor: theme.other.border },
          markFilled: { borderColor: theme.other.accent },
          markLabel: { color: theme.other.textMuted, fontSize: 11 },
        })}
        marks={[
          { value: props.row.min ?? 0, label: props.row.min ?? 0 },
          { value: props.row.max ?? 100, label: props.row.max ?? 100 },
        ]}
      />
    </Box>
  );
};

export default SliderField;
