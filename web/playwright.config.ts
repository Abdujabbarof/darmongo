import { defineConfig, devices } from "@playwright/test";

// Testlar ishlab turgan saytga qarshi: BASE_URL (standart http://localhost:3000) va API (:8080) ko‘tarilgan bo‘lishi kerak.
export default defineConfig({
  testDir: "./tests",
  // Lokal API’da test zaxirasini to‘ldirish (kam qolgan filiallarga A08 kirim) — tests/global-setup.ts
  globalSetup: "./tests/global-setup.ts",
  outputDir: "./test-results/artifacts",
  timeout: 60_000,
  fullyParallel: true,
  workers: process.env.CI ? 2 : 4,
  reporter: [["list"], ["html", { open: "never", outputFolder: "playwright-report" }]],
  use: {
    baseURL: process.env.BASE_URL ?? "http://localhost:3000",
    trace: "retain-on-failure",
    locale: "uz-UZ",
    timezoneId: "Asia/Tashkent",
  },
  projects: [{ name: "chromium", use: { ...devices["Desktop Chrome"] } }],
});
