import { IDateInput } from '../../../../typings/dialog';
import { Control, useController } from 'react-hook-form';
import { FormValues } from '../../InputDialog';
import { DatePicker, DateRangePicker } from '@mantine/dates';
import type { MantineTheme } from '@mantine/core';
import LibIcon from '../../../../components/LibIcon';
import { fieldStyles } from '../../fieldStyles';

interface Props {
  row: IDateInput;
  index: number;
  control: Control<FormValues>;
}

// fieldStyles covers the input box itself; the calendar popup has its own
// style-key contract (day/weekday/calendarHeader/...), themed here so it
// matches the rest of the dialog instead of Mantine's defaults.
const dateFieldStyles = (theme: MantineTheme) => ({
  ...fieldStyles(theme),
  calendarHeaderControl: {
    color: theme.other.text,
    '&:hover': { backgroundColor: theme.other.accentSoft },
  },
  calendarHeaderLevel: {
    color: theme.other.text,
    fontWeight: 700,
    '&:hover': { backgroundColor: theme.other.accentSoft },
  },
  weekday: {
    color: theme.other.textMuted,
    fontWeight: 600,
    fontSize: 12,
  },
  day: {
    color: theme.other.text,
    borderRadius: theme.other.radius.sm,
    '&[data-weekend]': {
      color: theme.other.danger,
    },
    '&:hover': {
      backgroundColor: theme.other.accentSoft,
    },
    '&[data-selected]': {
      backgroundColor: theme.other.accent,
      color: '#04141a',
      fontWeight: 700,
    },
    '&[data-selected][data-weekend]': {
      color: '#04141a',
    },
    '&[data-outside]': {
      color: theme.other.textMuted,
      opacity: 0.4,
    },
    '&[data-disabled]': {
      color: theme.other.textMuted,
      opacity: 0.3,
    },
  },
});

const DateField: React.FC<Props> = (props) => {
  const controller = useController({
    name: `test.${props.index}.value`,
    control: props.control,
    rules: { required: props.row.required, min: props.row.min, max: props.row.max },
  });

  return (
    <>
      {props.row.type === 'date' && (
        <DatePicker
          value={controller.field.value ? new Date(controller.field.value) : controller.field.value}
          name={controller.field.name}
          ref={controller.field.ref}
          onBlur={controller.field.onBlur}
          // Workaround to use timestamp instead of Date object in values
          onChange={(date) => controller.field.onChange(date ? date.getTime() : null)}
          label={props.row.label}
          description={props.row.description}
          placeholder={props.row.format}
          disabled={props.row.disabled}
          inputFormat={props.row.format}
          withAsterisk={props.row.required}
          clearable={props.row.clearable}
          icon={props.row.icon && <LibIcon fixedWidth icon={props.row.icon} />}
          minDate={props.row.min ? new Date(props.row.min) : undefined}
          maxDate={props.row.max ? new Date(props.row.max) : undefined}
          styles={dateFieldStyles}
        />
      )}
      {props.row.type === 'date-range' && (
        <DateRangePicker
          value={
            controller.field.value
              ? controller.field.value[0]
                ? controller.field.value.map((date: Date) => new Date(date))
                : controller.field.value
              : controller.field.value
          }
          name={controller.field.name}
          ref={controller.field.ref}
          onBlur={controller.field.onBlur}
          onChange={(dates) =>
            controller.field.onChange(dates.map((date: Date | null) => (date ? date.getTime() : null)))
          }
          label={props.row.label}
          description={props.row.description}
          placeholder={props.row.format}
          disabled={props.row.disabled}
          inputFormat={props.row.format}
          withAsterisk={props.row.required}
          clearable={props.row.clearable}
          icon={props.row.icon && <LibIcon fixedWidth icon={props.row.icon} />}
          minDate={props.row.min ? new Date(props.row.min) : undefined}
          maxDate={props.row.max ? new Date(props.row.max) : undefined}
          styles={dateFieldStyles}
        />
      )}
    </>
  );
};

export default DateField;
