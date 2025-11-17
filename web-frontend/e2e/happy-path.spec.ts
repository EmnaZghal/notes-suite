import { test, expect } from '@playwright/test';

test.describe('Happy path - NotesApp end-to-end flow', () => {
  test('should login and add a new note successfully', async ({ page }) => {

    await page.goto('http://localhost:4200');
    await expect(page).toHaveTitle(/NotesApp/i);

    await page.click('text=Login');
    await expect(page.locator('h2')).toContainText('Login');


    await page.fill('input[formcontrolname="email"]', 'test@gmail.com');
    await page.fill('input[formcontrolname="password"]', '12345678');


    await page.click('button[type="submit"]');
    await expect(page).toHaveURL(/dashboard/i);


    await page.click('button:has-text("Add Note")');
    await expect(page.locator('.modal h2')).toContainText('Add New Note');


    await page.fill('input[formcontrolname="title"]', 'Playwright E2E Note');
    await page.fill('textarea[formcontrolname="contentMd"]', 'This note was created during E2E testing.');
    await page.fill('input[placeholder="Enter tag..."]', 'test');
    await page.click('button:has-text("+")');


    await page.click('button.save-btn');
    await page.waitForTimeout(1000);


    const noteCard = page.locator('text=Playwright E2E Note');
    await expect(noteCard).toBeVisible();


    await expect(page.locator('.dashboard-container')).toContainText('Playwright E2E Note');
  });
});
