import { Checkbox } from '@mantine/core';
import { ICheckbox } from '../../../../typings/dialog';
import { UseFormRegisterReturn } from 'react-hook-form';

interface Props {
  row: ICheckbox;
  index: number;
  register: UseFormRegisterReturn;
}

const CheckboxField: React.FC<Props> = (props) => {
  return (
    <Checkbox
      {...props.register}
      sx={{ display: 'flex' }}
      styles={(theme) => ({
        input: {
          backgroundColor: theme.other.panelSolid,
          borderColor: theme.other.border,
          borderRadius: 6,
          '&:checked': {
            backgroundColor: theme.other.accent,
            borderColor: theme.other.accent,
          },
        },
        icon: {
          color: theme.other.panelSolid,
        },
        label: {
          color: theme.other.text,
          fontSize: 13,
          fontWeight: 500,
        },
      })}
      required={props.row.required}
      label={props.row.label}
      defaultChecked={props.row.checked}
      disabled={props.row.disabled}
    />
  );
};

export default CheckboxField;
