import { Box, Flex } from "@mantine/core";

// Icon glyphs traced from the user's Figma export (hud.zip) — one path per
// stat, kept at their native viewBox so aspect ratio matches the source art.
const RING_ICON_PATHS: Record<
  "micOn" | "micOff" | "micRadio" | "heart" | "hunger" | "thirst" | "armor" | "stress",
  { viewBox: string; d: string }
> = {
  micOn: {
    viewBox: "0 0 27 36",
    d: "M6.75 6.75C6.75 3.02344 9.77344 0 13.5 0C17.0367 0 19.9406 2.72109 20.2289 6.1875H16.3125C15.3773 6.1875 14.625 6.93984 14.625 7.875C14.625 8.81016 15.3773 9.5625 16.3125 9.5625H20.25V12.9375H16.3125C15.3773 12.9375 14.625 13.6898 14.625 14.625C14.625 15.5602 15.3773 16.3125 16.3125 16.3125H20.2289C19.9406 19.7789 17.0438 22.5 13.5 22.5C9.77344 22.5 6.75 19.4766 6.75 15.75V6.75ZM1.6875 11.25C2.62266 11.25 3.375 12.0023 3.375 12.9375V15.75C3.375 21.3398 7.91016 25.875 13.5 25.875C19.0898 25.875 23.625 21.3398 23.625 15.75V12.9375C23.625 12.0023 24.3773 11.25 25.3125 11.25C26.2477 11.25 27 12.0023 27 12.9375V15.75C27 22.6336 21.8461 28.3148 15.1875 29.1445V32.625H18.5625C19.4977 32.625 20.25 33.3773 20.25 34.3125C20.25 35.2477 19.4977 36 18.5625 36H8.4375C7.50234 36 6.75 35.2477 6.75 34.3125C6.75 33.3773 7.50234 32.625 8.4375 32.625H11.8125V29.1445C5.15391 28.3148 0 22.6336 0 15.75V12.9375C0 12.0023 0.752344 11.25 1.6875 11.25Z",
  },
  micRadio: {
    // Font Awesome Free v7.3.1 "walkie-talkie" — used only while talking on the radio.
    viewBox: "0 0 640 640",
    d: "M216 32C229.3 32 240 42.7 240 56L240 128L288 128C288 110.3 302.3 96 320 96C337.7 96 352 110.3 352 128L384 128C384 110.3 398.3 96 416 96C433.7 96 448 110.3 448 128L464 128C490.5 128 512 149.5 512 176L512 336.9C512 346.8 509.7 356.6 505.2 365.5L485 405.9C481.7 412.6 479.9 419.9 479.9 427.4L479.9 512.1C479.9 547.4 451.2 576.1 415.9 576.1L224 576C188.7 576 160 547.3 160 512L160 427.3C160 419.8 158.3 412.5 154.9 405.8L134.8 365.5C130.3 356.6 128 346.8 128 336.9L128 176C128 149.5 149.5 128 176 128L192 128L192 56C192 42.7 202.7 32 216 32zM248 208C234.7 208 224 218.7 224 232C224 245.3 234.7 256 248 256L392 256C405.3 256 416 245.3 416 232C416 218.7 405.3 208 392 208L248 208zM248 304C234.7 304 224 314.7 224 328C224 341.3 234.7 352 248 352L392 352C405.3 352 416 341.3 416 328C416 314.7 405.3 304 392 304L248 304z",
  },
  micOff: {
    viewBox: "0 0 40 43",
    d: "M0.484354 0.526336C1.1371 -0.175445 2.19261 -0.175445 2.83842 0.526336L13.3241 11.7996V9.54498C13.3241 5.58812 16.3101 2.37785 19.9905 2.37785C23.4834 2.37785 26.3513 5.26709 26.636 8.94772L22.7751 8.95518C21.8515 8.95518 21.1085 9.75402 21.1085 10.747C21.1085 11.7399 21.8515 12.5387 22.7751 12.5387H26.6638V16.1223H22.7751C21.8515 16.1223 21.1085 16.9212 21.1085 17.9141C21.1085 18.907 21.8515 19.7059 22.7751 19.7059H26.6429C26.511 21.4155 25.8235 22.946 24.775 24.1107L27.129 26.6416C28.8998 24.7005 29.997 22.0427 29.997 19.1086V16.1223C29.997 15.1294 30.74 14.3305 31.6636 14.3305C32.5871 14.3305 33.3302 15.1294 33.3302 16.1223V19.1086C33.3302 23.0356 31.8649 26.5893 29.49 29.1725L39.5104 39.9456C40.1632 40.6473 40.1632 41.7821 39.5104 42.4765C38.8577 43.1708 37.8022 43.1782 37.1564 42.4765L0.484354 3.0647C-0.161451 2.36291 -0.161451 1.22812 0.484354 0.526336ZM20.6779 29.8369L23.5528 32.9277C22.9417 33.1069 22.3098 33.2488 21.657 33.3309V37.0265H24.9902C25.9138 37.0265 26.6568 37.8253 26.6568 38.8182C26.6568 39.8112 25.9138 40.61 24.9902 40.61H14.9907C14.0671 40.61 13.3241 39.8112 13.3241 38.8182C13.3241 37.8253 14.0671 37.0265 14.9907 37.0265H18.3239V33.3309C11.7547 32.4499 6.66464 26.4176 6.66464 19.1086V16.1223C6.66464 15.7416 6.77575 15.3832 6.97018 15.092L9.99783 18.3471V19.1086C9.99783 25.0439 14.4768 29.8593 19.9974 29.8593C20.2266 29.8593 20.4557 29.8519 20.6779 29.8369Z",
  },
  heart: {
    viewBox: "0 0 47 41",
    d: "M23.2 6.87844L21.8406 4.99344C19.575 1.85781 15.9409 0 12.0622 0C5.40125 0 0 5.40125 0 12.0622V12.2978C0 14.4366 0.561875 16.6478 1.50437 18.85H11.1106C11.4006 18.85 11.6634 18.6778 11.7813 18.4059L14.6631 11.4913C14.9984 10.6938 15.7778 10.1681 16.6388 10.15C17.4997 10.1319 18.2972 10.6394 18.6506 11.4278L23.2997 21.75L27.0516 14.2463C27.4231 13.5122 28.1753 13.0409 29 13.0409C29.8247 13.0409 30.5769 13.5031 30.9484 14.2463L33.0509 18.4422C33.1778 18.6869 33.4225 18.8409 33.7034 18.8409H44.9047C45.8563 16.6388 46.4091 14.4275 46.4091 12.2888V12.0531C46.4 5.40125 40.9988 0 34.3378 0C30.4681 0 26.825 1.85781 24.5594 4.99344L23.2 6.86938V6.87844ZM42.5575 23.2H33.6944C31.7731 23.2 30.015 22.1125 29.1541 20.3906L29 20.0825L25.1484 27.7947C24.7769 28.5469 23.9975 29.0181 23.1547 29C22.3119 28.9819 21.5597 28.4834 21.2153 27.7222L16.7475 17.7988L15.7959 20.0825C15.0075 21.9766 13.1588 23.2091 11.1106 23.2091H3.8425C8.12 29.8972 14.9894 36.0506 19.285 39.3313C20.4087 40.1831 21.7863 40.6091 23.1909 40.6091C24.5956 40.6091 25.9822 40.1922 27.0969 39.3313C31.4106 36.0416 38.28 29.8881 42.5575 23.2Z",
  },
  hunger: {
    viewBox: "0 0 49 42",
    d: "M4.59375 33C3.75156 33 3.0625 33.675 3.0625 34.5C3.0625 38.6438 6.48867 42 10.7188 42H38.2812C42.5113 42 45.9375 38.6438 45.9375 34.5C45.9375 33.675 45.2484 33 44.4062 33H4.59375ZM3.0625 15.9375C3.0625 17.0812 4.00996 18 5.16797 18H43.832C44.9996 18 45.9375 17.0719 45.9375 15.9375C45.9375 14.325 45.6887 12.7125 44.9039 11.2969C42.7793 7.47188 37.0275 0 24.5 0C11.9725 0 6.2207 7.4625 4.09609 11.2969C3.31133 12.7125 3.0625 14.325 3.0625 15.9375ZM0 25.5C0 27.1594 1.36855 28.5 3.0625 28.5H45.9375C47.6314 28.5 49 27.1594 49 25.5C49 23.8406 47.6314 22.5 45.9375 22.5H3.0625C1.36855 22.5 0 23.8406 0 25.5ZM24.5 3.75C25.7729 3.75 26.7969 4.75312 26.7969 6C26.7969 7.24688 25.7729 8.25 24.5 8.25C23.2271 8.25 22.2031 7.24688 22.2031 6C22.2031 4.75312 23.2271 3.75 24.5 3.75ZM11.4844 9C11.4844 7.75312 12.5084 6.75 13.7812 6.75C15.0541 6.75 16.0781 7.75312 16.0781 9C16.0781 10.2469 15.0541 11.25 13.7812 11.25C12.5084 11.25 11.4844 10.2469 11.4844 9ZM35.2188 6.75C36.4916 6.75 37.5156 7.75312 37.5156 9C37.5156 10.2469 36.4916 11.25 35.2188 11.25C33.9459 11.25 32.9219 10.2469 32.9219 9C32.9219 7.75312 33.9459 6.75 35.2188 6.75Z",
  },
  thirst: {
    viewBox: "0 0 32 42",
    d: "M2.5996 0C1.87647 0 1.18585 0.300625 0.698347 0.82875C0.210847 1.35687 -0.0491529 2.06375 0.00772211 2.78688L2.34772 35.5631C2.59147 38.9675 5.41897 41.6 8.83147 41.6H22.3677C25.7802 41.6 28.6077 38.9675 28.8515 35.5631L31.1915 2.78688C31.2402 2.06375 30.9965 1.35687 30.5008 0.82875C30.0052 0.300625 29.3227 0 28.5996 0H2.5996ZM5.93085 12.7156L5.3946 5.2H25.8127L25.2765 12.7156L23.3102 13.6988C21.734 14.4869 19.8815 14.4869 18.3052 13.6988C16.6071 12.8538 14.6083 12.8538 12.9102 13.6988C11.334 14.4869 9.48147 14.4869 7.90522 13.6988L5.93085 12.7156Z",
  },
  armor: {
    viewBox: "0 0 45 47",
    d: "M22.1158 0C22.5399 0 22.9639 0.0921876 23.3511 0.267344L40.7193 7.63313C42.7474 8.49047 44.2593 10.4909 44.25 12.9063C44.2039 22.0513 40.4427 38.7833 24.5588 46.3888C23.0193 47.1263 21.2308 47.1263 19.6913 46.3888C3.79817 38.7833 0.0461357 22.0513 4.19314e-05 12.9063C-0.00917682 10.4909 1.5027 8.49047 3.53082 7.63313L20.8897 0.267344C21.2769 0.0921876 21.6918 0 22.1158 0ZM22.1158 6.15813V41.0142C34.8377 34.8561 38.2579 21.2123 38.3408 13.0445L22.1158 6.16734V6.15813Z",
  },
  stress: {
    viewBox: "0 0 50 52",
    d: "M11.2903 5.6875C11.2903 2.54922 13.8206 0 16.9355 0H19.3548C21.1391 0 22.5806 1.45234 22.5806 3.25V48.75C22.5806 50.5477 21.1391 52 19.3548 52H16.129C13.125 52 10.5948 49.9281 9.87903 47.125C9.80847 47.125 9.74798 47.125 9.67742 47.125C5.22177 47.125 1.6129 43.4891 1.6129 39C1.6129 37.1719 2.21774 35.4859 3.22581 34.125C1.27016 32.6422 0 30.2859 0 27.625C0 24.4867 1.77419 21.7547 4.35484 20.4039C3.63911 19.1852 3.22581 17.7633 3.22581 16.25C3.22581 11.7609 6.83468 8.125 11.2903 8.125V5.6875ZM38.7097 5.6875V8.125C43.1653 8.125 46.7742 11.7609 46.7742 16.25C46.7742 17.7734 46.3609 19.1953 45.6452 20.4039C48.2359 21.7547 50 24.4766 50 27.625C50 30.2859 48.7298 32.6422 46.7742 34.125C47.7823 35.4859 48.3871 37.1719 48.3871 39C48.3871 43.4891 44.7782 47.125 40.3226 47.125C40.252 47.125 40.1915 47.125 40.121 47.125C39.4052 49.9281 36.875 52 33.871 52H30.6452C28.8609 52 27.4194 50.5477 27.4194 48.75V3.25C27.4194 1.45234 28.8609 0 30.6452 0H33.0645C36.1794 0 38.7097 2.54922 38.7097 5.6875Z",
  },
};

