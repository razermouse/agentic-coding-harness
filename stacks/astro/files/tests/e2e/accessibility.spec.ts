import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

// axe on every public page. Add each new page here (.claude/rules/testing.md).
// Each test first checks it loaded the page it meant to, because the dev
// server answers a mistyped path with the 404 page, which could pass axe.

test.use({ reducedMotion: 'reduce' });

const PAGES = ['/'];

for (const path of PAGES) {
  test(`${path} has no detectable a11y violations`, async ({ page }) => {
    const response = await page.goto(path);
    expect(response?.status()).toBe(200);
    const results = await new AxeBuilder({ page }).analyze();
    expect(results.violations).toEqual([]);
  });
}

test('the 404 page has no detectable a11y violations', async ({ page }) => {
  const response = await page.goto('/this-page-does-not-exist');
  expect(response?.status()).toBe(404);
  const results = await new AxeBuilder({ page }).analyze();
  expect(results.violations).toEqual([]);
});
