# End-to-End Tests with Playwright

This directory contains end-to-end (E2E) tests for the Ello Shop v2 application using Playwright.

## Setup

1. Install dependencies:
   ```bash
   npm install
   ```

2. Install Playwright browsers:
   ```bash
   npx playwright install
   ```

3. Ensure your test database is set up:
   ```bash
   RAILS_ENV=test bin/rails db:test:prepare
   ```

## Running Tests

### Run all E2E tests
```bash
npm run test:e2e
```

### Run tests in UI mode (interactive)
```bash
npm run test:e2e:ui
```

### Run tests in headed mode (see browser)
```bash
npm run test:e2e:headed
```

### Run tests in debug mode
```bash
npm run test:e2e:debug
```

### Run specific test file
```bash
npx playwright test e2e/orders.spec.js
```

### Run tests in specific browser
```bash
npx playwright test --project=chromium
```

## Test Structure

- `example.spec.js` - Basic smoke tests for main pages
- `orders.spec.js` - Order management workflow tests

## Configuration

Playwright configuration is in `playwright.config.js` at the root of the project.

## CI/CD

E2E tests run automatically in GitHub Actions CI workflow. The tests:
- Start a Rails test server
- Run Playwright tests against the server
- Upload test reports and screenshots on failure