// Palette lifted straight from the Figma export's fills — each stat icon
// ships in exactly these four color tiers (Vector-7..30). The "empty" state
// (0%) is deliberately white, not one of the Figma tones: health/hunger/
// thirst never hide at 0, so the icon needs to stay clearly visible until
// the player is revived / eats / drinks.
export const RING_COLORS = {
  high: "#2C9FE7",
  medium: "#E7BB2C",
  low: "#E76D2C",
  critical: "#E7422C",
  empty: "#FEFEFE",
};
const RING_TRACK_COLOR = "#3A3A3A";
const RING_BG_COLOR = "#161616";
const RING_WHITE = "#FEFEFE";

export const getVitalTierColor = (value: number) => {
  if (value <= 0) return RING_COLORS.empty;
  if (value < 25) return RING_COLORS.critical;
  if (value < 50) return RING_COLORS.low;
  if (value < 75) return RING_COLORS.medium;
  return RING_COLORS.high;
};

const RING_SIZE = 100;
const RING_CENTER = RING_SIZE / 2;
const HALO_RADIUS = 50;
const ARC_RADIUS = 42.65;
const ARC_STROKE_WIDTH = 8.37;
const ARC_CIRCUMFERENCE = 2 * Math.PI * ARC_RADIUS;

export const RingIcon = ({
  value,
  icon,
  iconColor,
  ringColor,
  bgColor = RING_BG_COLOR,
  showArc = true,
  size = "md",
  stressFill = false,
}: {
  value: number;
  icon: { viewBox: string; d: string };
  iconColor: string;
  ringColor: string;
  bgColor?: string;
  showArc?: boolean;
  stressFill?: boolean;
  size?: "sm" | "md";
}) => {
  const boxSize = size === "sm" ? "3.6vh" : "4.2vh";
  const clamped = Number.isFinite(value) ? Math.max(0, Math.min(value, 100)) : 0;
  const dashOffset = ARC_CIRCUMFERENCE - (clamped / 100) * ARC_CIRCUMFERENCE;

  return (
    <Box style={{ position: "relative", width: boxSize, height: boxSize, flexShrink: 0 }}>
      <svg viewBox={`0 0 ${RING_SIZE} ${RING_SIZE}`} width="100%" height="100%">
        <circle cx={RING_CENTER} cy={RING_CENTER} r={HALO_RADIUS} fill={stressFill ? "#161616" : RING_TRACK_COLOR} fillOpacity={0.69} />
        <circle cx={RING_CENTER} cy={RING_CENTER} r={ARC_RADIUS - ARC_STROKE_WIDTH / 2 - 1} fill={bgColor} />
        {showArc && (
          <circle
            cx={RING_CENTER}
            cy={RING_CENTER}
            r={ARC_RADIUS}
            fill="none"
            stroke={ringColor}
            strokeOpacity={1}
            strokeWidth={ARC_STROKE_WIDTH}
            strokeLinecap="butt"
            strokeDasharray={ARC_CIRCUMFERENCE}
            strokeDashoffset={dashOffset}
            transform={`rotate(0 ${RING_CENTER} ${RING_CENTER})`}
            style={{ transition: "stroke-dashoffset 0.25s ease, stroke 0.25s ease" }}
          />
        )}
      </svg>

      {stressFill && <Box style={{
        position: "absolute", inset: 0, borderRadius: "50%",
        background: `conic-gradient(from 90deg, ${ringColor} ${clamped}%, transparent 0)`, opacity: 1,
      }} />}
      <svg
        viewBox={icon.viewBox}
        preserveAspectRatio="xMidYMid meet"
        style={{
          position: "absolute",
          top: "50%",
          left: "50%",
          transform: "translate(-50%, -50%)",
          width: "60%",
          height: "60%",
        }}
      >
        <path d={icon.d} fill={iconColor} fillOpacity={1} />
      </svg>
    </Box>
  );
};

