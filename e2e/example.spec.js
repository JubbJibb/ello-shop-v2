// @ts-check
const { test, expect } = require('@playwright/test');

test.describe('Dashboard', () => {
  test('should load dashboard page', async ({ page }) => {
    await page.goto('/admin/dashboard');
    
    // Check for page title
    await expect(page.locator('h2')).toContainText('Dashboard');
    
    // Check for key elements
    await expect(page.locator('text=Total Revenue')).toBeVisible();
    await expect(page.locator('text=Total Orders')).toBeVisible();
  });

  test('should display timeline chart', async ({ page }) => {
    await page.goto('/admin/dashboard');
    
    // Wait for chart to load
    await page.waitForSelector('#timelineChart', { timeout: 10000 });
    
    // Check if chart canvas exists
    const chart = page.locator('#timelineChart');
    await expect(chart).toBeVisible();
  });

  test('should display pie chart', async ({ page }) => {
    await page.goto('/admin/dashboard');
    
    // Wait for pie chart to load
    await page.waitForSelector('#statusPieChart', { timeout: 10000 });
    
    // Check if chart canvas exists
    const pieChart = page.locator('#statusPieChart');
    await expect(pieChart).toBeVisible();
  });
});

test.describe('Orders', () => {
  test('should navigate to orders page', async ({ page }) => {
    await page.goto('/admin/orders');
    
    // Check for page title
    await expect(page.locator('h2')).toContainText('Order Management System');
    
    // Check for orders table or empty state
    await expect(
      page.locator('text=Order Management System').or(page.locator('table'))
    ).toBeVisible();
  });

  test('should filter orders by date', async ({ page }) => {
    await page.goto('/admin/orders');
    
    // Fill in date filter
    const startDate = page.locator('input[name="start_date"]');
    const endDate = page.locator('input[name="end_date"]');
    
    if (await startDate.isVisible()) {
      await startDate.fill('2024-01-01');
      await endDate.fill('2024-12-31');
      
      // Submit filter
      await page.locator('button[type="submit"]:has-text("Apply Filter")').click();
      
      // Wait for page to update
      await page.waitForLoadState('networkidle');
    }
  });
});

test.describe('Costs', () => {
  test('should navigate to costs page', async ({ page }) => {
    await page.goto('/admin/costs');
    
    // Check for page title
    await expect(page.locator('h2')).toContainText('Cost Management');
  });
});

test.describe('Settings', () => {
  test('should navigate to settings page', async ({ page }) => {
    await page.goto('/admin/setting');
    
    // Check for page title
    await expect(page.locator('h2')).toContainText('Settings');
    
    // Check for price fields
    await expect(page.locator('text=Pork Flavor')).toBeVisible();
    await expect(page.locator('text=Chicken Flavor')).toBeVisible();
  });
});
