import { useMemo } from "react";
import { Box, Flex, Stack, Text } from "@mantine/core";

type GaugeIconKey = "fuel" | "engine" | "seatbeltOk" | "seatbeltWarn" | "lockOpen" | "lockClosed";

// Icon glyphs pulled directly from the user's Figma file (fileKey DfzqjAlRFLlQ5fozcJhLR5)
// via get_design_context/asset download — not traced from a flat SVG export this time.
const GAUGE_ICON_PATHS: Record<GaugeIconKey, { viewBox: string; paths: string[] }> = {
  fuel: {
    viewBox: "0 0 39 40",
    paths: [
      "M1.25806 5C1.25806 2.24219 3.51472 0 6.29032 0H18.871C21.6466 0 23.9032 2.24219 23.9032 5V20H24.5323C28.3536 20 31.4516 23.0781 31.4516 26.875V29.375C31.4516 30.4141 32.2929 31.25 33.3387 31.25C34.3845 31.25 35.2258 30.4141 35.2258 29.375V17.3438C33.0556 16.7891 31.4516 14.8281 31.4516 12.5V7.85156L29.423 5.64062C28.7232 4.875 28.7782 3.6875 29.5488 2.99219C30.3194 2.29688 31.5145 2.35156 32.2143 3.11719L37.852 9.27344C38.5911 10.0781 39 11.125 39 12.2187V29.375C39 32.4844 36.4681 35 33.3387 35C30.2093 35 27.6774 32.4844 27.6774 29.375V26.875C27.6774 25.1484 26.27 23.75 24.5323 23.75H23.9032V36.3594C24.6345 36.6172 25.1613 37.3125 25.1613 38.125C25.1613 39.1641 24.32 40 23.2742 40H1.8871C0.841331 40 0 39.1641 0 38.125C0 37.3047 0.526814 36.6172 1.25806 36.3594V5ZM6.29032 6.25V13.75C6.29032 14.4375 6.85645 15 7.54839 15H17.6129C18.3048 15 18.871 14.4375 18.871 13.75V6.25C18.871 5.5625 18.3048 5 17.6129 5H7.54839C6.85645 5 6.29032 5.5625 6.29032 6.25Z",
    ],
  },
  engine: {
    viewBox: "0 0 35 21",
    paths: [
      "M34.3309 7.56466H33.5668C33.2509 7.56466 32.9928 7.82197 32.9928 8.13787V18.0943C32.9928 18.4103 33.2497 18.6683 33.5668 18.6683H34.3309C34.6465 18.6683 34.9041 18.4106 34.9041 18.0943V8.13749C34.9041 7.82197 34.6468 7.56466 34.3309 7.56466Z",
      "M0.57321 7.07994C0.257692 7.07994 0 7.33686 0 7.65315V18.5833C0 18.8989 0.257304 19.1569 0.57321 19.1569H2.13139C2.4473 19.1569 2.70461 18.8996 2.70461 18.5833V7.65626C2.70461 7.34074 2.44769 7.08305 2.13139 7.08305H0.57321V7.07994Z",
      "M22.3606 20.9053C23.639 20.4093 24.9096 19.8982 26.1852 19.4026C26.299 19.3587 26.4313 19.3436 26.5528 19.3405C27.4966 19.3366 28.4404 19.3366 29.3812 19.3366C30.3588 19.3366 30.9871 18.7079 30.9871 17.7198V14.4867C30.9871 14.255 31.1738 14.0718 31.402 14.0718L31.8095 14.0613C32.1331 14.0613 32.1521 13.936 32.1622 13.712L32.1704 11.8348C32.1704 11.6482 32.0194 11.4968 31.832 11.4968H31.395C31.1629 11.4968 30.9762 11.3094 30.9762 11.0777L30.9902 7.15756C31.0014 6.57698 30.7667 6.17686 30.3215 5.85668C29.5574 5.30559 27.3057 3.70743 26.9378 3.47225C26.6847 3.30653 26.4088 3.24056 26.1003 3.24444L22.2166 3.24056C21.8856 3.24056 21.6178 2.97239 21.6178 2.64174V2.52065C21.6178 2.1865 21.8895 1.91445 22.224 1.91445H25.744C26.0777 1.91445 26.3502 1.64279 26.3502 1.30825V0.606198C26.3502 0.272052 26.0781 0 25.744 0H14.0574C13.7229 0 13.4512 0.271664 13.4512 0.606198V1.30825C13.4512 1.6424 13.7229 1.91445 14.0574 1.91445H17.8669C18.2014 1.91445 18.4735 2.1865 18.4735 2.52065V2.66036C18.4735 2.99102 18.2053 3.26268 17.87 3.2588L14.0236 3.24444C13.2882 3.22232 12.6863 3.47225 12.1274 3.87625C11.3117 4.4677 10.511 5.07778 9.71001 5.68786C9.50782 5.84193 9.25439 5.92654 9.00097 5.92265C8.22983 5.91489 7.45792 5.91489 6.6864 5.92265C5.72742 5.93003 5.10687 6.54709 5.0991 7.50995L5.10997 10.1882C5.10997 10.4156 4.92602 10.603 4.69471 10.603H4.33495C3.89757 10.603 3.5448 10.9558 3.5448 11.3932V15.637C3.5448 16.0739 3.89757 16.4263 4.33495 16.4263H4.68385C4.91166 16.4263 5.09872 16.6107 5.09872 16.8416C5.09872 17.4509 5.09483 18.5864 5.09872 19.2435C5.09872 19.854 5.08785 21 6.20477 21H21.872C22.0373 21.0008 22.21 20.9678 22.3606 20.9053Z",
    ],
  },
  seatbeltOk: {
    viewBox: "0 0 32 38",
    paths: [
      "M15.6691 23.2848C19.1651 23.2848 22.3796 23.9107 25.0516 24.9922C25.1262 24.2669 25.1486 23.5678 25.1081 22.8986C24.6326 15.0145 23.7269 12.5068 21.1922 10.7183L7.29468 24.6158C9.75239 23.7678 12.6022 23.2849 15.6692 23.2849L15.6691 23.2848Z",
      "M6.63232 27.0595C7.3033 30.033 8.75381 33.4036 10.8285 37.1531C10.8793 37.2449 10.9296 37.3278 10.979 37.4104H14.3231C11.1199 31.8163 10.632 29.3395 11.2425 28.3257C11.2425 28.3257 14.6341 28.086 15.7667 28.086C16.8989 28.086 20.2905 28.3257 20.2905 28.3257C20.9009 29.3396 20.4136 31.8163 17.2099 37.4104H20.3601C20.4091 37.3283 20.4595 37.2444 20.5098 37.1531C22.5844 33.4036 24.0344 30.033 24.7059 27.0601C22.1736 25.9465 19.0324 25.2715 15.6692 25.2715C12.3058 25.2716 9.16551 25.9456 6.63254 27.0598L6.63232 27.0595Z",
      "M26.5368 5.37358L25.1322 3.96899L19.4285 9.67339C20.0914 10.0177 20.675 10.3536 21.1924 10.7183L26.5368 5.37358Z",
      "M25.0514 24.9923C24.983 25.6584 24.8664 26.3475 24.7058 27.0598C26.8643 28.0088 28.5818 29.2762 29.6037 30.7288L31.049 29.284C29.7272 27.5224 27.645 26.0428 25.0512 24.9922L25.0514 24.9923Z",
      "M6.23049 22.8986C6.23098 22.8885 6.23183 22.8792 6.23219 22.8695L0 29.1017L1.40459 30.5063L1.47339 30.4375L1.748 30.7116C2.77082 29.266 4.48386 28.0052 6.63312 27.0598C6.29727 25.5723 6.15331 24.1827 6.23053 22.8985L6.23049 22.8986Z",
      "M17.6264 8.78128V6.95826C18.7102 6.30053 19.4367 5.11273 19.4367 3.75222C19.4367 1.68018 17.7566 0 15.6844 0C13.6124 0 11.9322 1.68005 11.9322 3.75222C11.9322 5.10603 12.6517 6.28909 13.727 6.94891V8.77326C8.34865 11.3798 6.88623 12.0716 6.23218 22.8693L19.4279 9.67329C18.8815 9.38954 18.2838 9.09948 17.6261 8.78128H17.6264Z",
    ],
  },
  seatbeltWarn: {
    viewBox: "0 0 32 38",
    paths: [
      "M15.669 23.2848C19.165 23.2848 22.3794 23.9107 25.0514 24.9923C25.1261 24.267 25.1485 23.5679 25.1079 22.8987C24.6325 15.0145 23.7267 12.5068 21.1921 10.7183L7.29456 24.6158C9.75227 23.7679 12.6021 23.2849 15.6691 23.2849L15.669 23.2848Z",
      "M6.63232 27.0595C7.3033 30.0329 8.75381 33.4036 10.8285 37.153C10.8793 37.2448 10.9296 37.3278 10.979 37.4103H14.3231C11.1199 31.8163 10.632 29.3394 11.2425 28.3256C11.2425 28.3256 14.6341 28.086 15.7667 28.086C16.8989 28.086 20.2905 28.3256 20.2905 28.3256C20.9009 29.3395 20.4136 31.8163 17.2099 37.4103H20.3601C20.4091 37.3282 20.4595 37.2443 20.5098 37.153C22.5844 33.4036 24.0344 30.033 24.7059 27.0601C22.1736 25.9464 19.0324 25.2714 15.6692 25.2714C12.3058 25.2716 9.16551 25.9456 6.63254 27.0597L6.63232 27.0595Z",
      "M26.537 5.37354L25.1324 3.96895L19.4286 9.67335C20.0916 10.0176 20.6751 10.3536 21.1925 10.7182L26.537 5.37354Z",
      "M25.0514 24.9923C24.983 25.6584 24.8664 26.3474 24.7058 27.0598C26.8643 28.0088 28.5818 29.2762 29.6037 30.7288L31.049 29.284C29.7272 27.5224 27.645 26.0428 25.0512 24.9922L25.0514 24.9923Z",
      "M6.23049 22.8986C6.23098 22.8885 6.23183 22.8792 6.23219 22.8695L0 29.1016L1.40459 30.5062L1.47339 30.4374L1.748 30.7116C2.77082 29.2659 4.48386 28.0052 6.63312 27.0597C6.29727 25.5722 6.15331 24.1826 6.23053 22.8985L6.23049 22.8986Z",
      "M17.6264 8.78128V6.95826C18.7102 6.30053 19.4367 5.11273 19.4367 3.75222C19.4367 1.68018 17.7566 1.90735e-06 15.6844 1.90735e-06C13.6124 1.90735e-06 11.9322 1.68005 11.9322 3.75222C11.9322 5.10603 12.6517 6.28909 13.727 6.94891V8.77327C8.34865 11.3798 6.88623 12.0716 6.23218 22.8693L19.4279 9.67329C18.8815 9.38955 18.2838 9.09948 17.6261 8.78128H17.6264Z",
    ],
  },
  // Open padlock — shown while the vehicle is unlocked.
  lockOpen: {
    viewBox: "0 0 29 33",
    paths: [
      "M17.4 7.76471C17.4 5.62335 19.134 3.88235 21.2667 3.88235C23.3994 3.88235 25.1333 5.62335 25.1333 7.76471V9.70588C25.1333 10.7796 25.9973 11.6471 27.0667 11.6471C28.136 11.6471 29 10.7796 29 9.70588V7.76471C29 3.47592 25.5381 0 21.2667 0C16.9952 0 13.5333 3.47592 13.5333 7.76471V11.6471H3.86667C1.73396 11.6471 0 13.3881 0 15.5294V29.1176C0 31.259 1.73396 33 3.86667 33H19.3333C21.466 33 23.2 31.259 23.2 29.1176V15.5294C23.2 13.3881 21.466 11.6471 19.3333 11.6471H17.4V7.76471Z",
    ],
  },
  // Closed padlock — shown while the vehicle is locked.
  lockClosed: {
    viewBox: "0 0 23 33",
    paths: [
      "M7.66667 7.76471V11.6471H15.3333V7.76471C15.3333 5.62335 13.6143 3.88235 11.5 3.88235C9.38568 3.88235 7.66667 5.62335 7.66667 7.76471ZM3.83333 11.6471V7.76471C3.83333 3.47592 7.26536 0 11.5 0C15.7346 0 19.1667 3.47592 19.1667 7.76471V11.6471C21.281 11.6471 23 13.3881 23 15.5294V29.1176C23 31.259 21.281 33 19.1667 33H3.83333C1.71901 33 0 31.259 0 29.1176V15.5294C0 13.3881 1.71901 11.6471 3.83333 11.6471Z",
    ],
  },
};

