import { defineConfig } from "@playwright/test";
export default defineConfig({
  testDir: "./tests/browser",
  use: {
    baseURL: "http://127.0.0.1:5177",
    channel: "msedge",
    viewport: { width: 1920, height: 1080 },
  },
  workers: 1,
  reporter: "list",
  webServer: {
    command: "npm run dev -- --port 5177",
    url: "http://127.0.0.1:5177",
    reuseExistingServer: true,
  },
});
