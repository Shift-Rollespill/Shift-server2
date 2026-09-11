import { useMemo, useState } from "react";
import { Flex, Stack, Text, TextInput, UnstyledButton } from "@mantine/core";
import { FaMagnifyingGlass } from "react-icons/fa6";
import { nativeTokens } from "../../theme/nativeTokens";
import { keybinds, keybindCategories, type KeybindCategory } from "../../data/keybinds";

const KeyBadge = ({ value, muted }: { value: string; muted?: boolean }) => (
  <Flex
    align="center"
    justify="center"
    px="0.8vh"
    style={{
      minWidth: "2.6vh",
      height: "2.6vh",
      borderRadius: 4,
      backgroundColor: nativeTokens.glyphBg,
      border: `1px solid ${nativeTokens.glyphBorder}`,
      opacity: muted ? 0.6 : 1,
    }}
  >
    <Text fz="1.05vh" fw={700} style={{ color: nativeTokens.text, fontFamily: nativeTokens.fontFamily }}>
      {value}
    </Text>
  </Flex>
);

export const KeybindsSettings = () => {
  const [activeCategory, setActiveCategory] = useState<KeybindCategory>(keybindCategories[0]);
  const [search, setSearch] = useState("");

  const filtered = useMemo(() => {
    const query = search.trim().toLowerCase();

    if (!query) {
      return keybinds.filter((bind) => bind.category === activeCategory);
    }

    return keybinds.filter(
      (bind) =>
        bind.label.toLowerCase().includes(query) ||
        bind.key.toLowerCase().includes(query) ||
        bind.resource.toLowerCase().includes(query),
    );
  }, [activeCategory, search]);

  return (
    <Flex gap="1.2vh" h="100%">
      <Stack gap="0.3vh" style={{ width: "13vh", flexShrink: 0 }}>
        {keybindCategories.map((category) => {
          const active = activeCategory === category && !search;

          return (
            <UnstyledButton
              key={category}
              onClick={() => {
                setActiveCategory(category);
                setSearch("");
              }}
              style={{
                padding: "0.6vh 0.9vh",
                borderRadius: 3,
                backgroundColor: active ? nativeTokens.accentDim : "transparent",
                borderLeft: `3px solid ${active ? nativeTokens.accent : "transparent"}`,
                transition: "background-color 120ms ease",
              }}
            >
              <Text
                fz="1.15vh"
                fw={700}
                tt="uppercase"
                style={{
                  fontFamily: nativeTokens.fontFamily,
                  letterSpacing: "0.02em",
                  color: active ? nativeTokens.text : nativeTokens.textMuted,
                }}
              >
                {category}
              </Text>
            </UnstyledButton>
          );
        })}
      </Stack>

      <Stack gap="0.8vh" style={{ flex: 1, minWidth: 0 }}>
        <Flex
          align="center"
          gap="0.8vh"
          px="1vh"
          py="0.6vh"
          style={{
            borderRadius: 3,
            backgroundColor: nativeTokens.bgRow,
            border: `1px solid ${nativeTokens.divider}`,
          }}
        >
          <FaMagnifyingGlass size="1.2vh" color={nativeTokens.textMuted} />
          <TextInput
            variant="unstyled"
            placeholder="Søk etter tastebinding..."
            value={search}
            onChange={(event) => setSearch(event.currentTarget.value)}
            style={{ flex: 1 }}
            styles={{
              input: {
                color: nativeTokens.text,
                fontFamily: nativeTokens.fontFamily,
                fontSize: "1.2vh",
              },
            }}
          />
          <Text fz="1vh" fw={600} style={{ color: nativeTokens.textMuted }}>
            {filtered.length}/{keybinds.length}
          </Text>
        </Flex>

        <Stack gap="0.4vh" style={{ overflowY: "auto", flex: 1 }}>
          {filtered.length === 0 && (
            <Text fz="1.15vh" style={{ color: nativeTokens.textMuted }}>
              Ingen treff.
            </Text>
          )}

          {filtered.map((bind) => (
            <Flex
              key={`${bind.resource}:${bind.command}`}
              align="center"
              justify="space-between"
              gap="1vh"
              px="1vh"
              py="0.7vh"
              style={{
                borderRadius: 3,
                backgroundColor: nativeTokens.bgRow,
                border: `1px solid ${nativeTokens.divider}`,
              }}
            >
              <Stack gap={0} style={{ minWidth: 0 }}>
                <Text
                  fz="1.2vh"
                  fw={700}
                  tt="uppercase"
                  style={{ fontFamily: nativeTokens.fontFamily, color: nativeTokens.text }}
                  truncate
                >
                  {bind.label}
                </Text>
                {bind.note && (
                  <Text fz="0.95vh" fw={500} style={{ color: nativeTokens.textMuted }} truncate>
                    {bind.note}
                  </Text>
                )}
              </Stack>

              <Flex gap="0.5vh" style={{ flexShrink: 0 }}>
                <KeyBadge value={bind.key} />
                {bind.secondaryKey && <KeyBadge value={bind.secondaryKey} muted />}
              </Flex>
            </Flex>
          ))}
        </Stack>
      </Stack>
    </Flex>
  );
};
