import { Box, Flex, Text, Transition } from "@mantine/core";
import { useNuiEvent } from "../../hooks/useNuiEvent";
import { controlHintsStore } from "../../stores/controlHints";
import { ControlHintsStore } from "../../typings/controlHints";
import { nativeTokens } from "../../theme/nativeTokens";

export const ControlHints = () => {
  const { open, segments } = controlHintsStore();

  useNuiEvent<Partial<ControlHintsStore>>("UPDATE_CONTROL_HINTS", (data) => {
    controlHintsStore.setState(data);
  });

  return (
    <Transition mounted={open} transition="slide-up" duration={180} timingFunction="ease">
      {(styles) => (
        <Box
          pos="fixed"
          style={{
            bottom: "2vh",
            left: 0,
            right: 0,
            display: "flex",
            justifyContent: "center",
            zIndex: 300,
            pointerEvents: "none",
            ...styles,
          }}
        >
          <Flex
            align="center"
            gap="1.4vh"
            px="1.4vh"
            py="0.7vh"
            style={{
              borderRadius: 8,
              backgroundColor: nativeTokens.bgPanel,
              fontFamily: nativeTokens.fontFamily,
            }}
          >
            {segments.map((segment, index) => (
              <Flex key={index} align="center" gap="0.6vh">
                <Flex
                  align="center"
                  justify="center"
                  style={{
                    width: "2.6vh",
                    height: "2.6vh",
                    borderRadius: 4,
                    backgroundColor: nativeTokens.glyphBg,
                    border: `1px solid ${nativeTokens.glyphBorder}`,
                    color: nativeTokens.text,
                    fontWeight: 600,
                    fontSize: "1.3vh",
                  }}
                >
                  {segment.key}
                </Flex>
                <Text
                  fw={600}
                  fz="1.3vh"
                  tt="uppercase"
                  style={{ color: nativeTokens.text, letterSpacing: "0.03em" }}
                >
                  {segment.label}
                </Text>
                {index < segments.length - 1 && (
                  <Box ml="0.6vh" style={{ width: 1, height: "1.8vh", backgroundColor: nativeTokens.divider }} />
                )}
              </Flex>
            ))}
          </Flex>
        </Box>
      )}
    </Transition>
  );
};