const GAUGE_COLORS = {
  numberText: "#D9D9D9",
  unitText: "#6D6D6D",
  track: "#3A3A3A",
  gasWhite: "#D9D9D9",
  gasYellow: "#E7BB2C",
  gasRed: "#E7422C",
  evBlue: "#2C9FE7",
  iconNeutral: "#C7C7C7",
  seatbeltOk: "#27A82B",
  seatbeltWarn: "#A83627",
  badgeBg: "#161616",
};

const polarToCartesian = (cx: number, cy: number, r: number, angleDeg: number) => {
  const rad = ((angleDeg - 90) * Math.PI) / 180;
  return { x: cx + r * Math.cos(rad), y: cy + r * Math.sin(rad) };
};

const GaugeIcon = ({
  icon,
  color,
  size = "2.4vh",
}: {
  icon: GaugeIconKey;
  color?: string;
  size?: string;
}) => {
  const data = GAUGE_ICON_PATHS[icon];

  return (
    <svg viewBox={data.viewBox} width={size} height={size} style={{ display: "block", flexShrink: 0 }}>
      {data.paths.map((d, i) => (
        <path key={i} d={d} fill={color ?? GAUGE_COLORS.iconNeutral} />
      ))}
    </svg>
  );
};

const IconBadge = ({ icon, color }: { icon: GaugeIconKey; color?: string }) => (
  <Box
    style={{
      width: "4.4vh",
      height: "4.4vh",
      borderRadius: "50%",
      backgroundColor: GAUGE_COLORS.badgeBg,
      display: "flex",
      alignItems: "center",
      justifyContent: "center",
      flexShrink: 0,
    }}
  >
    <GaugeIcon icon={icon} color={color} size="2.1vh" />
  </Box>
);

