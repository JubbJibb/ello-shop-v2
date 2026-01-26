# Playwright E2E Testing Setup

This document describes the Playwright end-to-end testing setup for Ello Shop v2.

## Quick Start

1. **Install dependencies:**
   ```bash
   npm install
   npx playwright install
   ```

2. **Set up test database:**
   ```bash
   RAILS_ENV=test bin/rails db:test:prepare
   ```

3. **Run tests:**
   ```bash
   npm run test:e2e
   ```

## Configuration

- **Config file:** `playwright.config.js`
- **Test directory:** `e2e/`
- **Base URL:** `http://localhost:3000` (automatically starts Rails test server)

## Test Files

- `e2e/example.spec.js` - Basic smoke tests for dashboard, orders, costs, and settings pages
- `e2e/orders.spec.js` - Order management workflow tests

## Running Tests

### All Tests
```bash
npm run test:e2e
```

### Interactive UI Mode
```bash
npm run test:e2e:ui
```

### Headed Mode (see browser)
```bash
npm run test:e2e:headed
```

### Debug Mode
```bash
npm run test:e2e:debug
```

### Specific Test File
```bash
npx playwright test e2e/orders.spec.js
```

### Specific Browser
```bash
npx playwright test --project=chromium
```

## CI/CD Integration

Playwright tests run automatically in GitHub Actions:
- Job: `e2e-test`
- Runs on: Ubuntu latest
- Browsers: Chromium (with dependencies)
- Reports: Uploaded as artifacts on failure

## Writing New Tests

Create test files in the `e2e/` directory following this pattern:

```javascript
const { test, expect } = require('@playwright/test');

test.describe('Feature Name', () => {
  test('should do something', async ({ page }) => {
    await page.goto('/admin/path');
    // Your test code here
    await expect(page.locator('selector')).toBeVisible();
  });
});
```

## Best Practices

1. Use descriptive test names
2. Group related tests with `test.describe()`
3. Use `page.waitForLoadState('networkidle')` after navigation
4. Use specific selectors (data-testid attributes recommended)
5. Clean up test data in `test.afterEach()` if needed

## Troubleshooting

### Tests fail to connect to server
- Ensure test database is set up: `RAILS_ENV=test bin/rails db:test:prepare`
- Check that port 3000 is available
- Verify DATABASE_URL is correct

### Browser not found
- Run: `npx playwright install`

### Tests timeout
- Increase timeout in `playwright.config.js`
- Check if Rails server is starting correctly
