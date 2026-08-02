import { Button, createStyles } from '@mantine/core';
import { IconProp } from '@fortawesome/fontawesome-svg-core';
import LibIcon from '../../../../components/LibIcon';

interface Props {
  icon: IconProp;
  canClose?: boolean;
  iconSize: number;
  handleClick: () => void;
}

const useStyles = createStyles((theme, params: { canClose?: boolean }) => ({
  label: {
    color: params.canClose === false ? theme.colors.dark[2] : theme.other.text,
  },
}));

const HeaderButton: React.FC<Props> = ({ icon, canClose, iconSize, handleClick }) => {
  const { classes } = useStyles({ canClose });

  return (
    <Button
      variant="default"
      classNames={{ label: classes.label }}
      sx={(theme) => ({
        borderRadius: theme.other.radius.sm,
        width: 32,
        height: 32,
        padding: 0,
        flexShrink: 0,
        textAlign: 'center',
        justifyContent: 'center',
        backgroundColor: 'rgba(255, 255, 255, 0.06)',
        border: 'none',
        cursor: canClose === false ? 'unset' : 'pointer',
        transition: 'background-color 120ms ease',
        '&:hover': {
          backgroundColor: canClose === false ? undefined : 'rgba(255, 255, 255, 0.12)',
        },
      })}
      disabled={canClose === false}
      onClick={handleClick}
    >
      <LibIcon icon={icon} fontSize={iconSize} fixedWidth />
    </Button>
  );
};

export default HeaderButton;