const FuelBar = ({ fuel }: { fuel: number }) => {
  const clamped = Math.max(0, Math.min(fuel, 100));

  return (
    <Box
      style={{
        width: "1.3vh",
        height: "11vh",
        borderRadius: "0.65vh",
        backgroundColor: "#232323",
        display: "flex",
        flexDirection: "column",
        justifyContent: "flex-end",
        overflow: "hidden",
        flexShrink: 0,
      }}
    >
      <Box
        style={{
          width: "100%",
          height: `${clamped}%`,
          backgroundColor: GAUGE_COLORS.iconNeutral,
          transition: "height 0.25s ease",
        }}
      />
    </Box>
  );
};

// The dial's dashed ring behaves like a tachometer redline, not a speed
// gauge: dashes light up with RPM, and (for gas vehicles) the physical
// position of each dash is permanently white/yellow/red regardless of
// current RPM — only whether it's lit changes.
const DASH_COUNT = 30;
const START_ANGLE = -160;
const END_ANGLE = 160;
const SWEEP = END_ANGLE - START_ANGLE;
const DASH_INNER_RADIUS = 84;
const DASH_OUTER_RADIUS = 97;
const DASH_WIDTH = 4.5;

const getDashColor = (index: number, isElectric: boolean) => {
  if (isElectric) return GAUGE_COLORS.evBlue;

  const t = index / (DASH_COUNT - 1);
  if (t < 0.6) return GAUGE_COLORS.gasWhite;
  if (t < 0.85) return GAUGE_COLORS.gasYellow;
  return GAUGE_COLORS.gasRed;
};

