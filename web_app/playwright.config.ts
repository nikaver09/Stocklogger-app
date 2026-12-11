import { defineConfig } from '@playwright/test';

export default defineConfig({
  testDir: './browser-tests',
  workers: 1,
  timeout: 45_000,
  use: {
    channel: 'chrome',
    headless: true,
    baseURL: 'http://127.0.0.1:4173',
    hasTouch: true,
    isMobile: true,
    deviceScaleFactor: 3,
    launchOptions: { args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] },
  },
  webServer: {
    command: 'npm run preview -- --host 127.0.0.1 --port 4173 --strictPort',
    url: 'http://127.0.0.1:4173',
    reuseExistingServer: false,
  },
});
