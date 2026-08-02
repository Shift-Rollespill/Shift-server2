import { Box, Slider, Text } from '@mantine/core';
import { ISlider } from '../../../../typings/dialog';
import { Control, useController } from 'react-hook-form';
import { FormValues } from '../../InputDialog';
import { useState } from 'react';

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

  // Dragging fed straight into RHF's onChange re-validates/re-renders the
  // whole form on every pixel of movement, which is what caused the visible
  // drag lag. Track the thumb locally for instant feedback and only commit
  // to form state once the drag ends.
  const [dragValue, setDragValue] = useState(controller.field.value);

  return (
    <Box>
      <Text sx={(theme) => ({ color: theme.other.text, fontSize: 13, fontWeight: 600, marginBottom: 4 })}>
        {props.row.label}
      </Text>
      <Slider
        mb={10}
        value={dragValue}
        name={controller.field.name}
        ref={controller.field.ref}
        onBlur={controller.field.onBlur}
        onChange={setDragValue}
        onChangeEnd={controller.field.onChange}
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