const RpmDashRing = ({ rpm, isElectric }: { rpm: number; isElectric: boolean }) => {
  // rpm arrives as 0-1 from the game (occasionally 0-100 already) — same
  // defensive normalization the old SpeedometerGauge used.
  const normalizedRpm = rpm > 1 ? rpm : rpm * 100;
  const litCount = Math.round((Math.max(0, Math.min(normalizedRpm, 100)) / 100) * DASH_COUNT);

  return useMemo(
    () => (
      <>
        {Array.from({ length: DASH_COUNT }).map((_, i) => {
          const angle = START_ANGLE + (SWEEP / (DASH_COUNT - 1)) * i;
          const inner = polarToCartesian(0, 0, DASH_INNER_RADIUS, angle);
          const outer = polarToCartesian(0, 0, DASH_OUTER_RADIUS, angle);
          const lit = i < litCount;

          return (
            <line
              key={i}
              x1={inner.x}
              y1={inner.y}
              x2={outer.x}
              y2={outer.y}
              stroke={lit ? getDashColor(i, isElectric) : GAUGE_COLORS.track}
              strokeWidth={DASH_WIDTH}
              strokeLinecap="round"
              style={{ transition: "stroke 0.15s ease" }}
            />
          );
        })}
      </>
    ),
    [litCount, isElectric]
  );
};

