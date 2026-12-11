import { test, expect, type Page } from '@playwright/test';

// Only local fixtures are used. A test can never submit data to production.
async function fixtureBackend(page: Page, role = 'admin') {
  await page.route('**/*.supabase.co/**', route => route.abort());
  await page.route('**/assets/supabase-*.js', async route => {
    const original = await (await route.fetch()).text();
    const exports = [...original.matchAll(/export\s*\{([^}]+)\}/g)].at(-1)![1]
      .split(',').map(value => value.split(/\s+as\s+/).at(-1)!.trim());
    const body = `
      const profile = { id:'test-user', username:'Test administrator', email:'test@example.com', role:${JSON.stringify(role)}, active:true };
      const products = [
        { id:'product-1', sku:'BLT-001', name:'Hex bolts M8 for industrial warehouse equipment', stock_quantity:120, selling_price:12.50 },
        { id:'product-2', sku:'BOX-220', name:'Carton 40x30', stock_quantity:8, selling_price:75 }
      ];
      const fake = {
        auth: { getSession:async()=>({data:{session:{user:profile}},error:null}), getUser:async()=>({data:{user:profile},error:null}) },
        from(table) {
          let single = false;
          const chain = new Proxy({}, { get(_, method) {
            if(method === 'then') return (ok, fail) => Promise.resolve({data:single ? profile : table === 'profiles' ? [profile] : table === 'products' ? products : [],error:null}).then(ok,fail);
            if(['insert','update','upsert','delete'].includes(method)) throw Error('Unexpected test mutation');
            return () => { if(method === 'single') single=true; return chain; };
          }});
          return chain;
        },
        rpc(){throw Error('Unexpected test RPC');}
      };
      export { ${exports.map(name => `fake as ${name}`).join(',')} };
    `;
    await route.fulfill({ contentType: 'application/javascript', body });
  });
}

async function fits(page: Page) {
  expect(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth + 1)).toBe(true);
  const footer = page.locator('.global-footer');
  if (await footer.count()) {
    expect(await footer.evaluate(el => el.scrollWidth <= el.clientWidth + 1)).toBe(true);
    for (const button of await page.locator('.footer-nav > a, .footer-nav > div > button').all()) {
      const bounds = await button.boundingBox();
      expect(bounds!.x).toBeGreaterThanOrEqual(0);
      expect(bounds!.x + bounds!.width).toBeLessThanOrEqual(page.viewportSize()!.width + 1);
    }
  }
}

for (const size of [
  { width:320, height:640 }, { width:360, height:780 },
  { width:393, height:852 }, { width:412, height:915 },
  { width:600, height:960 }, { width:800, height:1100 },
  { width:844, height:390 },
]) {
  test(`workspace fits ${size.width}x${size.height}`, async ({ page }) => {
    await page.setViewportSize(size);
    await fixtureBackend(page);
    const errors: string[] = [];
    page.on('pageerror', error => errors.push(error.message));
    page.on('console', message => { if (message.type() === 'error') errors.push(message.text()); });
    await page.goto('/app.html');
    await expect(page.locator('#stats .stat b').first()).toHaveText('2');
    await expect(page.locator('#loadingOverlay'), errors.join('\n')).toHaveClass(/hidden/);
    await fits(page);
    const canvas = page.locator('#scene canvas');
    expect(await canvas.evaluate((el: HTMLCanvasElement) => el.width / el.clientWidth)).toBeLessThanOrEqual(1.26);
    // After stock animations settle, idle and hidden views must consume no draw calls.
    await page.waitForTimeout(2200);
    await page.evaluate(() => {
      const context = document.querySelector('canvas')!.getContext('webgl2')!;
      const original = context.drawElements.bind(context);
      (window as any).rackDraws = 0;
      context.drawElements = (...args) => { (window as any).rackDraws++; original(...args); };
    });
    await page.waitForTimeout(350);
    expect(await page.evaluate(() => (window as any).rackDraws)).toBe(0);

    for (const route of ['sales-pos','movement','inventory-products','deliveries','suppliers','categories','users','audit-logs','settings','sales-returns','sales-recent']) {
      await page.evaluate(hash => { location.hash = hash; }, route);
      await page.waitForTimeout(100);
      await fits(page);
    }
    await page.evaluate(() => { location.hash = 'sales-pos'; });
    await page.locator('[data-add-sku="BLT-001"]').click();
    await expect(page.locator('#cartLines .cart-line')).toHaveCount(1);
    expect(await page.locator('.cart-items-scroll').evaluate(el => el.scrollWidth <= el.clientWidth + 1)).toBe(true);
    await page.waitForTimeout(150);
    const hiddenDraws = await page.evaluate(() => (window as any).rackDraws);
    await page.waitForTimeout(350);
    expect(await page.evaluate(() => (window as any).rackDraws)).toBe(hiddenDraws);
    await page.locator('#salesNavGroup > button').click();
    await expect(page.locator('#salesSubmenu')).toBeVisible();
    const menu = await page.locator('#salesSubmenu').boundingBox();
    expect(menu!.x).toBeGreaterThanOrEqual(0);
    expect(menu!.x + menu!.width).toBeLessThanOrEqual(size.width + 1);
    expect(errors).toEqual([]);
    if (size.width === 393) await page.screenshot({ path:'../artifacts/optimized-pos.png' });
  });
}