export const RingPlayerHud = ({
  health,
  armor,
  hunger,
  thirst,
  stress,
  talking,
  voice = 3,
  size = "md",
}: {
  health: number;
  armor: number;
  hunger: number;
  thirst: number;
  stress: number;
  talking: string | boolean;
  voice?: number;
  size?: "sm" | "md";
}) => {
  const micState: "off" | "voice" | "radio" = !talking
    ? "off"
    : talking === "voice"
      ? "voice"
      : "radio";
  const micIcon =
    micState === "off" ? "micOff" : micState === "voice" ? "micOn" : "micRadio";

  return (
    <Flex align="center" gap="1vh" mb="2.2vh">
      <Flex align="center" gap="0.9vh">
        <RingIcon
          size={size}
          value={voice <= 1.5 ? 25 : voice <= 3 ? 50 : 100}
          icon={RING_ICON_PATHS[micIcon]}
          iconColor={micState === "off" ? RING_WHITE : RING_COLORS.high}
          ringColor={micState === "off" ? RING_WHITE : RING_COLORS.high}
        />

        <Box
          style={{
            width: 1,
            height: size === "sm" ? "2.6vh" : "3.1vh",
            alignSelf: "center",
            backgroundColor: "rgba(0, 0, 0, 0.7)",
          }}
        />

        <RingIcon
          size={size}
          value={health}
          icon={RING_ICON_PATHS.heart}
          iconColor={getVitalTierColor(health)}
          ringColor={getVitalTierColor(health)}
        />
        <RingIcon
          size={size}
          value={hunger}
          icon={RING_ICON_PATHS.hunger}
          iconColor={getVitalTierColor(hunger)}
          ringColor={getVitalTierColor(hunger)}
        />
        <RingIcon
          size={size}
          value={thirst}
          icon={RING_ICON_PATHS.thirst}
          iconColor={getVitalTierColor(thirst)}
          ringColor={getVitalTierColor(thirst)}
        />

        {armor > 0 && (
          <RingIcon
            size={size}
            value={armor}
            icon={RING_ICON_PATHS.armor}
            iconColor={getVitalTierColor(armor)}
            ringColor={getVitalTierColor(armor)}
          />
        )}
      </Flex>

      {stress > 0 && (
        <>
        <Box style={{ width: 1, height: size === "sm" ? "2.6vh" : "3.1vh", background: "rgba(0,0,0,.7)" }} />
        <RingIcon
          size={size}
          value={stress}
          icon={RING_ICON_PATHS.stress}
          iconColor={RING_WHITE}
          ringColor={stress >= 100 ? "#EF2222" : stress >= 75 ? RING_COLORS.critical : stress >= 50 ? RING_COLORS.low : RING_COLORS.medium}
          bgColor="transparent"
          stressFill
          showArc={false}
        />
        </>
      )}
    </Flex>
  );
};
