import { defineConfig, devices } from '@playwright/test';

const PORT = 4321;
const BASE_URL = `http://localhost:${PORT}`;

export default defineConfig({
  testDir: './tests/e2e',
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: 0,
  workers: process.env.CI ? 1 : undefined,
  reporter: [['list'], ['html', { open: 'never' }]],
  use: {
    baseURL: BASE_URL,
    trace: 'retain-on-failure',
  },
  projects: [{ name: 'chromium', use: { ...devices['Desktop Chrome'] } }],
  webServer: {
    // `--ignore-lock`: when Astro detects an AI agent (e.g. Claude Code, via
    // the CLAUDECODE variable) `astro dev` detaches into the background and
    // its parent exits, so Playwright reports "Process from config.webServer
    // exited early". `--ignore-lock` keeps it in the foreground.
    command: `{{RUN}} dev --port ${PORT} --ignore-lock`,
    url: BASE_URL,
    // Never reuse a server Playwright didn't start: it may have been started
    // with real keys in its environment. A busy port fails the run instead.
    reuseExistingServer: false,
    timeout: 120_000,
  },
});
