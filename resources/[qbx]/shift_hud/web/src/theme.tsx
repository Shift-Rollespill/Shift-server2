import { createTheme } from "@mantine/core";

const theme = createTheme({
  defaultRadius: "xs",
  fontFamily: "Tussilago, sans-serif",

  colors: {
    // Matches ox_inventory's palette ($mainColor/$secondaryColor #080C12, border #373A40)
    dark:[
      "#C1C2C5",
      "#A6A7AB",
      "#909296",
      "#5c5f66",
      "#373A40",
      "#2C2E33",
      "#25262b",
      "#1A1B1E",
      "#080C12",
      "#04060A",
    ],
    // Matches ox_inventory's $secondaryColorHighlight accent (#00B4C8) at shade 4
    blue: [
      "#CCFAFF",
      "#99F5FF",
      "#5CEFFF",
      "#0AE7FF",
      "#00B4C8",
      "#0097A8",
      "#00808F",
      "#006A75",
      "#005761",
      "#004047",
    ],
  },
});


export default theme;