export const CircularSpeedGauge = ({
  speed,
  speedUnit,
  gear,
  rpm,
  isElectric = false,
}: {
  speed: number;
  speedUnit: string;
  gear: string | number;
  rpm: number;
  isElectric?: boolean;
}) => {
  const unitLabel = speedUnit === "MPH" ? "MPH" : "KM/T";

  return (
    <Box style={{ position: "relative", width: "26vh", height: "26vh", flexShrink: 0 }}>
      <svg viewBox="-110 -110 220 220" style={{ width: "100%", height: "100%" }}>
        <circle cx={0} cy={0} r={100} fill="rgba(10, 10, 12, 0.55)" />
        <RpmDashRing rpm={rpm} isElectric={isElectric} />
      </svg>

      <Box
        style={{
          position: "absolute",
          top: "20.5%",
          left: "50%",
          transform: "translate(-50%, -50%)",
          width: "4.7vh",
          height: "4.7vh",
          borderRadius: "50%",
          border: "0.15vh solid #6D6D6D",
          display: "flex",
          alignItems: "center",
          justifyContent: "center",
        }}
      >
        <Text fz="2.5vh" fw={400} ff="Afacad" lh={1} c={GAUGE_COLORS.numberText}>
          {gear}
        </Text>
      </Box>

      <Text
        style={{ position: "absolute", top: "58%", left: "54%", transform: "translate(-50%, -50%)" }}
        fz="8vh"
        fw={400}
        ff="Afacad"
        lh={1}
        c={GAUGE_COLORS.numberText}
      >
        {Math.round(speed)}
      </Text>

      <Text
        style={{ position: "absolute", top: "78%", left: "76%", transform: "translate(-50%, -50%)" }}
        fz="3vh"
        fw={400}
        ff="Afacad"
        lh={1}
        c={GAUGE_COLORS.unitText}
      >
        {unitLabel}
      </Text>
    </Box>
  );
};

export const VehicleGaugeCluster = ({
  fuel,
  seatbeltOn,
  locked,
}: {
  fuel: number;
  seatbeltOn: boolean;
  locked: boolean;
}) => (
  <Flex align="center" gap="1vh">
    <FuelBar fuel={fuel} />
    <GaugeIcon icon="fuel" size="2.6vh" />

    <Stack gap="0.8vh" align="center">
      <IconBadge
        icon={seatbeltOn ? "seatbeltOk" : "seatbeltWarn"}
        color={seatbeltOn ? GAUGE_COLORS.seatbeltOk : GAUGE_COLORS.seatbeltWarn}
      />
      <IconBadge icon="engine" />
      <IconBadge icon={locked ? "lockClosed" : "lockOpen"} />
    </Stack>
  </Flex>
);