test('sign-in, keyboard height and cashier navigation fit a narrow phone', async ({ page }) => {
  await page.setViewportSize({ width:320, height:360 });
  await page.goto('/');
  await fits(page);
  await page.locator('#loginEmail').fill('staff@example.com');
  await page.locator('#loginPassword').fill('not-a-real-login');
  await page.locator('#forgotPassword').click();
  await expect(page.locator('#resetModal')).toHaveClass(/open/);
  expect(await page.locator('.reset-card').evaluate(el => el.getBoundingClientRect().height <= innerHeight)).toBe(true);
  await fixtureBackend(page, 'employee');
  await page.goto('/app.html');
  await expect(page.locator('#stats .stat b').first()).toHaveText('2');
  await fits(page);
  await expect(page.locator('#navUsers')).toHaveCount(0);
});

test('camera interaction wakes the rack and app backgrounding pauses it', async ({ page }) => {
  await page.setViewportSize({ width:393, height:852 });
  await fixtureBackend(page);
  await page.goto('/app.html');
  await expect(page.locator('#loadingOverlay')).toHaveClass(/hidden/);
  await page.waitForTimeout(2200);
  await page.evaluate(() => {
    const context = document.querySelector('canvas')!.getContext('webgl2')!;
    const original = context.drawElements.bind(context);
    (window as any).rackDraws = 0;
    context.drawElements = (...args) => { (window as any).rackDraws++; original(...args); };
  });
  const bounds = (await page.locator('#scene canvas').boundingBox())!;
  await page.mouse.move(bounds.x + bounds.width / 2, bounds.y + bounds.height / 2);
  await page.mouse.down();
  await page.mouse.move(bounds.x + bounds.width / 2 + 40, bounds.y + bounds.height / 2 + 20, { steps:5 });
  await page.mouse.up();
  await expect.poll(() => page.evaluate(() => (window as any).rackDraws)).toBeGreaterThan(0);
  await page.evaluate(() => {
    window.stockLoggerAppVisible = false;
    window.dispatchEvent(new Event('stocklogger:visibility'));
  });
  const paused = await page.evaluate(() => (window as any).rackDraws);
  await page.waitForTimeout(350);
  expect(await page.evaluate(() => (window as any).rackDraws)).toBe(paused);
  await page.evaluate(() => {
    window.stockLoggerAppVisible = true;
    window.dispatchEvent(new Event('stocklogger:visibility'));
  });
  await expect.poll(() => page.evaluate(() => (window as any).rackDraws)).toBeGreaterThan(paused);
});

test('landscape phone sign-in fits without an animated desktop background', async ({ page }) => {
  await page.setViewportSize({ width:844, height:390 });
  await page.goto('/');
  await fits(page);
  await expect(page.locator('.rack-backdrop')).toBeHidden();
  for (const selector of ['#loginEmail', '#loginPassword', '#loginBtn']) {
    await page.locator(selector).scrollIntoViewIfNeeded();
    const bounds = (await page.locator(selector).boundingBox())!;
    expect(bounds.x).toBeGreaterThanOrEqual(0);
    expect(bounds.x + bounds.width).toBeLessThanOrEqual(844);
  }
});

test('rack and navigation resize after phone rotation without reloading', async ({ page }) => {
  await page.setViewportSize({ width:393, height:852 });
  await fixtureBackend(page);
  await page.goto('/app.html');
  await expect(page.locator('#loadingOverlay')).toHaveClass(/hidden/);
  for (const size of [
    { width:852, height:393 }, { width:320, height:640 },
    { width:412, height:915 }, { width:393, height:852 },
  ]) {
    await page.setViewportSize(size);
    await expect.poll(() => page.locator('#scene canvas').evaluate((canvas: HTMLCanvasElement) => {
      const host = document.querySelector('#scene')!;
      return Math.abs(canvas.clientWidth - host.clientWidth) <= 1 &&
        canvas.width / Math.max(canvas.clientWidth, 1) <= 1.26;
    })).toBe(true);
    await fits(page);
  }
  await page.evaluate(() => { location.hash = 'sales-pos'; });
  await page.locator('[data-add-sku="BLT-001"]').click();
  await expect(page.locator('#cartLines .cart-line')).toHaveCount(1);
  await fits(page);
});
