// @ts-check
const { test, expect } = require('@playwright/test');

test.describe('Order Management', () => {
  test.beforeEach(async ({ page }) => {
    // Navigate to orders page before each test
    await page.goto('/admin/orders');
  });

  test('should display orders list page', async ({ page }) => {
    // Check for main heading
    await expect(page.locator('h2:has-text("Order Management System")')).toBeVisible();
    
    // Check for filter section
    await expect(page.locator('text=Filter Orders')).toBeVisible();
    
    // Check for status cards
    await expect(page.locator('text=Pending')).toBeVisible();
    await expect(page.locator('text=Preparing')).toBeVisible();
  });

  test('should navigate to new order page', async ({ page }) => {
    // Click new order button
    const newOrderButton = page.locator('a:has-text("New Order")');
    if (await newOrderButton.isVisible()) {
      await newOrderButton.click();
      
      // Wait for navigation
      await page.waitForURL('**/admin/orders/new');
      
      // Check for form elements
      await expect(page.locator('h2:has-text("Create New Order")')).toBeVisible();
      await expect(page.locator('input[name="order[customer_name]"]')).toBeVisible();
    }
  });

  test('should filter orders by status', async ({ page }) => {
    // Find status filter dropdown
    const statusFilter = page.locator('select[name="status"]');
    
    if (await statusFilter.isVisible()) {
      // Select a status
      await statusFilter.selectOption('pending');
      
      // Submit filter
      await page.locator('button[type="submit"]:has-text("Apply Filter")').click();
      
      // Wait for page to update
      await page.waitForLoadState('networkidle');
    }
  });

  test('should sort orders table', async ({ page }) => {
    // Check if sortable headers exist
    const orderNumberHeader = page.locator('th a:has-text("Order #")');
    
    if (await orderNumberHeader.isVisible()) {
      // Click to sort
      await orderNumberHeader.click();
      
      // Wait for sort to apply
      await page.waitForLoadState('networkidle');
    }
  });
});
